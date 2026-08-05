//
//  SyncMetadataStore.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import SwiftData

/// Persists and reads the single `SyncMetadata` row recording sync history.
@MainActor
final class SyncMetadataStore {
    private let context: ModelContext
    private let observer: PersistenceObserver

    init(context: ModelContext, observer: PersistenceObserver) {
        self.context = context
        self.observer = observer
    }

    /// Read-only fetch of the metadata row, or `nil` if it doesn't exist yet.
    /// Used on the observe path so reading state never causes a write.
    func fetch() throws -> SyncMetadata? {
        var descriptor = FetchDescriptor<SyncMetadata>()
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// Returns the singleton metadata row, creating it on first access.
    func loadOrCreate() throws -> SyncMetadata {
        var descriptor = FetchDescriptor<SyncMetadata>()
        descriptor.fetchLimit = 1
        if let existing = try context.fetch(descriptor).first {
            return existing
        }
        let created = SyncMetadata()
        context.insert(created)
        try context.save()
        return created
    }

    func recordSuccess(at date: Date) throws {
        let metadata = try loadOrCreate()
        metadata.lastSuccessfulSync = date
        try commit()
    }

    func recordFailure(at date: Date) throws {
        let metadata = try loadOrCreate()
        metadata.lastFailedSync = date
        try commit()
    }

    /// Clears recorded sync history. Used by "reset demo data".
    func reset() throws {
        guard let metadata = try fetch() else { return }
        metadata.lastSuccessfulSync = nil
        metadata.lastFailedSync = nil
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
