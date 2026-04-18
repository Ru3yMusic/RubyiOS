// AppTextField.swift
// RubyTune — Design System / Atoms
//
// A reusable text input atom for RubyTune forms.
// Designed to live on dark backgrounds (auth, profile, chat, etc.)
// and to express validation state visually via border color.
//
// Content type hints drive keyboard behavior and iOS autofill suggestions
// (email, password), which improves UX at zero design cost.

import SwiftUI

/// A reusable text field atom for RubyTune forms.
///
/// Sits on dark surfaces with a translucent background and a subtle border
/// that turns red when `errorMessage` is non-nil, brand-red when focused,
/// and white-20%-opacity when idle.
///
/// Usage:
/// ```swift
/// AppTextField(
///     text: $email,
///     placeholder: "Ingresa tu correo electrónico",
///     contentType: .email,
///     errorMessage: viewModel.validationError
/// )
/// ```
struct AppTextField: View {

    // MARK: - Content Type

    /// Content type hint for keyboard and autofill behavior.
    enum ContentType {
        /// Email keyboard + `UITextContentType.emailAddress` autofill.
        case email
        /// Secure entry — renders a `SecureField`.
        case password
        /// Plain text with default keyboard.
        case text
    }

    // MARK: - Props

    /// Two-way binding to the underlying text value.
    @Binding var text: String

    /// Prompt text shown when the field is empty.
    let placeholder: String

    /// Content type hint — drives keyboard, autofill, and secure entry.
    let contentType: ContentType

    /// Non-nil when the input has a validation or async error.
    /// The message is displayed below the field in red.
    let errorMessage: String?

    // MARK: - Local State

    /// Tracks focus to drive the focused-border color.
    @FocusState private var isFocused: Bool

    // MARK: - Init

    init(
        text: Binding<String>,
        placeholder: String,
        contentType: ContentType = .text,
        errorMessage: String? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.contentType = contentType
        self.errorMessage = errorMessage
    }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            inputField
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.md)
                .background(AppColors.secondaryBackground.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .strokeBorder(borderColor, lineWidth: borderWidth)
                )

            if let errorMessage, !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.errorText)
                    .padding(.leading, AppSpacing.xs)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: errorMessage)
    }

    // MARK: - Private Subviews

    /// Renders either a `TextField` or `SecureField` depending on content type.
    @ViewBuilder
    private var inputField: some View {
        switch contentType {
        case .password:
            SecureField("", text: $text, prompt: promptText)
                .focused($isFocused)
                .foregroundStyle(AppColors.primaryText)
                .font(AppTypography.bodyDescription)
                .textContentType(.password)

        default:
            TextField("", text: $text, prompt: promptText)
                .focused($isFocused)
                .foregroundStyle(AppColors.primaryText)
                .font(AppTypography.bodyDescription)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
        }
    }

    /// Styled placeholder text (muted white).
    private var promptText: Text {
        Text(placeholder)
            .foregroundStyle(AppColors.primaryText.opacity(0.5))
    }

    // MARK: - Helpers

    private var keyboardType: UIKeyboardType {
        switch contentType {
        case .email: return .emailAddress
        default:     return .default
        }
    }

    private var textContentType: UITextContentType? {
        switch contentType {
        case .email:    return .emailAddress
        case .password: return .password
        default:        return nil
        }
    }

    /// Border color priority: error > focused > idle.
    private var borderColor: Color {
        if errorMessage != nil {
            return AppColors.errorText
        }
        if isFocused {
            return AppColors.brandRed
        }
        return Color.white.opacity(0.2)
    }

    /// Slightly thicker border when focused or in error, for visual emphasis.
    private var borderWidth: CGFloat {
        (errorMessage != nil || isFocused) ? 1.5 : 1.0
    }
}

// MARK: - Preview

#Preview("AppTextField — States") {
    struct PreviewWrapper: View {
        @State private var empty = ""
        @State private var valid = "usuario@rubytune.com"
        @State private var invalid = "no-es-email"
        @State private var password = "secreta"

        var body: some View {
            VStack(spacing: AppSpacing.lg) {
                AppTextField(
                    text: $empty,
                    placeholder: "Ingresa tu correo electrónico",
                    contentType: .email
                )

                AppTextField(
                    text: $valid,
                    placeholder: "Ingresa tu correo electrónico",
                    contentType: .email
                )

                AppTextField(
                    text: $invalid,
                    placeholder: "Ingresa tu correo electrónico",
                    contentType: .email,
                    errorMessage: "Ingresá un correo electrónico válido."
                )

                AppTextField(
                    text: $password,
                    placeholder: "Contraseña",
                    contentType: .password
                )
            }
            .padding(AppSpacing.xl)
            .background(AppColors.primaryBackground)
        }
    }

    return PreviewWrapper()
        .preferredColorScheme(.dark)
}
