// HomeSectionHeader.swift
// RubyTune — Presentation / Features / Home / Components
//
// Title + optional subtitle pair shown above each Home section. Mirrors
// the web's `home-section-title` / `home-section-subtitle` pairing.

import SwiftUI

/// Section header used by Home: a bold title with an optional muted subtitle.
struct HomeSectionHeader: View {

    let title: String
    let subtitle: String?

    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(title)
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)

            if let subtitle {
                Text(subtitle)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HomeSectionHeader(
        title: "Escuchar ahora",
        subtitle: "Explora canciones basadas en tu vibra del momento."
    )
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
