//
//  CityCard.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// List cell summarising a city: image, name, country, short description, cache
/// freshness, and a "last updated" indicator. Purely presentational — it takes a
/// domain `City` and renders it.
struct CityCard: View {
    let city: City
    /// "Now", injected so the relative "updated" label is stable in previews/tests.
    var now: Date = Date()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RemoteImage(url: city.imageURL)
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .clipped()

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(city.name)
                        .font(Theme.Font.headline)
                    Spacer(minLength: Theme.Spacing.sm)
                    Text(city.country)
                        .font(Theme.Font.caption)
                        .foregroundStyle(Theme.Color.secondaryText)
                }

                Text(city.description)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)
                    .lineLimit(2)

                HStack {
                    CacheStatusChip(status: city.cacheStatus)
                    Spacer(minLength: 0)
                    Label(RelativeTime.string(for: city.lastUpdated, relativeTo: now), systemImage: "clock")
                        .font(Theme.Font.caption)
                        .foregroundStyle(Theme.Color.secondaryText)
                }
                .padding(.top, Theme.Spacing.xs)
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.Color.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
    }
}

#Preview {
    CityCard(
        city: City(
            id: "paris", name: "Paris", country: "France",
            description: "The City of Light, famed for its art, cafés, and iconic boulevards.",
            imageURL: nil, travelTips: [], lastUpdated: Date().addingTimeInterval(-3600), cacheStatus: .fresh
        )
    )
    .padding()
}
