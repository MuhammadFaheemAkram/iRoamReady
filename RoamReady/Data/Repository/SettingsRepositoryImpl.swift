//
//  SettingsRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Thin coordinator over `SettingsStore`, exposing settings as an observable
/// stream and translating intents into store mutations.
@MainActor
final class SettingsRepositoryImpl: SettingsRepository {
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
    }

    func observeSettings() -> AsyncStream<AppSettings> {
        store.settingsStream()
    }

    func setTheme(_ theme: AppTheme) {
        store.update { $0.theme = theme }
    }

    func setAutoSync(_ enabled: Bool) {
        store.update { $0.autoSyncEnabled = enabled }
    }

    func setCacheExpirationHours(_ hours: Int) {
        store.update { $0.cacheExpirationHours = hours }
    }
}
