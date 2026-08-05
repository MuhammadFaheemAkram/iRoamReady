//
//  NetworkMonitor.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import Network

/// Abstraction over connectivity. Exposed as a protocol so the app can run
/// against a real `NWPathMonitor` in production *or* a togglable fake for the
/// offline-first demo, without any caller knowing the difference.
protocol NetworkMonitor: Sendable {
    /// Emits the current online state immediately, then every change.
    nonisolated var isOnline: AsyncStream<Bool> { get }
    /// Synchronous snapshot of the latest known state.
    nonisolated var isCurrentlyOnline: Bool { get }
}

/// Production monitor backed by `NWPathMonitor`. Connectivity changes are
/// observed on a background queue and rebroadcast to all subscribers.
nonisolated final class RealNetworkMonitor: NetworkMonitor, @unchecked Sendable {
    private let broadcaster: AsyncValueBroadcaster<Bool>
    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.bitfuse.roamready.network-monitor")

    init() {
        self.monitor = NWPathMonitor()
        // Optimistically assume online until the first path update arrives.
        self.broadcaster = AsyncValueBroadcaster(true)
        monitor.pathUpdateHandler = { [broadcaster] path in
            broadcaster.send(path.status == .satisfied)
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    var isOnline: AsyncStream<Bool> { broadcaster.stream() }
    var isCurrentlyOnline: Bool { broadcaster.current }
}

/// Demo monitor whose online state can be flipped from the UI (Sync Center /
/// Settings), driving the app's offline behaviour on demand. Defaults to online.
nonisolated final class FakeNetworkMonitor: NetworkMonitor, @unchecked Sendable {
    private let broadcaster: AsyncValueBroadcaster<Bool>

    init(isOnline: Bool = true) {
        self.broadcaster = AsyncValueBroadcaster(isOnline)
    }

    var isOnline: AsyncStream<Bool> { broadcaster.stream() }
    var isCurrentlyOnline: Bool { broadcaster.current }

    /// Sets connectivity, notifying all observers.
    func setOnline(_ online: Bool) {
        broadcaster.send(online)
    }

    /// Convenience toggle for the demo controls.
    func toggle() {
        broadcaster.send(!broadcaster.current)
    }
}
