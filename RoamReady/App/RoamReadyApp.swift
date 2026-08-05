//
//  RoamReadyApp.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// The application entry point.
///
/// A single composition root (`AppEnvironment`) is constructed here and injected
/// into the SwiftUI environment so every feature receives its dependencies via
/// protocol-based injection rather than reaching for globals.
@main
struct RoamReadyApp: App {
    @State private var environment = AppEnvironment.live()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(environment)
        }
    }
}
