//
//  CachePolicy.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Encapsulates the app's cache-freshness rules.
///
/// The policy owns a single knob — `expiration` — and the logic that turns a
/// "last updated" timestamp into a `CacheStatus`. Keeping this calculation in
/// one small, pure type makes it trivial to unit-test freshness transitions and
/// to change the policy (e.g. a different stale threshold) in one place.
nonisolated struct CachePolicy: Sendable, Equatable {
    /// How long cached data stays valid before it is considered `expired`.
    var expiration: Duration

    /// The default 24-hour window used when the user hasn't chosen otherwise.
    static let `default` = CachePolicy(expiration: .seconds(24 * 60 * 60))

    /// `expiration` expressed in whole seconds.
    var expirationSeconds: TimeInterval {
        TimeInterval(expiration.components.seconds)
    }

    /// Computes the freshness of data last updated at `lastUpdated`.
    ///
    /// Data is `fresh` until it passes the halfway point of the window, `stale`
    /// from there until the window elapses, and `expired` afterwards. A `nil`
    /// timestamp means nothing has been cached, i.e. `empty`.
    func status(lastUpdated: Date?, now: Date) -> CacheStatus {
        guard let lastUpdated else { return .empty }
        let age = now.timeIntervalSince(lastUpdated)
        if age < 0 { return .fresh }               // clock skew — treat as just-synced
        if age >= expirationSeconds { return .expired }
        if age >= expirationSeconds / 2 { return .stale }
        return .fresh
    }
}
