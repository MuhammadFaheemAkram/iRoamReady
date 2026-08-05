//
//  SettingsStore.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Persists user preferences in `UserDefaults` and exposes them as an observable
/// value type. Views never read `UserDefaults` directly — they observe the
/// derived `AppSettings` through the settings repository, keeping preference
/// storage swappable and testable (tests inject a private `UserDefaults` suite).
@MainActor
final class SettingsStore {
    private enum Key {
        static let theme = "settings.theme"
        static let autoSync = "settings.autoSyncEnabled"
        static let cacheExpirationHours = "settings.cacheExpirationHours"
    }

    private let defaults: UserDefaults
    private var continuations: [UUID: AsyncStream<AppSettings>.Continuation] = [:]

    /// The current settings snapshot, kept in memory and mirrored to `defaults`.
    private(set) var current: AppSettings

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.current = SettingsStore.load(from: defaults)
    }

    /// A stream that replays the current settings, then yields on every change.
    func settingsStream() -> AsyncStream<AppSettings> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.yield(current)
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in self?.continuations[id] = nil }
            }
        }
    }

    /// Applies a mutation, persists it, and notifies observers.
    func update(_ transform: (inout AppSettings) -> Void) {
        var updated = current
        transform(&updated)
        guard updated != current else { return }
        current = updated
        persist(updated)
        for continuation in continuations.values {
            continuation.yield(updated)
        }
    }

    // MARK: - Persistence

    private func persist(_ settings: AppSettings) {
        defaults.set(settings.theme.rawValue, forKey: Key.theme)
        defaults.set(settings.autoSyncEnabled, forKey: Key.autoSync)
        defaults.set(settings.cacheExpirationHours, forKey: Key.cacheExpirationHours)
    }

    private static func load(from defaults: UserDefaults) -> AppSettings {
        let theme = (defaults.string(forKey: Key.theme)).flatMap(AppTheme.init(rawValue:)) ?? AppSettings.default.theme
        let autoSync = defaults.object(forKey: Key.autoSync) as? Bool ?? AppSettings.default.autoSyncEnabled
        let hours = defaults.object(forKey: Key.cacheExpirationHours) as? Int ?? AppSettings.default.cacheExpirationHours
        return AppSettings(theme: theme, autoSyncEnabled: autoSync, cacheExpirationHours: hours)
    }
}
