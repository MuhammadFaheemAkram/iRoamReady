//
//  EmptyStateView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Reusable empty-state placeholder with an icon, title, message, and optional
/// call-to-action. Used when a screen has loaded successfully but has no content
/// to show (e.g. no saved places yet).
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    var message: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(Theme.Color.secondaryText)
            Text(title)
                .font(Theme.Font.headline)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(Theme.Font.body)
                    .foregroundStyle(Theme.Color.secondaryText)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                RoamButton(title: actionTitle, action: action)
                    .fixedSize()
                    .padding(.top, Theme.Spacing.sm)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(
        systemImage: "bookmark",
        title: "No Saved Places",
        message: "Places you save will appear here and stay available offline.",
        actionTitle: "Explore Cities",
        action: {}
    )
}
