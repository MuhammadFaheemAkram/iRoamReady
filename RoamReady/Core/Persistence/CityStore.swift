//
//  CityStore.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import SwiftData

/// Low-level SwiftData access for cities. Stores own all reads/writes against a
/// `ModelContext` and notify the shared `PersistenceObserver` after every commit
/// so observing repositories re-emit. All access is main-actor isolated because
/// `ModelContext` and `@Model` objects are not `Sendable`.
@MainActor
final class CityStore {
    private let context: ModelContext
    private let observer: PersistenceObserver

    init(context: ModelContext, observer: PersistenceObserver) {
        self.context = context
        self.observer = observer
    }

    func fetchAll() throws -> [CityEntity] {
        let descriptor = FetchDescriptor<CityEntity>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor)
    }

    func fetch(id: String) throws -> CityEntity? {
        var descriptor = FetchDescriptor<CityEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func count() throws -> Int {
        try context.fetchCount(FetchDescriptor<CityEntity>())
    }

    /// Inserts new cities and updates existing ones (matched by id), then commits
    /// and notifies observers. This is the write half of the offline-first loop:
    /// remote data lands in SwiftData here, and the UI updates from the store.
    func upsert(_ dtos: [CityDTO], now: Date) throws {
        for dto in dtos {
            if let existing = try fetch(id: dto.id) {
                CityMapper.update(existing, from: dto, now: now)
            } else {
                context.insert(CityMapper.makeEntity(from: dto, now: now))
            }
        }
        try commit()
    }

    /// Deletes all cached cities. Their places cascade-delete via the
    /// relationship, except saved places, which `PlaceStore` protects separately
    /// (by detaching them) before this is called.
    ///
    /// Uses per-object deletes so SwiftData applies the cascade/nullify
    /// relationship rules; a batch delete cannot satisfy the mandatory inverse.
    func deleteAll() throws {
        for city in try fetchAll() {
            context.delete(city)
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
