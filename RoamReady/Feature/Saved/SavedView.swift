//
//  SavedView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// The Saved screen: saved places grouped by city, fully offline. Rows link to
/// the city's detail; swipe to remove. No network is ever required here.
struct SavedView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model = SavedViewModel()

    var body: some View {
        content
            .navigationTitle("Saved")
            .task { await model.observe(environment: environment) }
    }

    @ViewBuilder
    private var content: some View {
        let state = model.state
        if state.isLoading && state.isEmpty {
            LoadingView(message: "Loading saved places…")
        } else if state.isEmpty {
            EmptyStateView(
                systemImage: "bookmark",
                title: "No Saved Places",
                message: "Save places from a city to keep them here — available offline, anytime."
            )
        } else {
            savedList(state)
        }
    }

    private func savedList(_ state: SavedState) -> some View {
        List {
            Section {
                Label("Saved places are always available offline.", systemImage: "arrow.down.circle.fill")
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.online)
                    .listRowBackground(Color.clear)
            }

            ForEach(state.groups) { group in
                Section(group.cityName) {
                    ForEach(group.places) { place in
                        NavigationLink(value: Route.cityDetail(cityId: place.cityId)) {
                            SavedPlaceRow(place: place)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                model.remove(place)
                            } label: {
                                Label("Remove", systemImage: "bookmark.slash")
                            }
                        }
                    }
                }
            }
        }
    }
}

/// Compact row for a saved place in the grouped Saved list.
private struct SavedPlaceRow: View {
    let place: Place

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: place.category.systemImage)
                .frame(width: 28)
                .foregroundStyle(Theme.Color.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(place.name).font(Theme.Font.body)
                Text(place.category.title)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)
            }
            Spacer(minLength: 0)
            Label(String(format: "%.1f", place.rating), systemImage: "star.fill")
                .font(Theme.Font.caption)
                .foregroundStyle(.yellow)
        }
    }
}

#Preview {
    NavigationStack {
        SavedView()
            .environment(AppEnvironment.preview())
    }
}
