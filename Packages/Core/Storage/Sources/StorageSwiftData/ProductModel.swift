//
//  ProductModel.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// A day pass as SwiftData stores it, owned by one hotel.
@available(iOS 17, macOS 14, *)
@Model
final class ProductModel {

    @Attribute(.unique) var id: Int
    var name: String
    var price: Double
    var productTypeName: String?

    /// Artificial: SwiftData does not preserve the order of a to-many relationship, so
    /// the API's order is kept explicitly and restored on read.
    var position: Int

    var hotel: HotelModel?

    init(product: Hotel.Product, position: Int) {
        id = product.id
        name = product.name
        price = product.price
        productTypeName = product.productTypeName
        self.position = position
    }

    func update(from product: Hotel.Product, position: Int) {
        name = product.name
        price = product.price
        productTypeName = product.productTypeName
        self.position = position
    }

    var domain: Hotel.Product {
        Hotel.Product(id: id, name: name, price: price, productTypeName: productTypeName)
    }
}

#endif
