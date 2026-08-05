//
//  Theme.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Central design tokens for the app: colours, spacing, radii, and typography.
///
/// Keeping these in one place means components stay visually consistent and a
/// future rebrand touches a single file. All colours resolve automatically for
/// light and dark appearance because they are derived from system colours or
/// asset-catalog colours that ship both variants.
enum Theme {
    enum Color {
        static let accent = SwiftUI.Color.accentColor
        static let background = SwiftUI.Color(.systemGroupedBackground)
        static let surface = SwiftUI.Color(.secondarySystemGroupedBackground)
        static let primaryText = SwiftUI.Color(.label)
        static let secondaryText = SwiftUI.Color(.secondaryLabel)
        static let separator = SwiftUI.Color(.separator)

        // Semantic status colours reused by sync / cache indicators.
        static let online = SwiftUI.Color.green
        static let offline = SwiftUI.Color.orange
        static let error = SwiftUI.Color.red
        static let stale = SwiftUI.Color.yellow
    }

    /// 4-point spacing scale. Prefer these over magic numbers in layouts.
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
    }

    /// Semantic font helpers. These map onto Dynamic Type text styles so the UI
    /// scales with the user's accessibility settings.
    enum Font {
        static let title = SwiftUI.Font.title2.weight(.bold)
        static let headline = SwiftUI.Font.headline
        static let body = SwiftUI.Font.body
        static let caption = SwiftUI.Font.caption
    }
}
