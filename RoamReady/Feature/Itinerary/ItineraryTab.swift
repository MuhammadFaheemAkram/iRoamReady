//
//  ItineraryTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Itinerary tab root. Trip planning arrives in Phase 5; placeholder for now.
struct ItineraryTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderScreen(title: "Itinerary", systemImage: "list.bullet.rectangle", phase: "Phase 5")
        }
        .environment(router)
    }
}

#Preview {
    ItineraryTab()
        .environment(AppEnvironment.preview())
}
