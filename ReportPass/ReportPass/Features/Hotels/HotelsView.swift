import SwiftUI

struct HotelsView: View {
    let place: Place

    @Environment(\.appDependencies) private var dependencies
    @State private var viewModel: HotelsViewModel?

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel: viewModel)
            } else {
                Color.clear.onAppear {
                    let vm = HotelsViewModel(
                        service: dependencies.hotelsService,
                        latitude: place.latitude,
                        longitude: place.longitude
                    )
                    viewModel = vm
                    vm.load()
                }
            }
        }
        .navigationTitle(place.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func content(viewModel: HotelsViewModel) -> some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
        case .empty:
            EmptyStateView(
                title: "No hotels nearby",
                message: "We couldn't find any hotels for this location.",
                systemImage: "bed.double"
            )
        case .error(let message):
            ErrorStateView(message: message) {
                viewModel.load()
            }
        case .results(let hotels):
            ScrollView {
                LazyVStack(spacing: AppSpacing.md) {
                    ForEach(hotels) { hotel in
                        HotelCard(hotel: hotel, imageLoader: dependencies.imageLoader)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.md)
            }
            .background(AppColors.background)
        }
    }
}
