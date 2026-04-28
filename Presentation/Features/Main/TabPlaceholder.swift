// TabPlaceholder.swift
// RubyTune — Presentation / Features / Main
//
// Tiny shared shell for the still-unbuilt tabs (Buscar, Biblioteca,
// Crear, Perfil). Renders a centered title + subtitle on the brand
// gradient so the tabs are clearly placeholders without breaking the
// visual continuity of the rest of the app.

import SwiftUI

/// Centered "Próximamente"-style placeholder used by the unbuilt tabs.
struct TabPlaceholder: View {

    let title: String
    let subtitle: String

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(spacing: AppSpacing.sm) {
                Text(title)
                    .font(AppTypography.titleMedium)
                    .foregroundStyle(AppColors.primaryText)
                Text(subtitle)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: AppColors.registerGradientTop,      location: 0.00),
                Gradient.Stop(color: AppColors.registerGradientUpperMid, location: 0.06),
                Gradient.Stop(color: AppColors.registerGradientLowerMid, location: 0.75),
                Gradient.Stop(color: AppColors.registerGradientBottom,   location: 1.00)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

#Preview {
    TabPlaceholder(title: "Buscar", subtitle: "Próximamente")
        .preferredColorScheme(.dark)
}
