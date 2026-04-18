// LoginView.swift
// RubyTune — Presentation / Features / Authentication / Login
//
// PRESENTATIONAL component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Renders the login screen UI using Design System components
//   - Receives ALL data via parameters — no ViewModel reference
//   - No @State except for pure UI-local state (animations, focus)
//   - No business logic — just props-in, callbacks-out
//
// This view can be rendered in isolation for design previews and tests.

import SwiftUI

/// Presentational view for the RubyTune login screen.
///
/// Purely declarative — all data flows IN as parameters and all
/// user interactions flow OUT via callbacks. This view has no knowledge
/// of `LoginViewModel`, `DependencyContainer`, or any use cases.
///
/// Layout (top to bottom):
/// 1. Full-bleed background image with gradient overlay
/// 2. Logo + app title + description (centered, upper-middle area)
/// 3. Login action buttons block (Google + Email)
/// 4. Footer links (Iniciar sesión | Crear cuenta)
struct LoginView: View {

    // MARK: - Props (all injected — no direct state)

    /// `true` when a login request is in flight.
    let isLoading: Bool

    /// Non-nil when an error has occurred. The Container handles alert display.
    let errorMessage: String?

    /// Called when the user taps "Continuar con Google".
    let onGoogleTap: () -> Void

    /// Called when the user taps "Continuar con correo electrónico".
    let onEmailTap: () -> Void

    /// Called when the user taps "Iniciar sesión" in the footer.
    let onSignInTap: () -> Void

    /// Called when the user taps "Crear cuenta" in the footer.
    let onSignUpTap: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            // MARK: Layer 1 — Background
            backgroundLayer

            // MARK: Layer 2 — Gradient Overlay
            gradientOverlayLayer

            // MARK: Layer 3 — Content
            VStack(spacing: 0) {
                Spacer()

                // Logo + Title + Description block (~60% from top)
                heroContentBlock
                    .padding(.bottom, AppSpacing.xxl)

                // Action buttons
                LoginActionsBlock(
                    isGoogleLoading: isLoading,
                    onGoogleTap: onGoogleTap,
                    onEmailTap: onEmailTap
                )

                Spacer()
                    .frame(height: AppSpacing.xl)

                // Footer links
                AuthFooterLinks(
                    onSignInTap: onSignInTap,
                    onSignUpTap: onSignUpTap
                )
                .padding(.bottom, AppSpacing.footerBottom)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Private Subviews

    /// Full-bleed background: real image when available, dark gradient fallback otherwise.
    @ViewBuilder
    private var backgroundLayer: some View {
        if UIImage(named: "loginBackground") != nil {
            Image("loginBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        } else {
            // Fallback gradient while asset is not yet added.
            LinearGradient(
                colors: [
                    Color.black.opacity(0.9),
                    Color(red: 0.2, green: 0.05, blue: 0.1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    /// Dark gradient from transparent (top) to near-black (bottom).
    /// Ensures text and buttons are legible over any background image.
    private var gradientOverlayLayer: some View {
        LinearGradient(
            colors: [
                AppColors.overlayGradientStart,
                AppColors.overlayGradientEnd
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    /// Logo, app name, and tagline description grouped together.
    private var heroContentBlock: some View {
        VStack(spacing: AppSpacing.md) {
            // Logo
            AppLogo(size: 80)

            // App name
            Text("RubyTune")
                .font(AppTypography.titleLarge)
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            // Tagline / description
            Text("Descubrí, escuchá y sentí la música que te mueve. Millones de canciones a tu alcance.")
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText.opacity(0.80))
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.screenHorizontal)
                // Note: TruncatedTextModifier is NOT applied here per design spec.
                // This text is meant to be fully visible on all screen sizes.
        }
    }
}

// MARK: - Previews

#Preview("LoginView — Idle") {
    LoginView(
        isLoading: false,
        errorMessage: nil,
        onGoogleTap: {},
        onEmailTap: {},
        onSignInTap: {},
        onSignUpTap: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("LoginView — Loading") {
    LoginView(
        isLoading: true,
        errorMessage: nil,
        onGoogleTap: {},
        onEmailTap: {},
        onSignInTap: {},
        onSignUpTap: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("LoginView — Error State") {
    LoginView(
        isLoading: false,
        errorMessage: "Hubo un problema de conexión. Revisá tu internet y volvé a intentarlo.",
        onGoogleTap: {},
        onEmailTap: {},
        onSignInTap: {},
        onSignUpTap: {}
    )
    .preferredColorScheme(.dark)
}
