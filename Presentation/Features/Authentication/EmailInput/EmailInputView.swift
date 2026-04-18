// EmailInputView.swift
// RubyTune — Presentation / Features / Authentication / EmailInput
//
// PRESENTATIONAL component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Renders the email input screen UI using Design System components
//   - Receives ALL data via parameters — no ViewModel reference
//   - No business logic — props-in, callbacks-out
//
// This view can be previewed in complete isolation with any combination
// of states (empty / valid / invalid / loading / error).

import SwiftUI

/// Presentational view for the email input screen (step 1 of the OTP flow).
///
/// Layout (top to bottom):
/// 1. Full-bleed background image + dark gradient overlay (matches LoginView)
/// 2. Brand header: small logo + "RubyTune" wordmark at the top
/// 3. Hero content: "Ingresa tu correo" title + email input + "Enviar código" CTA
struct EmailInputView: View {

    // MARK: - Props (no direct state)

    /// Two-way binding to the email text. The Container owns the ViewModel.
    @Binding var email: String

    /// `true` while the OTP request is in flight.
    let isLoading: Bool

    /// Inline validation error shown under the input. Nil when valid/empty.
    let validationError: String?

    /// `true` when the CTA should be enabled.
    let canSubmit: Bool

    /// Fired when the user taps "Enviar código".
    let onSendCode: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            // Layer 1 — Background (image if available, gradient fallback)
            backgroundLayer

            // Layer 2 — Dark gradient overlay for legibility
            gradientOverlayLayer

            // Layer 3 — Content
            VStack(spacing: 0) {
                brandHeader
                    .padding(.top, AppSpacing.xxl)

                Spacer()

                heroContentBlock
                    .padding(.horizontal, AppSpacing.screenHorizontal)

                Spacer()
                Spacer()
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Private Subviews

    /// Top-of-screen brand mark: small logo + "RubyTune" wordmark.
    /// Intentionally small so it doesn't compete with the screen's title.
    private var brandHeader: some View {
        HStack(spacing: AppSpacing.sm) {
            AppLogo(size: 32)
            Text("RubyTune")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("RubyTune")
        .accessibilityAddTraits(.isHeader)
    }

    /// Centered block with the screen title, email input, and CTA.
    private var heroContentBlock: some View {
        VStack(spacing: AppSpacing.lg) {
            Text("Ingresa tu correo")
                .font(AppTypography.titleLarge)
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            AppTextField(
                text: $email,
                placeholder: "Ingresa tu correo electronico",
                contentType: .email,
                errorMessage: validationError
            )
            .accessibilityLabel("Correo electrónico")
            .accessibilityHint("Escribí tu correo para recibir un código de verificación")

            PrimaryActionButton(
                title: "Enviar código",
                iconName: nil,
                style: .filled(
                    background: AppColors.brandRed,
                    foreground: AppColors.primaryText
                ),
                isLoading: isLoading,
                isDisabled: !canSubmit,
                accessibilityLabel: "Enviar código",
                accessibilityHint: "Envía un código de verificación al correo ingresado",
                action: onSendCode
            )
            .padding(.top, AppSpacing.sm)
        }
    }

    /// Full-bleed background: real image when available, dark gradient fallback.
    @ViewBuilder
    private var backgroundLayer: some View {
        if UIImage(named: "loginBackground") != nil {
            Image("loginBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        } else {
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

    /// Dark gradient that ensures text remains legible over any background.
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
}

// MARK: - Previews

#Preview("EmailInputView — Empty (idle)") {
    struct Wrapper: View {
        @State private var email = ""
        var body: some View {
            EmailInputView(
                email: $email,
                isLoading: false,
                validationError: nil,
                canSubmit: false,
                onSendCode: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("EmailInputView — Valid email") {
    struct Wrapper: View {
        @State private var email = "usuario@rubytune.com"
        var body: some View {
            EmailInputView(
                email: $email,
                isLoading: false,
                validationError: nil,
                canSubmit: true,
                onSendCode: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("EmailInputView — Invalid email") {
    struct Wrapper: View {
        @State private var email = "no-es-email"
        var body: some View {
            EmailInputView(
                email: $email,
                isLoading: false,
                validationError: "Ingresá un correo electrónico válido.",
                canSubmit: false,
                onSendCode: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("EmailInputView — Loading") {
    struct Wrapper: View {
        @State private var email = "usuario@rubytune.com"
        var body: some View {
            EmailInputView(
                email: $email,
                isLoading: true,
                validationError: nil,
                canSubmit: false,
                onSendCode: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
