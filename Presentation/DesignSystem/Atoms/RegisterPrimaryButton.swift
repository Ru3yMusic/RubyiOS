// RegisterPrimaryButton.swift
// RubyTune — Design System / Atoms
//
// The red pill "Continuar" / "Crear cuenta" button used by every step of
// the multi-step register wizard. Centralised so the 5 wizard screens
// stay consistent and don't duplicate the same button styling.

import SwiftUI

/// A red, capsule-shaped action button. Fixed width and height match the
/// Figma spec across the wizard. White bold label.
///
/// Usage:
/// ```swift
/// RegisterPrimaryButton(title: "Continuar", action: handleContinue)
/// ```
struct RegisterPrimaryButton: View {

    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.plain)
            .font(AppTypography.buttonLabel)
            .foregroundStyle(AppColors.primaryText)
            .frame(width: 200, height: 52)
            .background(AppColors.brandRed)
            .clipShape(Capsule())
    }
}

#Preview("RegisterPrimaryButton") {
    RegisterPrimaryButton(title: "Continuar", action: {})
        .padding(AppSpacing.lg)
        .background(AppColors.primaryBackground)
        .preferredColorScheme(.dark)
}
