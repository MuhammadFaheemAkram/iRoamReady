//
//  Itinerary.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// A single planned stop within an itinerary.
nonisolated struct ItineraryPlace: Identifiable, Sendable, Equatable {
    let id: String
    let placeId: String
    let name: String
    var isVisited: Bool
    var order: Int
}

/// A simple trip plan built from saved places. Fully offline: created, reordered,
/// and marked-visited entirely against the local store.
nonisolated struct Itinerary: Identifiable, Sendable, Equatable {
    let id: String
    var title: String
    let cityId: String
    var places: [ItineraryPlace]
}
