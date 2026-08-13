/* 
Copyright (c) 2026 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
struct Product : Codable, Equatable {
	let availability : String?
	let id : Int?
	let name : String?
	let price : Double?
	let product_categories : [String]?
	let product_type_id : Int?
	let product_type_name : String?
	let product_type_sort_order : Int?
	let quantity : Int?
	let show_currency : Bool?

	enum CodingKeys: String, CodingKey {

		case availability = "availability"
		case id = "id"
		case name = "name"
		case price = "price"
		case product_categories = "product_categories"
		case product_type_id = "product_type_id"
		case product_type_name = "product_type_name"
		case product_type_sort_order = "product_type_sort_order"
		case quantity = "quantity"
		case show_currency = "show_currency"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		availability = try values.decodeIfPresent(String.self, forKey: .availability)
		id = try values.decodeIfPresent(Int.self, forKey: .id)
		name = try values.decodeIfPresent(String.self, forKey: .name)
		price = try values.decodeIfPresent(Double.self, forKey: .price)
		product_categories = try values.decodeIfPresent([String].self, forKey: .product_categories)
		product_type_id = try values.decodeIfPresent(Int.self, forKey: .product_type_id)
		product_type_name = try values.decodeIfPresent(String.self, forKey: .product_type_name)
		product_type_sort_order = try values.decodeIfPresent(Int.self, forKey: .product_type_sort_order)
		quantity = try values.decodeIfPresent(Int.self, forKey: .quantity)
		show_currency = try values.decodeIfPresent(Bool.self, forKey: .show_currency)
	}

}
