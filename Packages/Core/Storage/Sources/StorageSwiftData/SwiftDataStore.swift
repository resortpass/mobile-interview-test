//
//  SwiftDataStore.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
import Storage
#if canImport(SwiftData)
import SwiftData

@available(iOS 17, macOS 14, *)
public extension SwiftDataStore {

    private static var schema: Schema {
        Schema([PlaceModel.self, HotelModel.self, ProductModel.self, PlaceHotelModel.self, RecentSearchModel.self])
    }

    static func inMemory() throws -> SwiftDataStore {
        let container = try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        )
        return SwiftDataStore(modelContainer: container)
    }

    static func persistent() throws -> SwiftDataStore {
        let container = try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, url: try storeURL())
        )
        return SwiftDataStore(modelContainer: container)
    }

    /// SwiftData's default store lives in Application Support, which does not exist on a fresh
    /// install. Core Data then logs a page of stat and sandbox failures, walks the directory tree
    /// reporting permissions for every component, and finally recovers by creating it — all of it
    /// noise, on every first launch. Creating the directory first is the whole fix.
    private static func storeURL() throws -> URL {
        let directory = URL.applicationSupportDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: "ResortPass.store")
    }
}

/// Persistent `Store` for iOS 17+, mapping domain structs to `@Model` records.
@available(iOS 17, macOS 14, *)
@ModelActor
public actor SwiftDataStore: Store {

    public enum Error: Swift.Error, Sendable {

        case unsupportedType(String)
    }

    private let observers = ObserverRegistry()

    public func save<E: Storable>(_ elements: [E]) async throws {
        for element in elements {
            switch element {
            case let hotel as Hotel:
                try store(hotel)

            case let listing as PlaceHotels:
                try store(listing)

            case let recents as RecentSearches:
                try store(recents)

            default:
                throw Error.unsupportedType(String(describing: E.self))
            }
        }
        try modelContext.save()
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func fetch<E: Storable>(_ type: E.Type) async throws -> [E] {
        switch type {
        case is Hotel.Type:
            return try modelContext.fetch(FetchDescriptor<HotelModel>()).compactMap { $0.domain as? E }
        case is PlaceHotels.Type:
            return try modelContext.fetch(FetchDescriptor<PlaceModel>())
                .filter { $0.total != nil }
                .compactMap { listing(of: $0) as? E }
        case is RecentSearches.Type:
            return [recentSearches()].compactMap { $0 as? E }
        default:
            throw Error.unsupportedType(String(describing: type))
        }
    }

    public func element<E: Storable>(_ type: E.Type, id: E.ID) async throws -> E? where E.ID: Sendable {
        try await fetch(type).first { $0.id == id }
    }

    public nonisolated func observe<E: Storable>(_ type: E.Type) -> AsyncStream<[E]> {
        makeObservation(registry: observers, type: ObjectIdentifier(E.self)) { [weak self] in
            guard let self else {
                return []
            }
            return (try? await self.fetch(type)) ?? []
        }
    }

    public func delete<E: Storable>(_ type: E.Type, id: E.ID) async throws where E.ID: Sendable {
        switch type {
        case is Hotel.Type:
            guard let target = id as? Int, let hotel = try existing(HotelModel.self, id: target) else {
                return
            }
            modelContext.delete(hotel)
        case is PlaceHotels.Type:
            guard let target = id as? Int, let place = try existing(PlaceModel.self, id: target) else {
                return
            }
            clearListing(of: place)
        case is RecentSearches.Type:
            try deleteAll(RecentSearchModel.self)
        default:
            throw Error.unsupportedType(String(describing: type))
        }
        try modelContext.save()
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func delete<E: Storable>(_ type: E.Type) async throws {
        switch type {
        case is Hotel.Type: try deleteAll(HotelModel.self)
        case is PlaceHotels.Type: try deleteAll(PlaceHotelModel.self)
        case is RecentSearches.Type: try deleteAll(RecentSearchModel.self)
        default: throw Error.unsupportedType(String(describing: type))
        }
        try modelContext.save()
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func removeAll() async throws {
        try deleteAll(RecentSearchModel.self)
        try deleteAll(PlaceHotelModel.self)
        try deleteAll(ProductModel.self)
        try deleteAll(HotelModel.self)
        try deleteAll(PlaceModel.self)
        try modelContext.save()
        for type in [ObjectIdentifier(Hotel.self), ObjectIdentifier(PlaceHotels.self), ObjectIdentifier(RecentSearches.self)] {
            await observers.notify(type: type)
        }
    }
}

// MARK: - Mapping

/// Writing a domain value is two jobs. Finding the record and copying its fields is uniform, so
/// `DomainRecord` reduces it to one generic `record(for:)`. Wiring relationships is not, and no
/// amount of reflection would make it so: nothing in `PlaceHotel`'s shape says that `position` is
/// invented from array order, that its place must be deduplicated against a stored row, or that a
/// row the fresh value dropped should be deleted rather than nullified. Those are schema decisions
/// rather than properties of the type, so they are written out per type here.
@available(iOS 17, macOS 14, *)
private extension SwiftDataStore {

    func store(_ hotel: Hotel) throws {
        _ = try upsert(hotel)
    }

    /// A listing carries whole places and hotels, so saving it saves the whole graph: the place,
    /// every hotel in it, their day passes, and the rows pairing them. `total` and the currency
    /// describe the listing rather than the place, but there is one listing per place, so they
    /// live on the place instead of paying for a table that would only ever hold one row each.
    func store(_ listing: PlaceHotels) throws {
        let place: PlaceModel = try record(for: listing.place)
        place.total = listing.total
        place.currencySymbol = listing.currency.symbol
        place.currencyISO = listing.currency.isoCode

        place.listing = try rewrite(place.listing, keyedBy: \.hotel.id, to: listing.hotels, keyedBy: \.hotel.id) {
            placeHotel, position, existing in
            let hotel = try upsert(placeHotel.hotel)
            guard let row = existing else {
                return PlaceHotelModel(placeHotel: placeHotel, position: position, place: place, hotel: hotel)
            }
            row.update(from: placeHotel, position: position)
            return row
        }
    }

    /// The list is the value here, so it is rewritten wholesale rather than reconciled row by row.
    func store(_ recents: RecentSearches) throws {
        try deleteAll(RecentSearchModel.self)
        for (position, place) in recents.places.enumerated() {
            modelContext.insert(RecentSearchModel(position: position, place: try record(for: place)))
        }
    }

    /// Day passes belong to their hotel alone, so they are rewritten with it.
    @discardableResult
    func upsert(_ hotel: Hotel) throws -> HotelModel {
        let model: HotelModel = try record(for: hotel)
        model.products = rewrite(model.products, keyedBy: \.id, to: hotel.products, keyedBy: \.id) {
            product, position, existing in
            guard let row = existing else {
                return ProductModel(product: product, position: position)
            }
            row.update(from: product, position: position)
            return row
        }
        return model
    }

    /// Finds the record for a domain value or creates it, refreshes its fields, and returns it so
    /// the caller can point relationships at it.
    func record<R: DomainRecord>(for domain: R.Domain) throws -> R {
        let model = try existing(R.self, id: domain.id) ?? R(domain: domain)
        model.update(from: domain)
        modelContext.insert(model)
        return model
    }

    func existing<R: DomainRecord>(_ type: R.Type, id: Int) throws -> R? {
        try modelContext.fetch(FetchDescriptor<R>(predicate: #Predicate { $0.id == id })).first
    }

    /// Rebuilds a to-many relationship: rows still present are updated in place and repositioned,
    /// rows the fresh value no longer lists are deleted. Reused rather than recreated, because
    /// `@Attribute(.unique)` would otherwise see the same id deleted and inserted in one save.
    func rewrite<Row: PersistentModel, Value>(
        _ rows: [Row],
        keyedBy rowKey: KeyPath<Row, Int>,
        to values: [Value],
        keyedBy valueKey: KeyPath<Value, Int>,
        make: (Value, Int, Row?) throws -> Row
    ) rethrows -> [Row] {
        var obsolete = Dictionary(rows.map { ($0[keyPath: rowKey], $0) }, uniquingKeysWith: { row, _ in row })
        let rewritten = try values.enumerated().map { position, value in
            try make(value, position, obsolete.removeValue(forKey: value[keyPath: valueKey]))
        }
        for row in obsolete.values {
            modelContext.delete(row)
        }
        return rewritten
    }

    /// Rebuilds `PlaceHotels` from a place and its listing, ordered by the stored position.
    func listing(of place: PlaceModel) -> PlaceHotels {
        PlaceHotels(
            place: place.domain,
            hotels: place.listing.sorted { $0.position < $1.position }.map(\.domain),
            total: place.total ?? 0,
            currency: Currency(symbol: place.currencySymbol ?? "$", isoCode: place.currencyISO)
        )
    }

    /// Rebuilds the recent searches, ordered by the stored position.
    func recentSearches() -> RecentSearches? {
        let rows = (try? modelContext.fetch(FetchDescriptor<RecentSearchModel>())) ?? []
        guard !rows.isEmpty else {
            return nil
        }
        return RecentSearches(
            id: RecentSearches.recordID,
            places: rows.sorted { $0.position < $1.position }.compactMap { $0.place?.domain }
        )
    }

    /// Drops a place's listing rows without touching the hotels they point at.
    func clearListing(of place: PlaceModel) {
        for row in place.listing {
            modelContext.delete(row)
        }
        place.total = nil
        place.currencySymbol = nil
        place.currencyISO = nil
    }

    /// Deleted one by one rather than in a batch: a batch delete bypasses the object graph, so it
    /// cannot cascade into rows whose relationships are non-optional.
    func deleteAll<M: PersistentModel>(_ type: M.Type) throws {
        for model in try modelContext.fetch(FetchDescriptor<M>()) {
            modelContext.delete(model)
        }
    }
}

#endif
