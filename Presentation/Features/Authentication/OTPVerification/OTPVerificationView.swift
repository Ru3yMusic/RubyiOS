// OTPVerificationView.swift
// RubyTune — Presentation / Features / Authentication / OTPVerification
//
// PRESENTATIONAL component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Renders the OTP verification screen UI using Design System components
//   - Receives ALL data via parameters — no ViewModel reference
//   - No business logic — props-in, callbacks-out
//
// Can be previewed in complete isolation with any combination of states.

import SwiftUI

/// Presentational view for the OTP verification screen (step 2 of email OTP flow).
///
/// Layout (top to bottom):
/// 1. Full-bleed background image + dark gradient overlay
/// 2. Brand header: small logo + "RubyTune"
/// 3. Hero content: title, subtitle with email, 6-digit input, verify button
/// 4. Resend link with cooldown timer
struct OTPVerificationView: View {

    // MARK: - Props (no direct state)

    /// Email address the code was sent to (shown in subtitle).
    let email: String

    /// Two-way binding to the current code. Parent owns the ViewModel.
    @Binding var code: String

    /// `true` while a verify call is in flight.
    let isLoading: Bool

    /// `true` while a resend call is in flight.
    let isResending: Bool

    /// Inline error shown under the input. Nil when no error.
    let errorMessage: String?

    /// `true` when the "Verificar" button should be enabled.
    let canSubmit: Bool

    /// `true` when the user can tap "Reenviar".
    let canResend: Bool

    /// Seconds remaining before resend becomes available. When `0`, the
    /// cooldown display is hidden and the "Reenviar" link is shown.
    let resendSecondsRemaining: Int

    /// Fired when the user taps "Verificar".
    let onVerifyTap: () -> Void

    /// Fired when the user taps "Reenviar".
    let onResendTap: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundLayer
            gradientOverlayLayer

            VStack(spacing: 0) {
                brandHeader
                    .padding(.top, AppSpacing.xxl)

                Spacer()

                heroContentBlock
                    .padding(.horizontal, AppSpacing.screenHorizontal)

                Spacer()

                resendBlock
                    .padding(.bottom, AppSpacing.xxl)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Subviews

    /// Top-of-screen brand mark (consistent with Login and EmailInput).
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

    /// Centered block with title, subtitle, OTP input, and CTA.
    private var heroContentBlock: some View {
        VStack(spacing: AppSpacing.lg) {
            Text("Verifica tu código")
                .font(AppTypography.titleLarge)
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text("Te enviamos un código de 6 dígitos a\n\(email)")
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText.opacity(0.80))
                .multilineTextAlignment(.center)

            OTPCodeInput(
                code: $code,
                errorMessage: errorMessage,
                isDisabled: isLoading
            )
            .padding(.top, AppSpacing.sm)
            .accessibilityLabel("Código de verificación de 6 dígitos")

            PrimaryActionButton(
                title: "Verificar",
                iconName: nil,
                style: .filled(
                    background: AppColors.brandRed,
                    foreground: AppColors.primaryText
                ),
                isLoading: isLoading,
                isDisabled: !canSubmit,
                accessibilityLabel: "Verificar",
                accessibilityHint: "Verifica el código ingresado",
                action: onVerifyTap
            )
            .padding(.top, AppSpacing.sm)
        }
    }

    /// Resend link with cooldown timer.
    /// - While `resendSecondsRemaining > 0`: shows "Podés reenviar en Xs" (disabled).
    /// - When the cooldown has elapsed: shows a tappable "Reenviar código" link.
    @ViewBuilder
    private var resendBlock: some View {
        if canResend {
            Button(action: onResendTap) {
                HStack(spacing: AppSpacing.xs) {
                    if isResending {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primaryText))
                            .scaleEffect(0.8)
                    } else {
                        Text("¿No recibiste el código?")
                            .foregroundStyle(AppColors.primaryText.opacity(0.80))
                        Text("Reenviar")
                            .foregroundStyle(AppColors.brandRedLight)
                            .fontWeight(.semibold)
                    }
                }
                .font(AppTypography.footerLink)
            }
            .accessibilityLabel("Reenviar código")
            .accessibilityHint("Envía un nuevo código al correo ingresado")
            .disabled(isResending)
        } else {
            Text("Podés reenviar el código en \(resendSecondsRemaining)s")
                .font(AppTypography.footerLink)
                .foregroundStyle(AppColors.primaryText.opacity(0.60))
                .accessibilityLabel("Podés reenviar el código en \(resendSecondsRemaining) segundos")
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

#Preview("OTPVerificationView — Empty (cooldown active)") {
    struct Wrapper: View {
        @State private var code = ""
        var body: some View {
            OTPVerificationView(
                email: "usuario@rubytune.com",
                code: $code,
                isLoading: false,
                isResending: false,
                errorMessage: nil,
                canSubmit: false,
                canResend: false,
                resendSecondsRemaining: 23,
                onVerifyTap: {},
                onResendTap: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("OTPVerificationView — Complete code") {
    struct Wrapper: View {
        @State private var code = "123456"
        var body: some View {
            OTPVerificationView(
                email: "usuario@rubytune.com",
                code: $code,
                isLoading: false,
                isResending: false,
                errorMessage: nil,
                canSubmit: true,
                canResend: true,
                resendSecondsRemaining: 0,
                onVerifyTap: {},
                onResendTap: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("OTPVerificationView — Loading") {
    struct Wrapper: View {
        @State private var code = "123456"
        var body: some View {
            OTPVerificationView(
                email: "usuario@rubytune.com",
                code: $code,
                isLoading: true,
                isResending: false,
                errorMessage: nil,
                canSubmit: false,
                canResend: false,
                resendSecondsRemaining: 5,
                onVerifyTap: {},
                onResendTap: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}

#Preview("OTPVerificationView — Invalid code error") {
    struct Wrapper: View {
        @State private var code = ""
        var body: some View {
            OTPVerificationView(
                email: "usuario@rubytune.com",
                code: $code,
                isLoading: false,
                isResending: false,
                errorMessage: "El código ingresado es incorrecto. Revisá el correo y volvé a intentarlo.",
                canSubmit: false,
                canResend: true,
                resendSecondsRemaining: 0,
                onVerifyTap: {},
                onResendTap: {}
            )
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
