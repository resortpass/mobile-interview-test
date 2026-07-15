import Foundation
import Observation

enum Route: Hashable {
    case hotelList(Place)
}

@MainActor
@Observable
final class AppCoordinator {
    var path: [Route] = []

    func showHotels(for place: Place) {
        // A second tap can land before the push transition starts.
        let route = Route.hotelList(place)
        guard path.last != route else { return }
        path.append(route)
    }
}
