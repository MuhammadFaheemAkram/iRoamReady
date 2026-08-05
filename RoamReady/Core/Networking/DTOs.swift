//
//  DTOs.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Wire model for a city, matching the shape of the bundled JSON. Kept separate
/// from the domain `City` so the network format can evolve independently of the
/// rest of the app.
nonisolated struct CityDTO: Codable, Sendable, Equatable {
    let id: String
    let name: String
    let country: String
    let description: String
    let imageURL: String?
    let travelTips: [String]
}

/// Wire model for a place, matching the bundled JSON.
nonisolated struct PlaceDTO: Codable, Sendable, Equatable {
    let id: String
    let cityId: String
    let name: String
    let description: String
    let category: String
    let imageURL: String?
    let rating: Double
}
