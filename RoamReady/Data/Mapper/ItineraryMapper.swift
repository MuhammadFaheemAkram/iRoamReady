//
//  ItineraryMapper.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Translation from `ItineraryEntity` → domain `Itinerary`, ordering stops by
/// their stored `order`.
enum ItineraryMapper {
    static func toDomain(_ entity: ItineraryEntity) -> Itinerary {
        let stops = entity.places
            .sorted { $0.order < $1.order }
            .map { ItineraryPlace(id: $0.id, placeId: $0.placeId, name: $0.name, isVisited: $0.isVisited, order: $0.order) }
        return Itinerary(id: entity.id, title: entity.title, cityId: entity.cityId, places: stops)
    }
}
