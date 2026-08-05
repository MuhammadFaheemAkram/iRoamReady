//
//  OfflineBanner.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// A prominent banner shown when the app is offline, reassuring the user that
/// cached content is still available. Central to the offline-first UX: going
/// offline informs, it never blocks.
struct OfflineBanner: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "wifi.slash")
            Text("You're offline — showing saved content.")
                .font(Theme.Font.caption)
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Color.offline, in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    OfflineBanner().padding()
}
