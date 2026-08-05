//
//  SavedTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Saved Places tab root. Fully offline in later phases; placeholder for now.
struct SavedTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderScreen(title: "Saved", systemImage: "bookmark", phase: "Phase 4")
        }
        .environment(router)
    }
}

#Preview {
    SavedTab()
        .environment(AppEnvironment.preview())
}
