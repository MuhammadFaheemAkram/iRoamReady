//
//  RoamTextField.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI

/// Styled text field used for free-text input (e.g. naming an itinerary in
/// Phase 5). Centralising the styling keeps inputs consistent with the rest of
/// the design system.
struct RoamTextField: View {
    let title: String
    @Binding var text: String
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(Theme.Color.secondaryText)
            }
            TextField(title, text: $text)
                .textInputAutocapitalization(.sentences)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
    }
}

#Preview {
    RoamTextField(title: "Itinerary name", text: .constant(""), systemImage: "pencil")
        .padding()
}
