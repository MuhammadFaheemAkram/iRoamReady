//
//  TravelService.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// The remote travel API, defined as a protocol so the app depends on the
/// *contract* rather than a concrete client. `FakeTravelService` fulfils it from
/// bundled JSON today; a real `URLSession`-backed implementation could replace it
/// tomorrow with no changes to callers.
///
/// It is `Sendable` and its methods are non-isolated so repositories can call it
/// off the main actor.
protocol TravelService: Sendable {
    func cities() async throws -> [CityDTO]
    func cityDetails(id: String) async throws -> CityDTO
    func places(cityId: String) async throws -> [PlaceDTO]
}
