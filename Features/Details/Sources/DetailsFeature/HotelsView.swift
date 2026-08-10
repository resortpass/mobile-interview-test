//
//  HotelsView.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import HotelsRepository
import Models

/// Screen 2 — the hotels at the selected place. Cards down the screen, more loaded as they come
/// into view, with loading / empty / error states. The App layer pushes it with the chosen place.
public struct HotelsView: View {

    @StateObject private var model: HotelsModel

    public init(place: Place, repo: HotelsRepository) {
        _model = StateObject(wrappedValue: HotelsModel(place: place, repo: repo))
    }

    public var body: some View {
        HotelsContent(
            state: model.state,
            isLoadingMore: model.isLoadingMore,
            onReachEnd: model.loadMore,
            onRetry: model.retry
        )
        .navigationTitle(Text("hotels.title", bundle: .module))
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task {
            model.onAppear()
        }
    }
}

#if DEBUG
/// The whole screen with a stubbed repository — navigation title, scrolling and paging are live.
struct HotelsView_Previews: PreviewProvider {

    static var previews: some View {
        NavigationView {
            HotelsView(place: Fixtures.miami, repo: .stub(Fixtures.listing))
        }
        .environment(\.imageLoader, PreviewImageLoader())
        .previewDisplayName("Live, stubbed repo")
    }
}

#endif
