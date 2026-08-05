//
//  RoamButton.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Primary action button used across the app.
///
/// Centralising button styling here keeps calls-to-action visually consistent
/// and makes it trivial to adjust the app's tap targets, radius, or disabled
/// appearance in one place.
struct RoamButton: View {
    enum Style {
        case primary
        case secondary
    }

    let title: String
    var systemImage: String? = nil
    var style: Style = .primary
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .font(Theme.Font.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
        }
        .foregroundStyle(foreground)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
        .opacity(isEnabled ? 1 : 0.5)
        .disabled(!isEnabled)
    }

    private var foreground: Color {
        style == .primary ? .white : Theme.Color.accent
    }

    private var background: some ShapeStyle {
        style == .primary ? AnyShapeStyle(Theme.Color.accent) : AnyShapeStyle(Theme.Color.accent.opacity(0.12))
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.lg) {
        RoamButton(title: "Sync Now", systemImage: "arrow.clockwise") {}
        RoamButton(title: "Clear Cache", style: .secondary) {}
        RoamButton(title: "Disabled", isEnabled: false) {}
    }
    .padding()
}
