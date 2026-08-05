//
//  CityDetailView.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// City Detail: hero image, overview, travel tips, a popular-places preview, and
/// a link to all places. Renders from the cached city immediately and updates as
/// places stream in from the store.
struct CityDetailView: View {
    let cityId: String
    @Environment(AppEnvironment.self) private var environment
    @State private var model: CityDetailViewModel

    init(cityId: String) {
        self.cityId = cityId
        _model = State(initialValue: CityDetailViewModel(cityId: cityId))
    }

    var body: some View {
        Group {
            if let city = model.state.city {
                detail(for: city)
            } else if model.state.isLoading {
                LoadingView(message: "Loading city…")
            } else {
                ErrorView(message: model.state.errorMessage ?? "This city isn't available.") {
                    Task { await model.refresh() }
                }
            }
        }
        .navigationTitle(model.state.city?.name ?? "City")
        .navigationBarTitleDisplayMode(.inline)
        .background(Theme.Color.background)
        .refreshable { await model.refresh() }
        .task { await model.observe(environment: environment) }
    }

    private func detail(for city: City) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                RemoteImage(url: city.imageURL)
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
                    .clipped()

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    if !model.state.isOnline {
                        OfflineBanner()
                    }

                    header(city)
                    overview(city)

                    if !city.travelTips.isEmpty {
                        travelTips(city)
                    }

                    popularPlaces()
                }
                .padding(Theme.Spacing.lg)
            }
        }
    }

    private func header(_ city: City) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text(city.name).font(Theme.Font.title)
                Spacer(minLength: 0)
                CacheStatusChip(status: city.cacheStatus)
            }
            Text(city.country)
                .font(Theme.Font.headline)
                .foregroundStyle(Theme.Color.secondaryText)
            if let lastSyncText = model.state.lastSyncText {
                Label("Last synced \(lastSyncText)", systemImage: "clock.arrow.circlepath")
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)
            }
        }
    }

    private func overview(_ city: City) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Overview").font(Theme.Font.headline)
            Text(city.description)
                .font(Theme.Font.body)
                .foregroundStyle(Theme.Color.primaryText)
        }
    }

    private func travelTips(_ city: City) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Travel Tips").font(Theme.Font.headline)
            ForEach(Array(city.travelTips.enumerated()), id: \.offset) { _, tip in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(Theme.Color.accent)
                    Text(tip).font(Theme.Font.body)
                }
            }
        }
    }

    @ViewBuilder
    private func popularPlaces() -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Popular Places").font(Theme.Font.headline)
                Spacer(minLength: 0)
                if !model.state.places.isEmpty {
                    NavigationLink(value: Route.places(cityId: cityId)) {
                        Text("See all").font(Theme.Font.caption)
                    }
                }
            }

            if model.state.places.isEmpty {
                Text(model.state.isOnline ? "Loading places…" : "Places will appear once you're back online.")
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)
            } else {
                ForEach(model.state.places.prefix(5)) { place in
                    PlacePreviewRow(place: place)
                }
            }
        }
    }
}

/// Compact place row used in the City Detail preview. The full `PlaceCard`
/// arrives with the Places screen in Phase 4.
private struct PlacePreviewRow: View {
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
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    NavigationStack {
        CityDetailView(cityId: "paris")
            .environment(AppEnvironment.preview())
    }
}
