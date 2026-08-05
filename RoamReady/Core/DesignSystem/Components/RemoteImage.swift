//
//  RemoteImage.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Thin `AsyncImage` wrapper with consistent placeholder and failure states.
///
/// Because images load over the network, they are treated as a best-effort
/// enhancement: when offline (or a load fails) the card still renders with a
/// tasteful placeholder rather than breaking the offline-first experience.
struct RemoteImage: View {
    let url: URL?

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            case .empty:
                placeholder.overlay(ProgressView())
            case .failure:
                placeholder.overlay(
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(Theme.Color.secondaryText)
                )
            @unknown default:
                placeholder
            }
        }
    }

    private var placeholder: some View {
        Theme.Color.surface
    }
}
