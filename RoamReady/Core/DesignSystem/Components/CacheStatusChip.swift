//
//  CacheStatusChip.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// A small pill communicating cache freshness (fresh / stale / expired / empty)
/// with a colour and icon. Used on city cards and detail screens so the user
/// always knows how current the offline data is.
struct CacheStatusChip: View {
    let status: CacheStatus
    var compact: Bool = false

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: status.systemImage)
            if !compact {
                Text(status.title)
            }
        }
        .font(Theme.Font.caption)
        .foregroundStyle(color)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(color.opacity(0.15), in: Capsule())
        .accessibilityLabel("Cache status: \(status.title)")
    }

    private var color: Color {
        switch status {
        case .fresh: Theme.Color.online
        case .stale: Theme.Color.stale
        case .expired: Theme.Color.offline
        case .empty: Theme.Color.secondaryText
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
        ForEach(CacheStatus.allCases, id: \.self) { CacheStatusChip(status: $0) }
    }
    .padding()
}
