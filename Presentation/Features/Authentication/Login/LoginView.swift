// LoginView.swift
// RubyTune — Presentation / Features / Authentication / Login
//
// PRESENTATIONAL component in the Container/Presentational pattern.
//
// In this iteration the Login screen acts as the visual entry point of the
// app — what the web project calls the WelcomePage. It shows brand, hero
// copy, a 3-CTA stack (Google / Iniciar sesión / Crear Cuenta) and a
// background image slider with pagination dots.
//
// Responsibilities:
//   - Renders the welcome screen UI using Design System components
//   - Receives ALL data via parameters — no ViewModel reference
//   - No business logic — props-in, callbacks-out
//
// The slider index and timer live in the Container; this view simply
// renders whatever index it is told to render.

import SwiftUI

/// Presentational view for the RubyTune welcome / login screen.
///
/// Purely declarative — all data flows IN as parameters and all user
/// interactions flow OUT via callbacks. Has no knowledge of `LoginViewModel`,
/// `DependencyContainer`, the navigation path, or any timer.
///
/// Layer order (bottom to top):
/// 1. Vertical gradient (rose → maroon → black) per Figma spec
/// 2. Low-opacity background image (driven by `currentSlideIndex`)
/// 3. Content column: brand header / hero text / 3 CTAs / pagination dots
struct LoginView: View {

    // MARK: - Props (all injected — no direct state)

    /// `true` when a sign-in request is in flight (currently only Google).
    let isLoading: Bool

    /// Non-nil when an error has occurred. The Container handles alert display.
    let errorMessage: String?

    /// Asset catalog names used by the background slider.
    /// Missing entries fall back to a transparent layer (gradient stays visible).
    let backgroundAssetNames: [String]

    /// Index of the slide currently being shown by the background slider.
    /// Drives both the image and the active pagination dot.
    let currentSlideIndex: Int

    /// Called when the user taps "Continuar con Google".
    let onGoogleTap: () -> Void

    /// Called when the user taps "Iniciar sesión".
    let onSignInTap: () -> Void

    /// Called when the user taps "Crear Cuenta".
    let onCreateAccountTap: () -> Void

    /// Called when the user taps a pagination dot. Receives the dot index.
    let onDotTap: (Int) -> Void

    /// Called whenever the user taps anywhere on the screen (in addition to
    /// any underlying control). The Container uses this to reset the slider
    /// auto-advance timer so taps don't fight against the carousel.
    let onScreenTap: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            // Layer 1 — Base gradient
            backgroundGradient

            // Layer 2 — Background image slider (low opacity)
            BackgroundSlider(
                assetNames: backgroundAssetNames,
                currentIndex: currentSlideIndex
            )

            // Layer 3 — Content column
            VStack(spacing: 0) {
                brandHeader
                    .padding(.top, AppSpacing.xxl)
                    .accessibilitySortPriority(5)

                Spacer()

                heroContent
                    .padding(.horizontal, AppSpacing.screenHorizontal)

                Spacer()

                WelcomeActionsBlock(
                    isGoogleLoading: isLoading,
                    onGoogleTap: onGoogleTap,
                    onSignInTap: onSignInTap,
                    onCreateAccountTap: onCreateAccountTap
                )
                .accessibilitySortPriority(2)

                PaginationDots(
                    count: max(backgroundAssetNames.count, 1),
                    currentIndex: currentSlideIndex,
                    onDotTap: onDotTap
                )
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.footerBottom)
                .accessibilitySortPriority(1)
            }
        }
        .ignoresSafeArea()
        // Reset the slider timer on any tap, without swallowing taps that
        // belong to underlying buttons (simultaneousGesture lets both fire).
        .simultaneousGesture(
            TapGesture().onEnded { onScreenTap() }
        )
    }

    // MARK: - Private Subviews

    /// Vertical gradient that matches the Figma spec stops:
    ///   0%  → #DA4B65
    ///   36% → #370000
    ///   93% → #000000
    private var backgroundGradient: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: AppColors.welcomeGradientTop,    location: 0.00),
                Gradient.Stop(color: AppColors.welcomeGradientMid,    location: 0.36),
                Gradient.Stop(color: AppColors.welcomeGradientBottom, location: 0.93),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    /// Top-of-screen brand mark: logo above the "RubyTune" wordmark.
    private var brandHeader: some View {
        VStack(spacing: AppSpacing.sm) {
            AppLogo(size: 56)

            Text("RubyTune")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("RubyTune")
        .accessibilityAddTraits(.isHeader)
    }

    /// Hero title + subtitle block, vertically centered between header and CTAs.
    private var heroContent: some View {
        VStack(spacing: AppSpacing.md) {
            Text("Descubre las joyas\nde la música.")
                .font(AppTypography.welcomeHeroTitle)
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilitySortPriority(4)

            Text("Explora millones de canciones y encuentra tu ritmo.")
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText.opacity(0.85))
                .multilineTextAlignment(.center)
                .accessibilitySortPriority(3)
        }
    }
}

// MARK: - Previews

#Preview("LoginView — Idle (no assets)") {
    LoginView(
        isLoading: false,
        errorMessage: nil,
        backgroundAssetNames: ["authBackground1", "authBackground2", "authBackground3"],
        currentSlideIndex: 0,
        onGoogleTap: {},
        onSignInTap: {},
        onCreateAccountTap: {},
        onDotTap: { _ in },
        onScreenTap: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("LoginView — Google loading") {
    LoginView(
        isLoading: true,
        errorMessage: nil,
        backgroundAssetNames: ["authBackground1", "authBackground2", "authBackground3"],
        currentSlideIndex: 1,
        onGoogleTap: {},
        onSignInTap: {},
        onCreateAccountTap: {},
        onDotTap: { _ in },
        onScreenTap: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("LoginView — Last slide active") {
    LoginView(
        isLoading: false,
        errorMessage: nil,
        backgroundAssetNames: ["authBackground1", "authBackground2", "authBackground3"],
        currentSlideIndex: 2,
        onGoogleTap: {},
        onSignInTap: {},
        onCreateAccountTap: {},
        onDotTap: { _ in },
        onScreenTap: {}
    )
    .preferredColorScheme(.dark)
}
