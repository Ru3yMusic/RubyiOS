// AuthFooterLinks.swift
// RubyTune — Design System / Molecules
//
// Footer molecule that renders two tappable text links separated by " | ".
// Used at the bottom of auth screens for navigation between
// "Iniciar sesión" and "Crear cuenta".

import SwiftUI

/// A molecule composing two `SecondaryActionButton`s separated by a divider.
///
/// Designed for use at the bottom of authentication screens.
/// Both actions are independently tappable and fully accessible via VoiceOver.
///
/// Usage:
/// ```swift
/// AuthFooterLinks(
///     onSignInTap: { /* push sign-in route */ },
///     onSignUpTap: { /* push register flow */ }
/// )
/// ```
struct AuthFooterLinks: View {

    // MARK: - Properties

    /// Action triggered when the user taps "Iniciar sesión".
    let onSignInTap: () -> Void

    /// Action triggered when the user taps "Crear cuenta".
    let onSignUpTap: () -> Void

    // MARK: - Body

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            SecondaryActionButton(
                title: "Iniciar sesión",
                font: AppTypography.footerLink,
                foregroundColor: AppColors.primaryText,
                accessibilityLabel: "Iniciar sesión",
                accessibilityHint: "Ir a la pantalla de inicio de sesión con contraseña",
                action: onSignInTap
            )

            Text("|")
                .font(AppTypography.footerLink)
                .foregroundStyle(AppColors.secondaryText)
                .accessibilityHidden(true) // Purely decorative separator

            SecondaryActionButton(
                title: "Crear cuenta",
                font: AppTypography.footerLink,
                foregroundColor: AppColors.primaryText,
                accessibilityLabel: "Crear cuenta",
                accessibilityHint: "Ir a la pantalla de registro para crear una cuenta nueva",
                action: onSignUpTap
            )
        }
    }
}

// MARK: - Preview

#Preview("AuthFooterLinks") {
    VStack {
        Spacer()
        AuthFooterLinks(
            onSignInTap: {},
            onSignUpTap: {}
        )
        .padding(.bottom, AppSpacing.xl)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
