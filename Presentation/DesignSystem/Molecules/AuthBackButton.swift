// AuthBackButton.swift
// RubyTune — Design System / Molecules
//
// Reusable back button for authentication / registration screens.
// Renders a white chevron in the top-leading corner. Decoupled from
// `NavigationStack`: it just fires a callback so the parent decides
// whether to pop the path or call `dismiss()`.

import SwiftUI

/// A circular tap target with a leading chevron. Used by the wizard scaffold
/// (and any other auth screen) to provide a consistent back affordance when
/// the default `NavigationBar` is hidden.
///
/// Usage:
/// ```swift
/// AuthBackButton(action: { dismiss() })
/// ```
struct AuthBackButton: View {

    /// Action invoked when the button is tapped.
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Volver")
        .accessibilityHint("Vuelve a la pantalla anterior")
    }
}

// MARK: - Preview

#Preview("AuthBackButton") {
    AuthBackButton(action: {})
        .padding(AppSpacing.lg)
        .background(AppColors.primaryBackground)
        .preferredColorScheme(.dark)
}
