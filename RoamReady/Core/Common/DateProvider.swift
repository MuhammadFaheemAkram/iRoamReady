//
//  DateProvider.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Abstraction over "what time is it now", named `DateProvider` to avoid
/// colliding with the Swift standard library's `Clock` protocol.
///
/// Injecting the current time (rather than calling `Date()` directly) makes
/// cache-freshness logic deterministic and unit-testable: a test can supply a
/// fixed or advancing clock and assert exact `CacheStatus` transitions.
protocol DateProvider: Sendable {
    var now: Date { get }
}

/// Production clock backed by the system time.
struct SystemDateProvider: DateProvider {
    var now: Date { Date() }
}

#if DEBUG
/// Test clock returning a fixed instant, mutable so tests can advance time.
final class MutableDateProvider: DateProvider, @unchecked Sendable {
    private let lock = NSLock()
    private var _now: Date

    init(now: Date) { self._now = now }

    var now: Date {
        lock.lock(); defer { lock.unlock() }
        return _now
    }

    func advance(by interval: TimeInterval) {
        lock.lock(); defer { lock.unlock() }
        _now = _now.addingTimeInterval(interval)
    }

    func set(_ date: Date) {
        lock.lock(); defer { lock.unlock() }
        _now = date
    }
}
#endif
