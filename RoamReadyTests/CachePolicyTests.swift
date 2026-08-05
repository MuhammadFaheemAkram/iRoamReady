//
//  CachePolicyTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Cache policy status calculation")
struct CachePolicyTests {
    private let policy = CachePolicy(expiration: .seconds(100))
    private let now = Date(timeIntervalSince1970: 1_000_000)

    @Test("nil lastUpdated is empty")
    func emptyWhenNoTimestamp() {
        #expect(policy.status(lastUpdated: nil, now: now) == .empty)
    }

    @Test("recent data is fresh")
    func freshWithinFirstHalf() {
        let lastUpdated = now.addingTimeInterval(-10) // 10s old, window 100s
        #expect(policy.status(lastUpdated: lastUpdated, now: now) == .fresh)
    }

    @Test("data past the halfway point is stale")
    func staleAfterHalf() {
        let lastUpdated = now.addingTimeInterval(-60) // 60s old > 50s half
        #expect(policy.status(lastUpdated: lastUpdated, now: now) == .stale)
    }

    @Test("data older than the window is expired")
    func expiredBeyondWindow() {
        let lastUpdated = now.addingTimeInterval(-150) // 150s old > 100s
        #expect(policy.status(lastUpdated: lastUpdated, now: now) == .expired)
    }

    @Test("boundary at exactly the window is expired")
    func expiredAtBoundary() {
        let lastUpdated = now.addingTimeInterval(-100)
        #expect(policy.status(lastUpdated: lastUpdated, now: now) == .expired)
    }

    @Test("future timestamps (clock skew) are treated as fresh")
    func freshOnClockSkew() {
        let lastUpdated = now.addingTimeInterval(50)
        #expect(policy.status(lastUpdated: lastUpdated, now: now) == .fresh)
    }
}
