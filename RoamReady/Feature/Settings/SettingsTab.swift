//
//  SettingsTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Settings tab root. Appearance, auto-sync, and cache-expiration controls are
/// built in Phase 6; placeholder for now.
struct SettingsTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderScreen(title: "Settings", systemImage: "gearshape", phase: "Phase 6")
        }
        .environment(router)
    }
}

#Preview {
    SettingsTab()
        .environment(AppEnvironment.preview())
}
