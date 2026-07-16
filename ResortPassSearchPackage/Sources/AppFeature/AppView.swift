import ComposableArchitecture
import DesignSystem
import HotelListingsFeature
import PlacesSearchFeature
import SwiftUI

public struct AppView: View {
    @Perception.Bindable var store: StoreOf<AppFeature>

    @MainActor
    public init(store: StoreOf<AppFeature>) {
        self.store = store
        // Apply before NavigationStack creates its UIKit navigation bar.
        ResortPassAppearance.applyNavigationBar()
    }

    public var body: some View {
        WithPerceptionTracking {
            NavigationStack(path: $store.scope(\.path, action: \.path)) {
                PlacesSearchView(
                    store: store.scope(state: \.placesSearch, action: \.placesSearch),
                )
            } destination: { store in
                WithPerceptionTracking {
                    switch store.case {
                    case .hotelListings(let store):
                        HotelListingsView(store: store)
                    }
                }
            }
        }
    }
}

#Preview {
    AppView(
        store: Store(initialState: AppFeature.State()) {
            AppFeature()
        },
    )
}
