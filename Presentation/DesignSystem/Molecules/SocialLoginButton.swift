// SocialLoginButton.swift
// RubyTune — Design System / Molecules
//
// A molecule that composes PrimaryActionButton with a social provider
// identity (icon + label + style). Uses SocialProvider enum to avoid
// duplicating style logic across call sites.

import SwiftUI

// MARK: - SocialProvider

/// Supported social authentication providers for the login screen.
enum SocialProvider {

    /// Google OAuth sign-in.
    case google

    /// Email-based OTP authentication.
    case email

    // MARK: - Computed Properties

    /// Human-readable button label in Rioplatense Spanish.
    var buttonTitle: String {
        switch self {
        case .google: return "Continuar con Google"
        case .email:  return "Continuar con correo electrónico"
        }
    }

    /// SF Symbol name used as the leading icon (placeholder until real brand assets are available).
    var iconName: String {
        switch self {
        case .google: return "g.circle.fill"
        case .email:  return "envelope.fill"
        }
    }

    /// The visual style applied to the button.
    var buttonStyle: PrimaryActionButtonStyle {
        switch self {
        case .google:
            return .filled(
                background: AppColors.googleButtonBackground,
                foreground: AppColors.googleButtonText
            )
        case .email:
            return .outlined(
                borderColor: AppColors.outlineButtonBorder,
                foreground: AppColors.outlineButtonText
            )
        }
    }

    /// VoiceOver accessibility label in Spanish.
    var accessibilityLabel: String {
        switch self {
        case .google: return "Continuar con Google"
        case .email:  return "Continuar con correo electrónico"
        }
    }

    /// VoiceOver accessibility hint in Spanish.
    var accessibilityHint: String {
        switch self {
        case .google: return "Inicia sesión usando tu cuenta de Google"
        case .email:  return "Inicia sesión usando tu dirección de correo electrónico"
        }
    }
}

// MARK: - SocialLoginButton

/// A molecule that renders a social provider login button with the correct
/// icon, label, style, and accessibility metadata derived from `SocialProvider`.
///
/// Usage:
/// ```swift
/// SocialLoginButton(
///     provider: .google,
///     isLoading: viewModel.isLoading,
///     action: { viewModel.signInWithGoogle() }
/// )
/// ```
struct SocialLoginButton: View {

    // MARK: - Properties

    /// The social authentication provider this button represents.
    let provider: SocialProvider

    /// When `true`, the button shows a loading spinner.
    let isLoading: Bool

    /// When `true`, the button is dimmed and non-interactive.
    let isDisabled: Bool

    /// The action to execute when the button is tapped.
    let action: () -> Void

    // MARK: - Initializer

    init(
        provider: SocialProvider,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.provider = provider
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }

    // MARK: - Body

    var body: some View {
        PrimaryActionButton(
            title: provider.buttonTitle,
            iconName: provider.iconName,
            style: provider.buttonStyle,
            isLoading: isLoading,
            isDisabled: isDisabled,
            accessibilityLabel: provider.accessibilityLabel,
            accessibilityHint: provider.accessibilityHint,
            action: action
        )
    }
}

// MARK: - Preview

#Preview("SocialLoginButton — All Providers") {
    VStack(spacing: AppSpacing.md) {
        SocialLoginButton(provider: .google, action: {})
        SocialLoginButton(provider: .email, action: {})
        SocialLoginButton(provider: .google, isLoading: true, action: {})
        SocialLoginButton(provider: .email, isDisabled: true, action: {})
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
