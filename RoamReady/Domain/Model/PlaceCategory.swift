//
//  PlaceCategory.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// The category a place belongs to. Backed by a raw `String` so it maps cleanly
/// to/from DTOs and the persistence layer.
nonisolated enum PlaceCategory: String, CaseIterable, Sendable, Equatable, Identifiable {
    case landmark
    case museum
    case food
    case nature
    case shopping
    case culture

    var id: String { rawValue }

    var title: String {
        switch self {
        case .landmark: "Landmark"
        case .museum: "Museum"
        case .food: "Food"
        case .nature: "Nature"
        case .shopping: "Shopping"
        case .culture: "Culture"
        }
    }

    var systemImage: String {
        switch self {
        case .landmark: "building.columns"
        case .museum: "photo.artframe"
        case .food: "fork.knife"
        case .nature: "leaf"
        case .shopping: "bag"
        case .culture: "theatermasks"
        }
    }

    /// Lenient parse used by mappers; unknown/legacy strings fall back to
    /// `.landmark` rather than dropping the record.
    static func from(_ raw: String) -> PlaceCategory {
        PlaceCategory(rawValue: raw.lowercased()) ?? .landmark
    }
}
