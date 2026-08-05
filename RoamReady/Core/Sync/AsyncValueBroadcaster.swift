//
//  AsyncValueBroadcaster.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Broadcasts the latest value of a `Sendable` type to any number of concurrent
/// `AsyncStream` observers, replaying the current value to each new subscriber.
///
/// `AsyncStream` is single-consumer, so to support multiple observers we keep a
/// set of continuations and fan out to all of them. State is guarded by a lock,
/// which is why the type is `@unchecked Sendable`: the unchecked part is the
/// promise that every access to `value`/`continuations` goes through `lock`.
nonisolated final class AsyncValueBroadcaster<Element: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Element
    private var continuations: [UUID: AsyncStream<Element>.Continuation] = [:]

    init(_ initial: Element) {
        self.value = initial
    }

    /// The most recently broadcast value.
    var current: Element {
        lock.lock(); defer { lock.unlock() }
        return value
    }

    /// A new stream that immediately replays the current value, then yields every
    /// subsequent update until the consumer stops iterating.
    func stream() -> AsyncStream<Element> {
        AsyncStream { continuation in
            let id = UUID()
            lock.lock()
            continuations[id] = continuation
            let snapshot = value
            lock.unlock()

            continuation.yield(snapshot)
            continuation.onTermination = { [weak self] _ in
                self?.remove(id)
            }
        }
    }

    /// Updates the current value and fans it out to all active observers.
    func send(_ newValue: Element) {
        lock.lock()
        value = newValue
        let active = Array(continuations.values)
        lock.unlock()

        for continuation in active {
            continuation.yield(newValue)
        }
    }

    private func remove(_ id: UUID) {
        lock.lock(); defer { lock.unlock() }
        continuations[id] = nil
    }
}
