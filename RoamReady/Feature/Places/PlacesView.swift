//
//  PlacesView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// The Places screen: a city's places read from the store, with category chips,
/// search, and per-place save/unsave. Renders cached places offline; refresh is
/// best-effort and never clears the list on failure.
struct PlacesView: View {
    let cityId: String
    @Environment(AppEnvironment.self) private var environment
    @State private var model: PlacesViewModel

    init(cityId: String) {
        self.cityId = cityId
        _model = State(initialValue: PlacesViewModel(cityId: cityId))
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            CategoryFilterChips(selection: $model.selectedCategory)
                .padding(.top, Theme.Spacing.sm)
            content
        }
        .background(Theme.Color.background)
        .navigationTitle(model.state.cityName.isEmpty ? "Places" : model.state.cityName)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $model.searchText, prompt: "Search places")
        .refreshable { await model.refresh() }
        .task { await model.observe(environment: environment) }
    }

    @ViewBuilder
    private var content: some View {
        let state = model.state
        if state.isLoading && state.places.isEmpty {
            LoadingView(message: "Loading places…")
        } else if state.places.isEmpty && state.totalPlaces == 0, let error = state.errorMessage {
            ErrorView(message: error) { Task { await model.refresh() } }
        } else if state.places.isEmpty && state.totalPlaces == 0 {
            EmptyStateView(
                systemImage: "mappin.slash",
                title: "No Places Yet",
                message: state.isOnline ? "Pull down to refresh." : "Connect to load places for this city."
            )
        } else if state.places.isEmpty {
            EmptyStateView(
                systemImage: "line.3.horizontal.decrease.circle",
                title: "No Matches",
                message: "No places match your filter or search."
            )
        } else {
            placeList(state)
        }
    }

    private func placeList(_ state: PlacesState) -> some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.md) {
                if !state.isOnline {
                    OfflineBanner()
                }
                ForEach(state.places) { place in
                    PlaceCard(place: place) {
                        model.toggleSave(place)
                    }
                }
            }
            .padding(Theme.Spacing.md)
        }
    }
}

#Preview {
    NavigationStack {
        PlacesView(cityId: "paris")
            .environment(AppEnvironment.preview())
    }
}
