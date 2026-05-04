import Foundation

struct HotelListings: Reducer {
    struct State: Equatable {
        enum Status: Equatable {
            case idle
            case loading
            case loaded
            case empty
            case failed(String)
        }

        let place: Place
        var hotels: [Hotel] = []
        var currencySymbol = "$"
        var status: Status = .idle

        var isLoading: Bool {
            if case .loading = status {
                return true
            }

            return false
        }
    }

    enum Action: Equatable {
        case viewAppeared
        case retryTapped
        case hotelsResponse(Result<HotelSearchResponse, HotelListingsError>)
    }

    private enum CancelID {
        static let hotels = "hotel-listings"
    }

    private let serviceManager: RPServiceManager

    init(serviceManager: RPServiceManager) {
        self.serviceManager = serviceManager
    }

    func reduce(into state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case .viewAppeared:
            guard case .idle = state.status else {
                return .none
            }

            guard state.place.hasCoordinates else {
                state.status = .failed("This destination does not include map coordinates.")
                return .none
            }

            state.status = .loading
            return loadHotelsEffect(for: state.place)

        case .retryTapped:
            guard state.place.hasCoordinates else {
                state.status = .failed("This destination does not include map coordinates.")
                return .none
            }

            state.status = .loading
            return loadHotelsEffect(for: state.place)

        case let .hotelsResponse(.success(response)):
            state.hotels = response.hotels
            state.currencySymbol = response.currency?.symbol ?? "$"
            state.status = response.hotels.isEmpty ? .empty : .loaded
            return .none

        case let .hotelsResponse(.failure(error)):
            state.hotels = []
            state.status = .failed(error.localizedDescription)
            return .none
        }
    }

    private func loadHotelsEffect(for place: Place) -> Effect<Action> {
        .run(id: CancelID.hotels, cancelInFlight: true) { send in
            do {
                guard let latitude = place.latitude, let longitude = place.longitude else {
                    await send(.hotelsResponse(.failure(HotelListingsError(message: "This destination does not include map coordinates."))))
                    return
                }

                let response = try await serviceManager.searchHotels(
                    latitude: latitude,
                    longitude: longitude
                )
                await send(.hotelsResponse(.success(response)))
            } catch is CancellationError {
                return
            } catch {
                let wrappedError = HotelListingsError(message: (error as? LocalizedError)?.errorDescription ?? "Something went wrong. Please try again.")
                await send(.hotelsResponse(.failure(wrappedError)))
            }
        }
    }
}

struct HotelListingsError: LocalizedError, Equatable {
    let message: String

    var errorDescription: String? {
        message
    }
}
