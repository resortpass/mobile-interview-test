//
//  ResortPassApp.swift
//  ResortPass
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import AppFeature

/// The entire app entry point — deliberately tiny. Everything (composition, navigation,
/// features) lives in the packages; this shell just embeds the coordinator.
@main
struct ResortPassApp: App {

    var body: some Scene {
        WindowGroup {
            AppView()
        }
    }
}
