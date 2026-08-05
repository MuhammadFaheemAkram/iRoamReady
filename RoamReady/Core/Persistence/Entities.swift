//
//  Entities.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import SwiftData

/// SwiftData persistence model for a city.
///
/// Note the property is named `summary` rather than `description`: SwiftData
/// models bridge onto `NSManagedObject`, whose `NSObject.description` would clash
/// with a stored `description` property. Mappers translate `summary` ↔ the domain
/// `City.description`.
@Model
final class CityEntity {
    @Attribute(.unique) var id: String
    var name: String
    var country: String
    var summary: String
    var imageURLString: String?
    var travelTips: [String]
    /// When this record was last written from the remote service — the basis for
    /// all cache-freshness calculations.
    var lastUpdated: Date

    @Relationship(deleteRule: .cascade, inverse: \PlaceEntity.city)
    var places: [PlaceEntity]

    init(
        id: String,
        name: String,
        country: String,
        summary: String,
        imageURLString: String?,
        travelTips: [String],
        lastUpdated: Date,
        places: [PlaceEntity] = []
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.summary = summary
        self.imageURLString = imageURLString
        self.travelTips = travelTips
        self.lastUpdated = lastUpdated
        self.places = places
    }
}

/// SwiftData persistence model for a place. `cityName` is denormalised so saved
/// places survive a city-cache clear and remain groupable offline.
@Model
final class PlaceEntity {
    @Attribute(.unique) var id: String
    var cityId: String
    var cityName: String
    var name: String
    var summary: String
    var categoryRaw: String
    var imageURLString: String?
    var rating: Double
    var isSaved: Bool
    var lastUpdated: Date

    var city: CityEntity?

    init(
        id: String,
        cityId: String,
        cityName: String,
        name: String,
        summary: String,
        categoryRaw: String,
        imageURLString: String?,
        rating: Double,
        isSaved: Bool,
        lastUpdated: Date,
        city: CityEntity? = nil
    ) {
        self.id = id
        self.cityId = cityId
        self.cityName = cityName
        self.name = name
        self.summary = summary
        self.categoryRaw = categoryRaw
        self.imageURLString = imageURLString
        self.rating = rating
        self.isSaved = isSaved
        self.lastUpdated = lastUpdated
        self.city = city
    }
}

/// SwiftData model for an itinerary and its ordered stops.
@Model
final class ItineraryEntity {
    @Attribute(.unique) var id: String
    var title: String
    var cityId: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \ItineraryPlaceEntity.itinerary)
    var places: [ItineraryPlaceEntity]

    init(id: String, title: String, cityId: String, createdAt: Date, places: [ItineraryPlaceEntity] = []) {
        self.id = id
        self.title = title
        self.cityId = cityId
        self.createdAt = createdAt
        self.places = places
    }
}

@Model
final class ItineraryPlaceEntity {
    @Attribute(.unique) var id: String
    var placeId: String
    var name: String
    var isVisited: Bool
    var order: Int

    var itinerary: ItineraryEntity?

    init(id: String, placeId: String, name: String, isVisited: Bool, order: Int, itinerary: ItineraryEntity? = nil) {
        self.id = id
        self.placeId = placeId
        self.name = name
        self.isVisited = isVisited
        self.order = order
        self.itinerary = itinerary
    }
}

/// Single-row model recording the outcome of sync operations. Persisting this in
/// SwiftData (rather than `UserDefaults`) keeps sync history alongside the data
/// it describes and lets the Sync Center observe it as part of the store.
@Model
final class SyncMetadata {
    /// Stable identifier for the single metadata row.
    @Attribute(.unique) var id: String
    var lastSuccessfulSync: Date?
    var lastFailedSync: Date?

    init(id: String = "singleton", lastSuccessfulSync: Date? = nil, lastFailedSync: Date? = nil) {
        self.id = id
        self.lastSuccessfulSync = lastSuccessfulSync
        self.lastFailedSync = lastFailedSync
    }
}
