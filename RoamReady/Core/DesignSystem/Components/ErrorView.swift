//
//  ErrorView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Reusable error placeholder with a retry action.
///
/// In offline-first flows a network error usually does *not* replace the screen:
/// cached data stays visible and the error is surfaced as a banner. This full
/// view is reserved for the case where an error occurs and there is no cached
/// data to fall back to.
struct ErrorView: View {
    let message: String
    var retryTitle: String = "Try Again"
    var retry: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 44))
                .foregroundStyle(Theme.Color.error)
            Text("Something went wrong")
                .font(Theme.Font.headline)
            Text(message)
                .font(Theme.Font.body)
                .foregroundStyle(Theme.Color.secondaryText)
                .multilineTextAlignment(.center)
            if let retry {
                RoamButton(title: retryTitle, systemImage: "arrow.clockwise", action: retry)
                    .fixedSize()
                    .padding(.top, Theme.Spacing.sm)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ErrorView(message: "Could not reach the travel service.", retry: {})
}
