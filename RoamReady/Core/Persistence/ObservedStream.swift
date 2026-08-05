//
//  ObservedStream.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Builds an `AsyncStream` that emits a fresh snapshot from the local store now
/// and again on every subsequent change.
///
/// This is the reusable heart of the offline-first read path: subscribe →
/// immediately receive cached data → receive updated data whenever any write
/// notifies the shared `PersistenceObserver`. The `fetch` closure is
/// main-actor-isolated so it can safely read `@Model` objects and map them to
/// `Sendable` domain values before they're yielded.
@MainActor
func makeObservedStream<Value: Sendable>(
    observer: PersistenceObserver,
    fetch: @escaping @MainActor () -> Value
) -> AsyncStream<Value> {
    AsyncStream { continuation in
        let id = UUID()
        continuation.yield(fetch())
        observer.addListener(id: id) {
            continuation.yield(fetch())
        }
        continuation.onTermination = { _ in
            Task { @MainActor in observer.removeListener(id: id) }
        }
    }
}
