//
//  PlaceStore.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import SwiftData

/// Low-level SwiftData access for places, including the user-owned `isSaved`
/// flag that makes a place available fully offline.
@MainActor
final class PlaceStore {
    private let context: ModelContext
    private let observer: PersistenceObserver

    init(context: ModelContext, observer: PersistenceObserver) {
        self.context = context
        self.observer = observer
    }

    func fetch(id: String) throws -> PlaceEntity? {
        var descriptor = FetchDescriptor<PlaceEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func fetch(cityId: String) throws -> [PlaceEntity] {
        let descriptor = FetchDescriptor<PlaceEntity>(
            predicate: #Predicate { $0.cityId == cityId },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }

    func fetchSaved() throws -> [PlaceEntity] {
        let descriptor = FetchDescriptor<PlaceEntity>(
            predicate: #Predicate { $0.isSaved },
            sortBy: [SortDescriptor(\.cityName), SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }

    func count() throws -> Int {
        try context.fetchCount(FetchDescriptor<PlaceEntity>())
    }

    func savedCount() throws -> Int {
        try context.fetchCount(FetchDescriptor<PlaceEntity>(predicate: #Predicate { $0.isSaved }))
    }

    /// Upserts places for a city, linking them to the parent city entity and
    /// preserving each place's existing `isSaved` state.
    func upsert(_ dtos: [PlaceDTO], cityName: String, city: CityEntity?, now: Date) throws {
        for dto in dtos {
            if let existing = try fetch(id: dto.id) {
                PlaceMapper.update(existing, from: dto, cityName: cityName, now: now)
                existing.city = city
            } else {
                let entity = PlaceMapper.makeEntity(from: dto, cityName: cityName, now: now)
                entity.city = city
                context.insert(entity)
            }
        }
        try commit()
    }

    /// Toggles the saved flag for one place — the single mutation behind the
    /// Saved tab's fully-offline behaviour.
    func setSaved(id: String, isSaved: Bool) throws {
        guard let entity = try fetch(id: id) else { throw AppError.notFound }
        entity.isSaved = isSaved
        try commit()
    }

    /// Detaches saved places from their city so a subsequent city-cache clear
    /// won't cascade-delete them.
    func detachSavedFromCities() throws {
        for place in try fetchSaved() {
            place.city = nil
        }
        try commit()
    }

    /// Deletes every place that the user has not saved.
    ///
    /// Deletes are performed per-object rather than via a batch delete because a
    /// batch delete cannot satisfy the mandatory inverse-relationship nullify on
    /// `PlaceEntity.city`.
    func deleteUnsaved() throws {
        let descriptor = FetchDescriptor<PlaceEntity>(predicate: #Predicate { $0.isSaved == false })
        for place in try context.fetch(descriptor) {
            context.delete(place)
        }
        try commit()
    }

    /// Deletes every place, including saved ones. Used only by "reset demo data".
    func deleteAll() throws {
        for place in try context.fetch(FetchDescriptor<PlaceEntity>()) {
            context.delete(place)
        }
        try commit()
    }

    private func commit() throws {
        do {
            try context.save()
        } catch {
            throw AppError.persistence(error.localizedDescription)
        }
        observer.notifyChange()
    }
}
