//
//  SyncStatusBanner.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// A compact status strip summarising sync state: an in-progress spinner, the
/// last successful sync time, and a stale/expired-cache warning. Shown atop the
/// Explore list so the user understands data freshness at a glance.
struct SyncStatusBanner: View {
    let isSyncing: Bool
    let cacheStatus: CacheStatus
    let lastSyncText: String?

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            leading
            Text(message)
                .font(Theme.Font.caption)
                .foregroundStyle(Theme.Color.secondaryText)
            Spacer(minLength: 0)
            if showsWarning {
                CacheStatusChip(status: cacheStatus)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Color.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
    }

    @ViewBuilder
    private var leading: some View {
        if isSyncing {
            ProgressView().controlSize(.small)
        } else {
            Image(systemName: "clock.arrow.circlepath")
                .foregroundStyle(Theme.Color.secondaryText)
        }
    }

    private var showsWarning: Bool {
        cacheStatus == .stale || cacheStatus == .expired
    }

    private var message: String {
        if isSyncing { return "Syncing…" }
        if let lastSyncText { return "Last synced \(lastSyncText)" }
        return "Not synced yet"
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        SyncStatusBanner(isSyncing: true, cacheStatus: .fresh, lastSyncText: nil)
        SyncStatusBanner(isSyncing: false, cacheStatus: .fresh, lastSyncText: "2 minutes ago")
        SyncStatusBanner(isSyncing: false, cacheStatus: .stale, lastSyncText: "18 hours ago")
        SyncStatusBanner(isSyncing: false, cacheStatus: .expired, lastSyncText: "3 days ago")
    }
    .padding()
}
