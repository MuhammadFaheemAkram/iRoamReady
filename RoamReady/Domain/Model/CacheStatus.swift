//
//  CacheStatus.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Freshness of locally cached data, derived from how long ago it was synced
/// relative to the configured cache-expiration window.
///
/// - `fresh`: recently synced, well within the expiration window.
/// - `stale`: past the halfway point of the window — still usable, worth
///   refreshing.
/// - `expired`: older than the expiration window — usable offline but should be
///   refreshed as soon as possible.
/// - `empty`: nothing cached yet.
nonisolated enum CacheStatus: String, Sendable, Equatable, CaseIterable {
    case fresh
    case stale
    case expired
    case empty

    var title: String {
        switch self {
        case .fresh: "Fresh"
        case .stale: "Stale"
        case .expired: "Expired"
        case .empty: "No cache"
        }
    }

    /// SF Symbol used by the cache-status chip.
    var systemImage: String {
        switch self {
        case .fresh: "checkmark.circle.fill"
        case .stale: "clock.badge.exclamationmark"
        case .expired: "exclamationmark.triangle.fill"
        case .empty: "tray"
        }
    }
}
