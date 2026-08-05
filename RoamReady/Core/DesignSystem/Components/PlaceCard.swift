//
//  PlaceCard.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// List cell for a place: image, name, category, rating, and a bookmark toggle
/// that saves/unsaves it for offline use. Saved places show an "Available
/// offline" indicator so the offline-first guarantee is visible.
struct PlaceCard: View {
    let place: Place
    let onToggleSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RemoteImage(url: place.imageURL)
                .frame(height: 130)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(alignment: .topTrailing) {
                    saveButton
                        .padding(Theme.Spacing.sm)
                }

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(place.name)
                        .font(Theme.Font.headline)
                    Spacer(minLength: Theme.Spacing.sm)
                    Label(String(format: "%.1f", place.rating), systemImage: "star.fill")
                        .font(Theme.Font.caption)
                        .foregroundStyle(.yellow)
                }

                Label(place.category.title, systemImage: place.category.systemImage)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)

                Text(place.description)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.secondaryText)
                    .lineLimit(2)

                if place.isSaved {
                    Label("Available offline", systemImage: "arrow.down.circle.fill")
                        .font(Theme.Font.caption)
                        .foregroundStyle(Theme.Color.online)
                        .padding(.top, Theme.Spacing.xs)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.Color.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
    }

    private var saveButton: some View {
        Button(action: onToggleSave) {
            Image(systemName: place.isSaved ? "bookmark.fill" : "bookmark")
                .font(.headline)
                .foregroundStyle(place.isSaved ? Theme.Color.accent : .white)
                .padding(Theme.Spacing.sm)
                .background(.ultraThinMaterial, in: Circle())
        }
        .accessibilityLabel(place.isSaved ? "Remove \(place.name) from saved" : "Save \(place.name) offline")
    }
}

#Preview {
    PlaceCard(
        place: Place(
            id: "eiffel", cityId: "paris", name: "Eiffel Tower",
            description: "The 330-metre wrought-iron landmark offering panoramic views.",
            category: .landmark, imageURL: nil, rating: 4.7, isSaved: true, cityName: "Paris"
        ),
        onToggleSave: {}
    )
    .padding()
}
