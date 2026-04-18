// SecondaryActionButton.swift
// RubyTune — Design System / Atoms
//
// A lightweight text-only button atom for links, inline actions,
// and footer navigation items (e.g. "Iniciar sesión", "Crear cuenta").

import SwiftUI

/// A minimal text button for secondary actions and navigation links.
///
/// Unlike `PrimaryActionButton`, this atom has no background or border.
/// It is designed for inline text links and footer navigation items.
///
/// Usage:
/// ```swift
/// SecondaryActionButton(
///     title: "Iniciar sesión",
///     accessibilityHint: "Ir a la pantalla de inicio de sesión",
///     action: { onSignInTap() }
/// )
/// ```
struct SecondaryActionButton: View {

    // MARK: - Properties

    /// The text label displayed on the button.
    let title: String

    /// Font applied to the title. Defaults to `AppTypography.footerLink`.
    let font: Font

    /// Foreground color of the text. Defaults to `AppColors.primaryText`.
    let foregroundColor: Color

    /// Accessibility label for VoiceOver. Defaults to `title` if nil.
    let accessibilityLabel: String?

    /// Accessibility hint describing what happens on tap.
    let accessibilityHint: String?

    /// The action executed when the button is tapped.
    let action: () -> Void

    // MARK: - Initializer

    init(
        title: String,
        font: Font = AppTypography.footerLink,
        foregroundColor: Color = AppColors.primaryText,
        accessibilityLabel: String? = nil,
        accessibilityHint: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.font = font
        self.foregroundColor = foregroundColor
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityHint = accessibilityHint
        self.action = action
    }

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(font)
                .foregroundStyle(foregroundColor)
        }
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityHint(accessibilityHint ?? "")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

#Preview("SecondaryActionButton — Variants") {
    HStack(spacing: AppSpacing.md) {
        SecondaryActionButton(
            title: "Iniciar sesión",
            accessibilityHint: "Ir a la pantalla de inicio de sesión",
            action: {}
        )

        Text("|")
            .font(AppTypography.footerLink)
            .foregroundStyle(AppColors.secondaryText)

        SecondaryActionButton(
            title: "Crear cuenta",
            accessibilityHint: "Ir a la pantalla de creación de cuenta",
            action: {}
        )
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
