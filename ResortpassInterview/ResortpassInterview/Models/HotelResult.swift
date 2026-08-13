/* 
Copyright (c) 2026 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
struct HotelResult : Codable, Equatable {
	let stage : Int?
	let total : Int?
	let pages : Int?
	let page : Int?
	let hits_per_page : Int?
	let offset : Int?
	let limit : Int?
	let queryID : String?
	let indexName : String?
	let currency : Currency?
	let user_from_usa : Bool?
	let hot_spot_hotels : [Hotel]?
	let hotels : [Hotel]?

	enum CodingKeys: String, CodingKey {

		case stage = "stage"
		case total = "total"
		case pages = "pages"
		case page = "page"
		case hits_per_page = "hits_per_page"
		case offset = "offset"
		case limit = "limit"
		case queryID = "queryID"
		case indexName = "indexName"
		case currency = "currency"
		case user_from_usa = "user_from_usa"
		case hot_spot_hotels = "hot_spot_hotels"
		case hotels = "hotels"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		stage = try values.decodeIfPresent(Int.self, forKey: .stage)
		total = try values.decodeIfPresent(Int.self, forKey: .total)
		pages = try values.decodeIfPresent(Int.self, forKey: .pages)
		page = try values.decodeIfPresent(Int.self, forKey: .page)
		hits_per_page = try values.decodeIfPresent(Int.self, forKey: .hits_per_page)
		offset = try values.decodeIfPresent(Int.self, forKey: .offset)
		limit = try values.decodeIfPresent(Int.self, forKey: .limit)
		queryID = try values.decodeIfPresent(String.self, forKey: .queryID)
		indexName = try values.decodeIfPresent(String.self, forKey: .indexName)
		currency = try values.decodeIfPresent(Currency.self, forKey: .currency)
		user_from_usa = try values.decodeIfPresent(Bool.self, forKey: .user_from_usa)
		hot_spot_hotels = try values.decodeIfPresent([Hotel].self, forKey: .hot_spot_hotels)
		hotels = try values.decodeIfPresent([Hotel].self, forKey: .hotels)
	}
}
