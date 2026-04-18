// PrimaryActionButton.swift
// RubyTune — Design System / Atoms
//
// The primary reusable action button atom.
// Supports filled and outlined styles, optional leading icon,
// disabled state, and a loading state with ProgressView.

import SwiftUI

// MARK: - Style Enum

/// Visual style variants for `PrimaryActionButton`.
enum PrimaryActionButtonStyle {
    /// Solid filled background — for primary CTAs (e.g. "Continuar con Google").
    case filled(background: Color, foreground: Color)
    /// Transparent background with a visible border — for secondary CTAs.
    case outlined(borderColor: Color, foreground: Color)
}

// MARK: - PrimaryActionButton

/// A full-width action button atom with icon, loading, and disabled state support.
///
/// This is the primary interactive element in RubyTune. It adapts its
/// appearance based on the injected style and handles loading/disabled states
/// in a consistent, accessible way.
///
/// Usage:
/// ```swift
/// PrimaryActionButton(
///     title: "Continuar con Google",
///     iconName: "g.circle.fill",
///     style: .filled(background: AppColors.googleButtonBackground,
///                    foreground: AppColors.googleButtonText),
///     isLoading: viewModel.isLoading,
///     action: { await viewModel.signInWithGoogle() }
/// )
/// ```
struct PrimaryActionButton: View {

    // MARK: - Properties

    /// The text label displayed on the button.
    let title: String

    /// Optional SF Symbol name shown to the left of the title.
    let iconName: String?

    /// Visual style of the button (filled or outlined).
    let style: PrimaryActionButtonStyle

    /// When `true`, the button shows a `ProgressView` spinner and ignores taps.
    let isLoading: Bool

    /// When `true`, the button is visually dimmed and ignores taps.
    let isDisabled: Bool

    /// Accessibility label for VoiceOver. Defaults to `title` if nil.
    let accessibilityLabel: String?

    /// Accessibility hint for VoiceOver describing what happens on tap.
    let accessibilityHint: String?

    /// The action executed when the button is tapped.
    let action: () -> Void

    // MARK: - Initializer

    init(
        title: String,
        iconName: String? = nil,
        style: PrimaryActionButtonStyle,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        accessibilityLabel: String? = nil,
        accessibilityHint: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconName = iconName
        self.style = style
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityHint = accessibilityHint
        self.action = action
    }

    // MARK: - Body

    var body: some View {
        Button(action: {
            guard !isLoading && !isDisabled else { return }
            action()
        }) {
            buttonContent
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(backgroundView)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.button))
                .overlay(borderOverlay)
        }
        .disabled(isLoading || isDisabled)
        .opacity(isDisabled ? AppColors.disabledOpacity : 1.0)
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityHint(accessibilityHint ?? "")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Private Subviews

    @ViewBuilder
    private var buttonContent: some View {
        if isLoading {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: foregroundColor))
                .scaleEffect(0.9)
        } else {
            HStack(spacing: AppSpacing.sm) {
                if let iconName {
                    Image(systemName: iconName)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(foregroundColor)
                }
                Text(title)
                    .font(AppTypography.buttonLabel)
                    .foregroundStyle(foregroundColor)
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .filled(let background, _):
            background
        case .outlined:
            Color.clear
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        switch style {
        case .filled:
            EmptyView()
        case .outlined(let borderColor, _):
            RoundedRectangle(cornerRadius: AppRadius.button)
                .strokeBorder(borderColor, lineWidth: 1.5)
        }
    }

    // MARK: - Helpers

    private var foregroundColor: Color {
        switch style {
        case .filled(_, let foreground): return foreground
        case .outlined(_, let foreground): return foreground
        }
    }
}

// MARK: - Preview

#Preview("PrimaryActionButton — Variants") {
    VStack(spacing: AppSpacing.md) {
        PrimaryActionButton(
            title: "Continuar con Google",
            iconName: "g.circle.fill",
            style: .filled(
                background: AppColors.googleButtonBackground,
                foreground: AppColors.googleButtonText
            ),
            accessibilityLabel: "Continuar con Google",
            accessibilityHint: "Inicia sesión usando tu cuenta de Google",
            action: {}
        )

        PrimaryActionButton(
            title: "Continuar con correo electrónico",
            iconName: "envelope.fill",
            style: .outlined(
                borderColor: AppColors.outlineButtonBorder,
                foreground: AppColors.outlineButtonText
            ),
            accessibilityLabel: "Continuar con correo electrónico",
            accessibilityHint: "Inicia sesión usando tu dirección de correo electrónico",
            action: {}
        )

        PrimaryActionButton(
            title: "Cargando...",
            style: .filled(
                background: AppColors.googleButtonBackground,
                foreground: AppColors.googleButtonText
            ),
            isLoading: true,
            action: {}
        )

        PrimaryActionButton(
            title: "Deshabilitado",
            style: .outlined(
                borderColor: AppColors.outlineButtonBorder,
                foreground: AppColors.outlineButtonText
            ),
            isDisabled: true,
            action: {}
        )
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
