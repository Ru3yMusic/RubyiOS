// AppPasswordField.swift
// RubyTune — Design System / Atoms
//
// Capsule-shaped password field with a reveal/hide toggle (eye icon).
// Used inside the register wizard for both `password` and `confirmPassword`.
// Style mirrors `PillTextField` so the wizard reads as a coherent set.

import SwiftUI

/// A pill-shaped password field with an eye toggle to reveal or hide the
/// typed value.
///
/// Toggling the eye swaps a `SecureField` for a `TextField` (and vice-versa)
/// so the keyboard adapts and the text becomes legible. Focus is preserved
/// across the swap by applying `.focused` once on the wrapping `Group`.
///
/// Usage:
/// ```swift
/// AppPasswordField(text: $password, placeholder: "Contraseña")
/// ```
struct AppPasswordField: View {

    // MARK: - Props

    /// Two-way binding to the underlying password string.
    @Binding var text: String

    /// Placeholder shown when `text` is empty.
    let placeholder: String

    // MARK: - Local State

    /// `true` when the user has tapped the eye icon to make the password
    /// legible. Reset to `false` is responsibility of the parent if needed.
    @State private var isRevealed: Bool = false

    /// Tracks focus to drive the focused-border color and width.
    @FocusState private var isFocused: Bool

    // MARK: - Init

    init(text: Binding<String>, placeholder: String) {
        self._text = text
        self.placeholder = placeholder
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            inputField
                .foregroundStyle(AppColors.pillFieldText)
                .font(AppTypography.bodyDescription)
                .textContentType(.password)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)

            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? "eye.slash" : "eye")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(AppColors.pillFieldPlaceholder)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isRevealed ? "Ocultar contraseña" : "Mostrar contraseña")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.pillFieldBackground)
        .clipShape(Capsule())
        .overlay(
            Capsule().strokeBorder(
                isFocused ? AppColors.brandRedLight : AppColors.pillFieldBorder,
                lineWidth: isFocused ? 1.5 : 1.0
            )
        )
    }

    // MARK: - Helpers

    /// Styled placeholder text reused by both branches of `inputField`.
    private var promptText: Text {
        Text(placeholder).foregroundStyle(AppColors.pillFieldPlaceholder)
    }

    // MARK: - Subviews

    /// Renders either a `SecureField` (hidden) or a `TextField` (revealed).
    /// The `Group` wrapper lets `.focused` be applied only once.
    private var inputField: some View {
        Group {
            if isRevealed {
                TextField("", text: $text, prompt: promptText)
            } else {
                SecureField("", text: $text, prompt: promptText)
            }
        }
        .focused($isFocused)
    }
}

// MARK: - Preview

#Preview("AppPasswordField — Empty") {
    AppPasswordField(text: .constant(""), placeholder: "Contraseña")
        .padding(AppSpacing.xl)
        .background(
            LinearGradient(
                colors: [
                    AppColors.registerGradientTop,
                    AppColors.registerGradientUpperMid,
                    AppColors.registerGradientLowerMid,
                    AppColors.registerGradientBottom
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .preferredColorScheme(.dark)
}
