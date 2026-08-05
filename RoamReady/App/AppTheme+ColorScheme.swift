//
//  AppTheme+ColorScheme.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Maps the domain `AppTheme` to a SwiftUI `ColorScheme?` for
/// `.preferredColorScheme`. Lives in the App layer so the domain model stays
/// free of any SwiftUI dependency.
extension AppTheme {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
