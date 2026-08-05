//
//  SyncCenterTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Sync Center tab root. The key learning screen (sync status, cache freshness,
/// manual sync, clear cache) is built in Phase 5; placeholder for now.
struct SyncCenterTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            PlaceholderScreen(title: "Sync Center", systemImage: "arrow.triangle.2.circlepath", phase: "Phase 5")
        }
        .environment(router)
    }
}

#Preview {
    SyncCenterTab()
        .environment(AppEnvironment.preview())
}
