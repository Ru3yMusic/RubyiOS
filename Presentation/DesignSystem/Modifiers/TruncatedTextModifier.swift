// TruncatedTextModifier.swift
// RubyTune — Design System / Modifiers
//
// A reusable ViewModifier that clamps a Text view to N lines
// with trailing ellipsis truncation.
//
// NOTE: This modifier is implemented and available for use,
// but is NOT applied to any text in the current login screen.
// It will be used in future screens (track listings, artist descriptions, etc.)

import SwiftUI

// MARK: - TruncatedTextModifier

/// A `ViewModifier` that limits text to a maximum number of lines
/// and truncates with "..." if the content exceeds that limit.
///
/// Usage:
/// ```swift
/// Text("Una descripción muy larga que podría no caber en pantalla...")
///     .modifier(TruncatedTextModifier(lines: 2))
///
/// // Or via the convenience extension:
/// Text("...")
///     .truncatedText(lines: 2)
/// ```
///
/// - Note: This modifier is NOT applied to any view on the login screen.
///   It is provided here as a reusable component for future screens.
struct TruncatedTextModifier: ViewModifier {

    // MARK: - Properties

    /// Maximum number of lines before truncation kicks in.
    let lines: Int

    // MARK: - Body

    func body(content: Content) -> some View {
        content
            .lineLimit(lines)
            .truncationMode(.tail)
    }
}

// MARK: - View Extension

extension View {

    /// Clamps text to `lines` lines with trailing "..." truncation.
    ///
    /// - Parameter lines: The maximum number of lines to display.
    /// - Returns: A view with line limit and tail truncation applied.
    func truncatedText(lines: Int) -> some View {
        modifier(TruncatedTextModifier(lines: lines))
    }
}

// MARK: - Preview

#Preview("TruncatedTextModifier") {
    VStack(alignment: .leading, spacing: AppSpacing.lg) {
        Text("Sin truncar:")
            .font(AppTypography.footerLink)
            .foregroundStyle(AppColors.secondaryText)

        Text("Descubrí, escuchá y sentí la música que te mueve. Millones de canciones y podcasts a tu alcance, en cualquier momento y desde cualquier lugar del mundo.")
            .font(AppTypography.bodyDescription)
            .foregroundStyle(AppColors.primaryText)

        Text("Truncado a 2 líneas:")
            .font(AppTypography.footerLink)
            .foregroundStyle(AppColors.secondaryText)

        Text("Descubrí, escuchá y sentí la música que te mueve. Millones de canciones y podcasts a tu alcance, en cualquier momento y desde cualquier lugar del mundo.")
            .font(AppTypography.bodyDescription)
            .foregroundStyle(AppColors.primaryText)
            .truncatedText(lines: 2)
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
