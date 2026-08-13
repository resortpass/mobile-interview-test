import SwiftUI
import Kingfisher

struct HotelListViewRow: View {
    let hotel: Hotel
    let currency: Currency?
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                if let urlString = hotel.image?.first?.picture?.url {
                    if let url = URL(string: urlString) {
                        KFImage(url).resizable().frame(width: 100, height: 100)
                    }
                }
                VStack(alignment: .leading) {
                    Text(hotel.name ?? "Hotel Name Not Found")
                        .font(.title3)
                    HStack(alignment: .top) {
                        Text(formatDecimal(number: hotel.rating ?? 0, decimalPlaces: 1))
                            .font(.body)
                        Image(systemName: "star")
                    }
                    
                    Spacer()
                }
            }
            if let products = hotel.products {
                VStack {
                    ForEach(products, id: \.id) { product in
                        HotelListProductRow(product: product, currencyGlyph: currency?.symbol ?? "")
                    }
                }
            }
        }
        
    }
}


struct HotelListProductRow: View {
    let product: Product
    let currencyGlyph: String
    
    var body: some View {
        HStack {
            Text(product.name ?? "unknown product")
                .font(.footnote)
            Spacer()
            Text(product.availability ?? "unknown availability")
                .font(.footnote)
            Spacer()
            Text(currencyGlyph + formatDecimal(number: product.price ?? 0))
                .font(.footnote)
        }
    }
}
