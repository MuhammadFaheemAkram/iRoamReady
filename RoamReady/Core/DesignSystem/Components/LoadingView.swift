//
//  LoadingView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Standard full-area loading indicator with an optional message.
///
/// In an offline-first app this is shown only when there is *no* cached data to
/// display; whenever cached data exists the UI renders it and shows a subtler
/// refresh indicator instead.
struct LoadingView: View {
    var message: String = "Loading…"

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ProgressView()
            Text(message)
                .font(Theme.Font.caption)
                .foregroundStyle(Theme.Color.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    LoadingView()
}
