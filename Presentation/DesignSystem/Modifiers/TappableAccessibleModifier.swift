// TappableAccessibleModifier.swift
// RubyTune — Design System / Modifiers
//
// A ViewModifier that makes any arbitrary view tappable with
// full VoiceOver accessibility support (button trait, label, hint).

import SwiftUI

// MARK: - TappableAccessibleModifier

/// Makes any view tappable with proper accessibility metadata.
///
/// Adds `.isButton` accessibility trait, a VoiceOver label, and an
/// optional hint to any view. Use this when the underlying view is not
/// a native `Button` but still needs to respond to taps accessibly.
///
/// Usage:
/// ```swift
/// Image("albumCover")
///     .modifier(TappableAccessibleModifier(
///         label: "Abrir álbum",
///         hint: "Muestra el detalle del álbum seleccionado",
///         action: { openAlbum() }
///     ))
///
/// // Or via the convenience extension:
/// Image("albumCover")
///     .tappableAccessible(
///         label: "Abrir álbum",
///         hint: "Muestra el detalle del álbum seleccionado",
///         action: { openAlbum() }
///     )
/// ```
struct TappableAccessibleModifier: ViewModifier {

    // MARK: - Properties

    /// VoiceOver label describing what this element is.
    let label: String

    /// VoiceOver hint describing what happens when it is activated.
    let hint: String?

    /// The action executed on tap.
    let action: () -> Void

    // MARK: - Body

    func body(content: Content) -> some View {
        content
            .onTapGesture(perform: action)
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(.isButton)
    }
}

// MARK: - View Extension

extension View {

    /// Makes the view tappable with VoiceOver button accessibility.
    ///
    /// - Parameters:
    ///   - label: VoiceOver label for the element.
    ///   - hint: Optional VoiceOver hint describing the action.
    ///   - action: The closure executed on tap.
    /// - Returns: A view with tap gesture and accessibility configured.
    func tappableAccessible(
        label: String,
        hint: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        modifier(TappableAccessibleModifier(label: label, hint: hint, action: action))
    }
}

// MARK: - Preview

#Preview("TappableAccessibleModifier") {
    VStack(spacing: AppSpacing.lg) {
        RoundedRectangle(cornerRadius: AppRadius.card)
            .fill(AppColors.brandRed)
            .frame(width: 120, height: 120)
            .overlay(
                Image(systemName: "music.note")
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
            )
            .tappableAccessible(
                label: "Portada de álbum",
                hint: "Toca para ver el detalle del álbum",
                action: {}
            )

        Text("El rectángulo rojo de arriba es tappable y accesible via VoiceOver")
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.secondaryText)
            .multilineTextAlignment(.center)
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
