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
            SyncCenterView()
        }
        .environment(router)
    }
}

#Preview {
    SyncCenterTab()
        .environment(AppEnvironment.preview())
}
