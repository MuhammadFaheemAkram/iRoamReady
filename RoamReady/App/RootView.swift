//
//  RootView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Root of the app UI: a five-tab `TabView`.
///
/// Each tab owns its own `NavigationStack` driven by a per-tab `Router`, so that
/// deep navigation in one tab never affects another. Detail screens (City Detail,
/// Places) are pushed via the type-safe `Route` enum and are never tab roots.
struct RootView: View {
    @Environment(AppEnvironment.self) private var environment
    /// Mirrors the persisted appearance setting so the whole app follows it.
    @State private var theme: AppTheme = .system

    var body: some View {
        TabView {
            ExploreTab()
                .tabItem { Label(AppTab.explore.title, systemImage: AppTab.explore.systemImage) }

            SavedTab()
                .tabItem { Label(AppTab.saved.title, systemImage: AppTab.saved.systemImage) }

            ItineraryTab()
                .tabItem { Label(AppTab.itinerary.title, systemImage: AppTab.itinerary.systemImage) }

            SyncCenterTab()
                .tabItem { Label(AppTab.syncCenter.title, systemImage: AppTab.syncCenter.systemImage) }

            SettingsTab()
                .tabItem { Label(AppTab.settings.title, systemImage: AppTab.settings.systemImage) }
        }
        .tint(Theme.Color.accent)
        .preferredColorScheme(theme.colorScheme)
        .task {
            // Seed first-launch demo data into SwiftData (no-ops once populated).
            await environment.bootstrap()
        }
        .task {
            // Follow the persisted appearance setting app-wide.
            for await settings in environment.settingsRepository.observeSettings() {
                theme = settings.theme
            }
        }
    }
}

/// Describes the five root tabs and their SF Symbol / title metadata.
enum AppTab: Hashable, CaseIterable {
    case explore, saved, itinerary, syncCenter, settings

    var title: String {
        switch self {
        case .explore: "Explore"
        case .saved: "Saved"
        case .itinerary: "Itinerary"
        case .syncCenter: "Sync Center"
        case .settings: "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .explore: "map"
        case .saved: "bookmark"
        case .itinerary: "list.bullet.rectangle"
        case .syncCenter: "arrow.triangle.2.circlepath"
        case .settings: "gearshape"
        }
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment.preview())
}
