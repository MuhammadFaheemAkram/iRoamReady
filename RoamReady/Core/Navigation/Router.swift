//
//  Router.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Observable navigation path for a single `NavigationStack`.
///
/// Each tab owns its own `Router` so navigation state is isolated per tab. The
/// router exposes intent methods (`push`, `pop`, `popToRoot`) rather than letting
/// views mutate the path directly, keeping navigation logic testable and
/// centralised.
@Observable
@MainActor
final class Router {
    /// The stack of pushed destinations. Bound to a `NavigationStack(path:)`.
    var path: [Route] = []

    func push(_ route: Route) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
