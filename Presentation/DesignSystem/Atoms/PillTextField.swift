// PillTextField.swift
// RubyTune — Design System / Atoms
//
// Capsule-shaped text input used inside the multi-step register wizard.
// Distinct from `AppTextField`, which is the rectangular field used in the
// OTP / login flows. This one has no inline error UI on purpose — the
// register wizard surfaces validation errors through native alerts.

import SwiftUI

/// A pill-shaped, single-line text field for the register wizard screens.
///
/// Sits on the wizard's red-to-black gradient with a translucent white fill
/// and a subtle border that shifts to brand-red while focused.
///
/// Usage:
/// ```swift
/// PillTextField(
///     text: $email,
///     placeholder: "tucorreo@ejemplo.com",
///     contentType: .email
/// )
/// ```
struct PillTextField: View {

    // MARK: - Content Type

    /// Content type hint that drives keyboard layout and autofill.
    /// `password` is intentionally NOT here — use `AppPasswordField` instead,
    /// since password fields need a reveal toggle and a different layout.
    enum ContentType {
        /// Email keyboard + `UITextContentType.emailAddress` autofill.
        case email
        /// Plain text with default keyboard.
        case text
    }

    // MARK: - Props

    /// Two-way binding to the underlying string value.
    @Binding var text: String

    /// Placeholder string shown when `text` is empty.
    let placeholder: String

    /// Content type hint — drives keyboard, autofill, and capitalisation.
    let contentType: ContentType

    // MARK: - Local State

    /// Tracks focus to drive the focused border color and width.
    @FocusState private var isFocused: Bool

    // MARK: - Init

    init(
        text: Binding<String>,
        placeholder: String,
        contentType: ContentType = .text
    ) {
        self._text = text
        self.placeholder = placeholder
        self.contentType = contentType
    }

    // MARK: - Body

    var body: some View {
        TextField(
            "",
            text: $text,
            prompt: Text(placeholder).foregroundStyle(AppColors.pillFieldPlaceholder)
        )
        .focused($isFocused)
        .foregroundStyle(AppColors.pillFieldText)
        .font(AppTypography.bodyDescription)
        .keyboardType(keyboardType)
        .textContentType(textContentType)
        .textInputAutocapitalization(contentType == .email ? .never : .sentences)
        .autocorrectionDisabled(contentType == .email)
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

    private var keyboardType: UIKeyboardType {
        switch contentType {
        case .email: return .emailAddress
        case .text:  return .default
        }
    }

    private var textContentType: UITextContentType? {
        switch contentType {
        case .email: return .emailAddress
        case .text:  return nil
        }
    }
}

// MARK: - Preview

#Preview("PillTextField — Empty") {
    struct PreviewWrapper: View {
        @State private var value = ""

        var body: some View {
            PillTextField(
                text: $value,
                placeholder: "Nombre Completo",
                contentType: .text
            )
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
        }
    }

    return PreviewWrapper()
        .preferredColorScheme(.dark)
}
