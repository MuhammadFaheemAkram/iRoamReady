//
//  SavedTab.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Saved Places tab root. Fully offline in later phases; placeholder for now.
struct SavedTab: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            SavedView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .cityDetail(let cityId):
                        CityDetailView(cityId: cityId)
                    case .places(let cityId):
                        PlacesView(cityId: cityId)
                    }
                }
        }
        .environment(router)
    }
}

#Preview {
    SavedTab()
        .environment(AppEnvironment.preview())
}
