//
//  PlaceholderScreen.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Temporary scaffold shown for feature tabs that are not yet implemented.
///
/// This exists only during Phase 1 so the navigation shell is runnable end to
/// end. Each feature replaces its placeholder with a real screen in a later
/// phase.
struct PlaceholderScreen: View {
    let title: String
    let systemImage: String
    let phase: String

    var body: some View {
        EmptyStateView(
            systemImage: systemImage,
            title: title,
            message: "Coming in \(phase)."
        )
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        PlaceholderScreen(title: "Explore", systemImage: "map", phase: "Phase 3")
    }
}
