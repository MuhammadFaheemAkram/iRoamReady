//
//  SettingsView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// The Settings screen: appearance, auto-sync, cache expiration, destructive data
/// actions, and an About section. All preferences are `@AppStorage`-backed via
/// the settings store.
struct SettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model = SettingsViewModel()
    @State private var showClearConfirmation = false
    @State private var showResetConfirmation = false

    var body: some View {
        Form {
            appearanceSection
            syncSection
            dataSection
            aboutSection
        }
        .navigationTitle("Settings")
        .task { await model.observe(environment: environment) }
        .confirmationDialog(
            "Clear cached cities and places? Saved places are kept.",
            isPresented: $showClearConfirmation, titleVisibility: .visible
        ) {
            Button("Clear Cache", role: .destructive) { model.clearCacheNow() }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Reset all demo data? This removes saved places and itineraries, then reloads from the bundled data.",
            isPresented: $showResetConfirmation, titleVisibility: .visible
        ) {
            Button("Reset Demo Data", role: .destructive) { Task { await model.resetDemoData() } }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Sections

    private var themeBinding: Binding<AppTheme> {
        Binding(get: { model.state.settings.theme }, set: { model.setTheme($0) })
    }

    private var autoSyncBinding: Binding<Bool> {
        Binding(get: { model.state.settings.autoSyncEnabled }, set: { model.setAutoSync($0) })
    }

    private var cacheExpirationBinding: Binding<Int> {
        Binding(get: { model.state.settings.cacheExpirationHours }, set: { model.setCacheExpiration(hours: $0) })
    }

    private var appearanceSection: some View {
        Section("Appearance") {
            Picker("Theme", selection: themeBinding) {
                ForEach(AppTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var syncSection: some View {
        Section {
            Toggle("Auto-sync", isOn: autoSyncBinding)
            Picker("Cache expiration", selection: cacheExpirationBinding) {
                ForEach(SettingsViewModel.cacheExpirationOptions, id: \.self) { hours in
                    Text(SettingsViewModel.expirationLabel(hours: hours)).tag(hours)
                }
            }
        } header: {
            Text("Sync")
        } footer: {
            Text("Cache expiration controls when cached data is considered stale, then expired.")
        }
    }

    private var dataSection: some View {
        Section {
            Button {
                showClearConfirmation = true
            } label: {
                Label("Clear Cache", systemImage: "trash")
            }
            Button(role: .destructive) {
                showResetConfirmation = true
            } label: {
                HStack {
                    Label("Reset Demo Data", systemImage: "arrow.counterclockwise")
                    if model.state.isResetting {
                        Spacer()
                        ProgressView().controlSize(.small)
                    }
                }
            }
            .disabled(model.state.isResetting)

            if let error = model.state.errorMessage {
                Text(error).font(Theme.Font.caption).foregroundStyle(Theme.Color.error)
            }
        } header: {
            Text("Data")
        } footer: {
            Text("Clearing keeps saved places. Reset wipes everything and reloads the bundled demo data.")
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("App", value: "RoamReady")
            LabeledContent("Version", value: Self.appVersion)
            Text("An offline-first travel guide. The UI always reads from a local SwiftData store; the network only ever writes into it.")
                .font(Theme.Font.caption)
                .foregroundStyle(Theme.Color.secondaryText)
        }
    }

    private static var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environment(AppEnvironment.preview())
    }
}
