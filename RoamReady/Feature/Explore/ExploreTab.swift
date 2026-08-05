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
            ExploreView()
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .environment(router)
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .cityDetail(let cityId):
            CityDetailView(cityId: cityId)
        case .places:
            // Full Places screen arrives in Phase 4.
            PlaceholderScreen(title: "Places", systemImage: "mappin.and.ellipse", phase: "Phase 4")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ExploreTab()
        .environment(AppEnvironment.preview())
}
