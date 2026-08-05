# Data Model

RoamReady keeps three representations of its data, separated by mappers so each can change for its own reasons.

```
CityDTO   (Codable, wire shape)   ── CityMapper ──▶   CityEntity   (@Model, SwiftData)   ── CityMapper ──▶   City   (domain, Sendable)
PlaceDTO  (Codable, wire shape)   ── PlaceMapper ─▶   PlaceEntity  (@Model, SwiftData)   ── PlaceMapper ─▶   Place  (domain, Sendable)
```

- **DTO** — matches the bundled JSON / a future API. Decodable only.
- **Entity** — the on-device SwiftData `@Model`. Adds persistence concerns (`lastUpdated`, `isSaved`, relationships, denormalized `cityName`).
- **Domain** — a plain `Sendable` value type the UI observes. Adds derived state (`City.cacheStatus`).

## SwiftData entities

### `CityEntity`
| Field | Notes |
|---|---|
| `id` | `@Attribute(.unique)` |
| `name`, `country`, `summary` | `summary` avoids the `NSObject.description` clash (SwiftData bridges to Core Data) |
| `imageURLString`, `travelTips` | |
| `lastUpdated` | basis for cache freshness |
| `places` | `@Relationship(deleteRule: .cascade, inverse: \PlaceEntity.city)` |

### `PlaceEntity`
| Field | Notes |
|---|---|
| `id` | `@Attribute(.unique)` |
| `cityId`, `cityName` | `cityName` is denormalized so saved places survive a city-cache clear and group offline |
| `name`, `summary`, `categoryRaw`, `imageURLString`, `rating` | |
| `isSaved` | user-owned; never overwritten by a refresh |
| `lastUpdated` | |
| `city` | inverse to `CityEntity.places` |

### `ItineraryEntity` / `ItineraryPlaceEntity`
A trip plan and its ordered stops. `ItineraryEntity.places` cascades to `ItineraryPlaceEntity`; each stop stores `placeId`, `name`, `isVisited`, and `order`.

### `SyncMetadata`
A single-row model holding `lastSuccessfulSync` / `lastFailedSync`, observed by the Sync Center.

## Domain types

- `City`, `Place`, `Itinerary`/`ItineraryPlace`, `PlaceCategory`, `CacheStatus`, `CachePolicy`, `SyncState`, `AppSettings`/`AppTheme` — all `nonisolated Sendable` value types.

## Mappers

Pure functions in `Data/Mapper/`:
- `makeEntity(from:)`, `update(_:from:)` — DTO → entity (create/upsert), preserving `isSaved`.
- `toDomain(_:)` — entity → domain (`CityMapper.toDomain` also computes `cacheStatus` from `lastUpdated` + policy + now).

## SwiftData → Core Data

SwiftData is a modern, Swift-native layer built **on top of Core Data**:

| SwiftData | Core Data |
|---|---|
| `@Model` class | `NSManagedObject` entity |
| `ModelContainer` | `NSPersistentContainer` |
| `ModelContext` | `NSManagedObjectContext` |
| `@Attribute(.unique)` | unique constraint |
| `@Relationship(deleteRule:inverse:)` | relationship + delete rule |
| `FetchDescriptor` + `#Predicate` | `NSFetchRequest` + `NSPredicate` |

Choosing SwiftData gives Core Data's proven storage engine with type-safe, declarative Swift APIs. A team needing custom migrations, `NSFetchedResultsController`, or complex predicates could drop to Core Data without changing the *persistence concept* used here (a local single source of truth the UI observes).

One practical consequence we hit: **batch deletes** (`delete(model:where:)`) can't satisfy the mandatory inverse-relationship nullify on `PlaceEntity.city`, so deletes that touch related places are performed per-object to let SwiftData apply the cascade/nullify rules.
