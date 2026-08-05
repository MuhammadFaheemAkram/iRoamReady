//
//  SettingsViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for the Settings screen.
struct SettingsState: Equatable {
    var settings: AppSettings = .default
    var isResetting = false
    var errorMessage: String? = nil
}

/// Drives Settings. Observes the persisted settings and applies changes through
/// the settings store (`@AppStorage`-backed), plus the destructive cache-clear
/// and reset-demo-data actions.
@MainActor
@Observable
final class SettingsViewModel {
    private(set) var state = SettingsState()

    /// Selectable cache-expiration windows, in hours.
    static let cacheExpirationOptions = [1, 6, 12, 24, 48, 168]

    private var observeSettings: ObserveSettingsUseCase?
    private var updateTheme: UpdateThemeUseCase?
    private var updateAutoSync: UpdateAutoSyncUseCase?
    private var updateCacheExpiration: UpdateCacheExpirationUseCase?
    private var clearCache: ClearCacheUseCase?
    private var resetDemo: ResetDemoDataUseCase?
    private var isConfigured = false

    func observe(environment: AppEnvironment) async {
        configure(environment)
        guard let observeSettings else { return }
        for await settings in observeSettings() {
            state.settings = settings
        }
    }

    func setTheme(_ theme: AppTheme) { updateTheme?(theme) }
    func setAutoSync(_ enabled: Bool) { updateAutoSync?(enabled) }
    func setCacheExpiration(hours: Int) { updateCacheExpiration?(hours: hours) }

    func clearCacheNow() {
        do { try clearCache?() }
        catch { state.errorMessage = (error as? AppError)?.errorDescription ?? "Couldn't clear cache." }
    }

    func resetDemoData() async {
        state.errorMessage = nil
        state.isResetting = true
        defer { state.isResetting = false }
        do {
            try await resetDemo?()
        } catch {
            state.errorMessage = (error as? AppError)?.errorDescription
                ?? "Couldn't reset demo data (are you offline?)."
        }
    }

    /// Human label for a cache-expiration option.
    static func expirationLabel(hours: Int) -> String {
        switch hours {
        case 1: "1 hour"
        case let h where h < 24: "\(h) hours"
        case 24: "1 day"
        case let h where h % 24 == 0: "\(h / 24) days"
        default: "\(hours) hours"
        }
    }

    /// Wires the use cases. Called by `observe`, and callable directly (e.g. by
    /// tests) so actions are safe to invoke before the observation loop starts.
    func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeSettings = ObserveSettingsUseCase(repository: environment.settingsRepository)
        updateTheme = UpdateThemeUseCase(repository: environment.settingsRepository)
        updateAutoSync = UpdateAutoSyncUseCase(repository: environment.settingsRepository)
        updateCacheExpiration = UpdateCacheExpirationUseCase(repository: environment.settingsRepository)
        clearCache = ClearCacheUseCase(repository: environment.syncRepository)
        resetDemo = ResetDemoDataUseCase(repository: environment.syncRepository)
        isConfigured = true
    }
}
