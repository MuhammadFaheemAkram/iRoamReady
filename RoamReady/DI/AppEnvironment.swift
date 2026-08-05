//
//  AppEnvironment.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// The app's single composition root.
///
/// `AppEnvironment` is the one place where concrete implementations are wired
/// together. Features depend on protocols (repositories, use cases, services)
/// and receive them from here, so nothing reaches for a global singleton and
/// every dependency can be swapped for a fake in tests or previews.
///
/// It is injected into the SwiftUI environment as an `@Observable` value and
/// read via `@Environment(AppEnvironment.self)`.
///
/// In Phase 1 this is an empty shell; later phases populate it with the
/// `ModelContainer`, repositories, use cases, the fake travel service, the
/// network monitor, and the settings store.
@Observable
@MainActor
final class AppEnvironment {
    /// Distinguishes how the environment was assembled. Later phases branch on
    /// this to choose an on-disk vs. in-memory SwiftData store and a real vs.
    /// fake network monitor.
    enum Mode {
        case live
        case preview
    }

    let mode: Mode

    private init(mode: Mode) {
        self.mode = mode
    }

    /// Production configuration used by the running app.
    static func live() -> AppEnvironment {
        AppEnvironment(mode: .live)
    }

    /// Lightweight configuration for SwiftUI previews and tests.
    static func preview() -> AppEnvironment {
        AppEnvironment(mode: .preview)
    }
}
