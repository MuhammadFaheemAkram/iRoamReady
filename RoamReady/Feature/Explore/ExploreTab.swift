//
//  ExploreTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Explore tab root. Owns a `NavigationStack` and `Router` for pushing City
/// Detail and Places screens via the type-safe `Route` enum.
///
/// The real city list and detail screens arrive in Phase 3; for now the tab
/// renders a placeholder so the navigation shell runs end to end.
struct ExploreTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderScreen(title: "Explore", systemImage: "map", phase: "Phase 3")
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .environment(router)
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .cityDetail:
            PlaceholderScreen(title: "City Detail", systemImage: "building.2", phase: "Phase 3")
                .navigationBarTitleDisplayMode(.inline)
        case .places:
            PlaceholderScreen(title: "Places", systemImage: "mappin.and.ellipse", phase: "Phase 4")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ExploreTab()
        .environment(AppEnvironment.preview())
}
