//
//  AppError.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// The single error type surfaced to the domain and UI layers.
///
/// Lower layers (networking, persistence) translate their failures into an
/// `AppError` so that view models and views reason about a small, stable set of
/// cases rather than leaking `URLError`, `DecodingError`, or SwiftData errors
/// upward.
enum AppError: Error, Sendable, Equatable {
    /// The device (or the simulated network) is offline.
    case offline
    /// The remote service returned a failure.
    case server(String)
    /// A response could not be decoded.
    case decoding
    /// A requested resource does not exist.
    case notFound
    /// Reading or writing the local store failed.
    case persistence(String)
    /// Anything not covered above.
    case unknown
}

extension AppError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .offline:
            "You're offline. Showing cached data where available."
        case .server(let message):
            "The travel service failed: \(message)"
        case .decoding:
            "We couldn't read the data from the travel service."
        case .notFound:
            "We couldn't find what you were looking for."
        case .persistence(let message):
            "A local storage error occurred: \(message)"
        case .unknown:
            "Something went wrong. Please try again."
        }
    }
}
