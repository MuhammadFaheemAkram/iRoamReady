//
//  PersistenceObserver.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// A tiny in-process change bus that lets repositories turn SwiftData into an
/// observable source of truth.
///
/// SwiftData on iOS 17 has no first-party "observe this query as an
/// `AsyncStream`" API. Because *every* write in this app goes through a store,
/// we can model observation explicitly: each active stream registers a listener
/// here; whenever any store commits a change it calls ``notifyChange()``, and all
/// listeners re-fetch and re-emit. Emissions are idempotent snapshots, so an
/// occasional extra emit is harmless.
///
/// Everything runs on the main actor, so the listener bookkeeping needs no
/// locking and the `@Model` objects fetched inside listeners never cross actors.
@MainActor
final class PersistenceObserver {
    private var listeners: [UUID: () -> Void] = [:]

    /// Registers `block` to run on every change until ``removeListener(_:)`` is
    /// called with the same id.
    func addListener(id: UUID, _ block: @escaping () -> Void) {
        listeners[id] = block
    }

    func removeListener(id: UUID) {
        listeners[id] = nil
    }

    /// Notifies every registered listener that the store changed.
    func notifyChange() {
        for listener in listeners.values {
            listener()
        }
    }
}
