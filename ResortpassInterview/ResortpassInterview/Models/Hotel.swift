/* 
Copyright (c) 2026 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
struct Hotel : Codable, Equatable {
	let active : Bool?
	let adults_only : Bool?
	let allow_booking : String?
	let amenities : [Amenities]?
	let availability : Bool?
	let avg_rating : Double?
	let cancellation_window : Int?
	let can_be_cancelled : Bool?
	let city_id : Int?
	let city_name : String?
	let city_sort_order : Int?
	let closed_for_season : Bool?
	let code : String?
	let country : String?
	let country_code : String?
	let created_at : String?
	let desktop_img : String?
	let discounted : Bool?
	let distance_text : String?
	let distance_miles : Double?
	let hotel_star : Int?
	let hotels_count : Int?
	let id : Int?
	let image : [Image_1]?
	let is_usa : Bool?
	let latitude : Double?
	let longitude : Double?
	let name : String?
	let objectID : String?
	let offers : [String]?                  //TODO: more backend discussions
	let product_categories : [String]?
	let product_id : Int?
	let product_images : [String]?
	let product_name : String?
	let product_type_id : Int?
	let products : [Product]?
	let rating : Double?
	let region : [String]?
	let reopen_date : String?
	let reviews : Int?
	let short_desc : String?
	let sort_order : Int?
	let state : String?
	let state_code : String?
	let state_id : Int?
	let timezone : String?
	let url : String?
	let vibes : Vibes?
	let geoloc : Geoloc?

	enum CodingKeys: String, CodingKey {

		case active = "active"
		case adults_only = "adults_only"
		case allow_booking = "allow_booking"
		case amenities = "amenities"
		case availability = "availability"
		case avg_rating = "avg_rating"
		case cancellation_window = "cancellation_window"
		case can_be_cancelled = "can_be_cancelled"
		case city_id = "city_id"
		case city_name = "city_name"
		case city_sort_order = "city_sort_order"
		case closed_for_season = "closed_for_season"
		case code = "code"
		case country = "country"
		case country_code = "country_code"
		case created_at = "created_at"
		case desktop_img = "desktop_img"
		case discounted = "discounted"
		case distance_text = "distance_text"
		case distance_miles = "distance_miles"
		case hotel_star = "hotel_star"
		case hotels_count = "hotels_count"
		case id = "id"
		case image = "image"
		case is_usa = "is_usa"
		case latitude = "latitude"
		case longitude = "longitude"
		case name = "name"
		case objectID = "objectID"
		case offers = "offers"
		case product_categories = "product_categories"
		case product_id = "product_id"
		case product_images = "product_images"
		case product_name = "product_name"
		case product_type_id = "product_type_id"
		case products = "products"
		case rating = "rating"
		case region = "region"
		case reopen_date = "reopen_date"
		case reviews = "reviews"
		case short_desc = "short_desc"
		case sort_order = "sort_order"
		case state = "state"
		case state_code = "state_code"
		case state_id = "state_id"
		case timezone = "timezone"
		case url = "url"
		case vibes = "vibes"
		case geoloc = "_geoloc"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		active = try values.decodeIfPresent(Bool.self, forKey: .active)
		adults_only = try values.decodeIfPresent(Bool.self, forKey: .adults_only)
		allow_booking = try values.decodeIfPresent(String.self, forKey: .allow_booking)
		amenities = try values.decodeIfPresent([Amenities].self, forKey: .amenities)
		availability = try values.decodeIfPresent(Bool.self, forKey: .availability)
		avg_rating = try values.decodeIfPresent(Double.self, forKey: .avg_rating)
		cancellation_window = try values.decodeIfPresent(Int.self, forKey: .cancellation_window)
		can_be_cancelled = try values.decodeIfPresent(Bool.self, forKey: .can_be_cancelled)
		city_id = try values.decodeIfPresent(Int.self, forKey: .city_id)
		city_name = try values.decodeIfPresent(String.self, forKey: .city_name)
		city_sort_order = try values.decodeIfPresent(Int.self, forKey: .city_sort_order)
		closed_for_season = try values.decodeIfPresent(Bool.self, forKey: .closed_for_season)
		code = try values.decodeIfPresent(String.self, forKey: .code)
		country = try values.decodeIfPresent(String.self, forKey: .country)
		country_code = try values.decodeIfPresent(String.self, forKey: .country_code)
		created_at = try values.decodeIfPresent(String.self, forKey: .created_at)
		desktop_img = try values.decodeIfPresent(String.self, forKey: .desktop_img)
		discounted = try values.decodeIfPresent(Bool.self, forKey: .discounted)
		distance_text = try values.decodeIfPresent(String.self, forKey: .distance_text)
		distance_miles = try values.decodeIfPresent(Double.self, forKey: .distance_miles)
		hotel_star = try values.decodeIfPresent(Int.self, forKey: .hotel_star)
		hotels_count = try values.decodeIfPresent(Int.self, forKey: .hotels_count)
		id = try values.decodeIfPresent(Int.self, forKey: .id)
		image = try values.decodeIfPresent([Image_1].self, forKey: .image)
		is_usa = try values.decodeIfPresent(Bool.self, forKey: .is_usa)
		latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
		longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
		name = try values.decodeIfPresent(String.self, forKey: .name)
		objectID = try values.decodeIfPresent(String.self, forKey: .objectID)
//		offers = try values.decodeIfPresent([String].self, forKey: .offers)
        offers = nil
		product_categories = try values.decodeIfPresent([String].self, forKey: .product_categories)
		product_id = try values.decodeIfPresent(Int.self, forKey: .product_id)
		product_images = try values.decodeIfPresent([String].self, forKey: .product_images)
		product_name = try values.decodeIfPresent(String.self, forKey: .product_name)
		product_type_id = try values.decodeIfPresent(Int.self, forKey: .product_type_id)
		products = try values.decodeIfPresent([Product].self, forKey: .products)
		rating = try values.decodeIfPresent(Double.self, forKey: .rating)
		region = try values.decodeIfPresent([String].self, forKey: .region)
		reopen_date = try values.decodeIfPresent(String.self, forKey: .reopen_date)
		reviews = try values.decodeIfPresent(Int.self, forKey: .reviews)
		short_desc = try values.decodeIfPresent(String.self, forKey: .short_desc)
		sort_order = try values.decodeIfPresent(Int.self, forKey: .sort_order)
		state = try values.decodeIfPresent(String.self, forKey: .state)
		state_code = try values.decodeIfPresent(String.self, forKey: .state_code)
		state_id = try values.decodeIfPresent(Int.self, forKey: .state_id)
		timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
		url = try values.decodeIfPresent(String.self, forKey: .url)
		vibes = try values.decodeIfPresent(Vibes.self, forKey: .vibes)
		geoloc = try values.decodeIfPresent(Geoloc.self, forKey: .geoloc)
	}

}
