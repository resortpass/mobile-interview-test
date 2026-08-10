//
//  DomainRecord.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// A record that stores exactly one domain type under the same id. It captures the part of the
/// mapping that every type does share — find by id, create or refresh, read back — so the store
/// needs one upsert rather than one per type. Relationships stay out of it deliberately: they
/// are the part no two types share.
///
/// `#Predicate` resolves `id` through this requirement and still pushes the filter into SQLite,
/// so a generic fetch by id costs the same as a hand-written one.
@available(iOS 17, macOS 14, *)
protocol DomainRecord: PersistentModel {

    associatedtype Domain: Identifiable where Domain.ID == Int

    var id: Int { get }

    init(domain: Domain)
    func update(from domain: Domain)
    var domain: Domain { get }
}

#endif
