// LoginActionsBlock.swift
// RubyTune — Design System / Organisms
//
// An organism that composes the two social login buttons (Google + Email)
// into a vertical stack with proper spacing.
// This is the primary call-to-action block on the login screen.

import SwiftUI

/// An organism that groups all login action buttons into a coherent block.
///
/// Combines `SocialLoginButton` for Google and email providers with
/// consistent spacing. Both loading and disabled states propagate
/// independently to each button.
///
/// Usage:
/// ```swift
/// LoginActionsBlock(
///     isLoading: viewModel.isLoading,
///     onGoogleTap: { viewModel.signInWithGoogle() },
///     onEmailTap: { viewModel.continueWithEmail() }
/// )
/// ```
struct LoginActionsBlock: View {

    // MARK: - Properties

    /// When `true`, the Google button shows a loading spinner.
    /// The email button remains interactive during Google loading.
    let isGoogleLoading: Bool

    /// When `true`, both buttons are disabled (e.g. during global loading).
    let isDisabled: Bool

    /// Action triggered when the user taps "Continuar con Google".
    let onGoogleTap: () -> Void

    /// Action triggered when the user taps "Continuar con correo electrónico".
    let onEmailTap: () -> Void

    // MARK: - Initializer

    init(
        isGoogleLoading: Bool = false,
        isDisabled: Bool = false,
        onGoogleTap: @escaping () -> Void,
        onEmailTap: @escaping () -> Void
    ) {
        self.isGoogleLoading = isGoogleLoading
        self.isDisabled = isDisabled
        self.onGoogleTap = onGoogleTap
        self.onEmailTap = onEmailTap
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            SocialLoginButton(
                provider: .google,
                isLoading: isGoogleLoading,
                isDisabled: isDisabled,
                action: onGoogleTap
            )

            SocialLoginButton(
                provider: .email,
                isLoading: false,
                isDisabled: isDisabled || isGoogleLoading,
                action: onEmailTap
            )
        }
        .padding(.horizontal, AppSpacing.buttonHorizontal)
    }
}

// MARK: - Preview

#Preview("LoginActionsBlock — Idle") {
    VStack {
        Spacer()
        LoginActionsBlock(
            onGoogleTap: {},
            onEmailTap: {}
        )
        Spacer()
    }
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}

#Preview("LoginActionsBlock — Google Loading") {
    VStack {
        Spacer()
        LoginActionsBlock(
            isGoogleLoading: true,
            onGoogleTap: {},
            onEmailTap: {}
        )
        Spacer()
    }
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
