// WelcomeActionsBlock.swift
// RubyTune — Design System / Organisms
//
// An organism that composes the three primary call-to-action buttons of the
// welcome (a.k.a. login) screen into a vertical stack:
//   1. "Continuar con Google"   — dark gray filled
//   2. "Iniciar sesión"          — white filled
//   3. "Crear Cuenta"            — brand red filled (#FF1414)
//
// Each button is built from the existing PrimaryActionButton atom, so the
// organism stays thin and theme-able through tokens.

import SwiftUI

/// Organism that groups the three welcome-screen CTAs into a coherent block.
///
/// The Google button optionally shows a loading spinner; while it is loading
/// the other two buttons are disabled to prevent double-submission. All
/// callbacks are passed through unchanged — this organism doesn't own state.
///
/// Usage:
/// ```swift
/// WelcomeActionsBlock(
///     isGoogleLoading: viewModel.isLoading,
///     onGoogleTap:        { Task { await viewModel.signInWithGoogle() } },
///     onSignInTap:        { navigationPath.append(.emailInput) },
///     onCreateAccountTap: { /* TODO: push register flow */ }
/// )
/// ```
struct WelcomeActionsBlock: View {

    // MARK: - Properties

    /// When `true`, the Google button shows a loading spinner and the other
    /// two buttons are disabled.
    let isGoogleLoading: Bool

    /// Action triggered when the user taps "Continuar con Google".
    let onGoogleTap: () -> Void

    /// Action triggered when the user taps "Iniciar sesión".
    let onSignInTap: () -> Void

    /// Action triggered when the user taps "Crear Cuenta".
    let onCreateAccountTap: () -> Void

    // MARK: - Initializer

    init(
        isGoogleLoading: Bool = false,
        onGoogleTap: @escaping () -> Void,
        onSignInTap: @escaping () -> Void,
        onCreateAccountTap: @escaping () -> Void
    ) {
        self.isGoogleLoading = isGoogleLoading
        self.onGoogleTap = onGoogleTap
        self.onSignInTap = onSignInTap
        self.onCreateAccountTap = onCreateAccountTap
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            PrimaryActionButton(
                title: "Continuar con Google",
                iconName: "g.circle.fill",
                style: .filled(
                    background: AppColors.googleButtonDarkBackground,
                    foreground: AppColors.googleButtonDarkText
                ),
                isLoading: isGoogleLoading,
                accessibilityLabel: "Continuar con Google",
                accessibilityHint: "Inicia sesión con tu cuenta de Google",
                action: onGoogleTap
            )

            PrimaryActionButton(
                title: "Iniciar sesión",
                iconName: nil,
                style: .filled(
                    background: AppColors.signInButtonBackground,
                    foreground: AppColors.signInButtonText
                ),
                isDisabled: isGoogleLoading,
                accessibilityLabel: "Iniciar sesión",
                accessibilityHint: "Continuar con correo electrónico",
                action: onSignInTap
            )

            PrimaryActionButton(
                title: "Crear Cuenta",
                iconName: nil,
                style: .filled(
                    background: AppColors.createAccountBackground,
                    foreground: AppColors.createAccountText
                ),
                isDisabled: isGoogleLoading,
                accessibilityLabel: "Crear cuenta",
                accessibilityHint: "Ir al flujo de creación de cuenta",
                action: onCreateAccountTap
            )
        }
        .padding(.horizontal, AppSpacing.buttonHorizontal)
    }
}

// MARK: - Previews

#Preview("WelcomeActionsBlock — Idle") {
    VStack {
        Spacer()
        WelcomeActionsBlock(
            onGoogleTap: {},
            onSignInTap: {},
            onCreateAccountTap: {}
        )
        Spacer()
    }
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}

#Preview("WelcomeActionsBlock — Google loading") {
    VStack {
        Spacer()
        WelcomeActionsBlock(
            isGoogleLoading: true,
            onGoogleTap: {},
            onSignInTap: {},
            onCreateAccountTap: {}
        )
        Spacer()
    }
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
