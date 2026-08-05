//
//  CategoryFilterChips.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// A horizontally scrolling row of selectable category chips (plus an "All"
/// option). Binds to an optional selection where `nil` means "All categories".
struct CategoryFilterChips: View {
    @Binding var selection: PlaceCategory?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                chip(title: "All", systemImage: "square.grid.2x2", isSelected: selection == nil) {
                    selection = nil
                }
                ForEach(PlaceCategory.allCases) { category in
                    chip(title: category.title, systemImage: category.systemImage, isSelected: selection == category) {
                        selection = (selection == category) ? nil : category
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
        }
    }

    private func chip(title: String, systemImage: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Font.caption)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(
                    isSelected ? AnyShapeStyle(Theme.Color.accent) : AnyShapeStyle(Theme.Color.surface),
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? .white : Theme.Color.primaryText)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CategoryFilterChips(selection: .constant(.food))
        .padding(.vertical)
}
