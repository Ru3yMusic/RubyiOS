// OTPCodeInput.swift
// RubyTune — Design System / Molecules
//
// A self-contained 6-digit OTP input.
//
// Composed of 6 digit cells with auto-advance on input and auto-retreat on
// backspace. Only accepts numeric characters. Exposes the composed code as
// a single `@Binding<String>` so parents see the complete OTP as one value
// without ever reaching into the individual cells.
//
// Keyboard: number pad, with `textContentType(.oneTimeCode)` so iOS can
// autofill from SMS/email when available.

import SwiftUI

/// A 6-digit OTP code input molecule.
///
/// Usage:
/// ```swift
/// OTPCodeInput(
///     code: $viewModel.code,
///     errorMessage: viewModel.errorMessage,
///     isDisabled: viewModel.isLoading
/// )
/// ```
///
/// Design:
/// - 6 square cells with rounded corners
/// - Idle: subtle white border; focused: brand-red border; error: red border
/// - Auto-advance on typing a digit; auto-retreat on backspace
/// - Rejects non-numeric characters
/// - Supports `oneTimeCode` autofill on iOS
struct OTPCodeInput: View {

    // MARK: - Constants

    /// Number of digits in the OTP. Kept as a constant to avoid reshape bugs.
    private let digitCount: Int = 6

    // MARK: - Props

    /// Binding to the full concatenated OTP string. Parent sees only the
    /// assembled value; the cell-level state stays internal.
    @Binding var code: String

    /// Inline error shown below the cells. Red border when non-nil.
    let errorMessage: String?

    /// When `true`, the cells are not editable (e.g. while verifying).
    let isDisabled: Bool

    // MARK: - Local State

    /// One string per cell. Always exactly `digitCount` entries.
    @State private var digits: [String] = Array(repeating: "", count: 6)

    /// Which cell currently owns focus. `nil` means no cell is focused.
    @FocusState private var focusedIndex: Int?

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.sm) {
                ForEach(0..<digitCount, id: \.self) { index in
                    cellView(at: index)
                }
            }
            .frame(maxWidth: .infinity)

            if let errorMessage, !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.errorText)
                    .padding(.leading, AppSpacing.xs)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: errorMessage)
        .onAppear {
            // If the parent's code is non-empty (e.g. restored state),
            // seed the cells from it and focus the first empty cell.
            seedCellsFromCode()
            if let firstEmpty = digits.firstIndex(of: "") {
                focusedIndex = firstEmpty
            } else {
                focusedIndex = 0
            }
        }
        .onChange(of: code) { _, newValue in
            // Keep the cells in sync if the parent resets or pastes the code.
            if composedCode() != newValue {
                seedCellsFromCode()
            }
        }
    }

    // MARK: - Private Subviews

    /// A single digit cell. 48pt wide, 56pt tall, rounded.
    @ViewBuilder
    private func cellView(at index: Int) -> some View {
        TextField("", text: Binding(
            get: { digits[index] },
            set: { handleInput($0, at: index) }
        ))
        .focused($focusedIndex, equals: index)
        .keyboardType(.numberPad)
        .textContentType(.oneTimeCode)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
        .multilineTextAlignment(.center)
        .font(.system(size: 24, weight: .semibold, design: .monospaced))
        .foregroundStyle(AppColors.primaryText)
        .frame(width: 48, height: 56)
        .background(AppColors.secondaryBackground.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .strokeBorder(borderColor(for: index), lineWidth: borderWidth(for: index))
        )
        .disabled(isDisabled)
        .opacity(isDisabled ? AppColors.disabledOpacity : 1.0)
        .accessibilityLabel("Dígito \(index + 1) de \(digitCount)")
    }

    // MARK: - Input handling

    /// Called whenever a cell's text changes.
    ///
    /// Rules:
    /// - Only numeric characters are allowed. Non-digits are stripped.
    /// - If the user pastes multiple digits into one cell, they are spread
    ///   across subsequent cells.
    /// - When a cell goes from empty to filled, focus advances to the next.
    /// - When a cell goes from filled to empty, focus retreats to the previous.
    private func handleInput(_ newValue: String, at index: Int) {
        let filtered = newValue.filter { $0.isNumber }

        // Multi-character paste: spread across cells starting at index.
        if filtered.count > 1 {
            spreadDigits(filtered, startingAt: index)
            publishComposedCode()
            return
        }

        let oldValue = digits[index]
        digits[index] = filtered

        if filtered.isEmpty {
            // Backspace on an empty cell: go to the previous cell.
            if oldValue.isEmpty, index > 0 {
                focusedIndex = index - 1
            }
        } else {
            // Typed a digit: auto-advance if there is a next cell.
            if index < digitCount - 1 {
                focusedIndex = index + 1
            } else {
                // Last cell filled: release focus (closes the keyboard).
                focusedIndex = nil
            }
        }

        publishComposedCode()
    }

    /// Spreads a multi-character string across cells starting at `startIndex`.
    /// Extra characters beyond the last cell are ignored.
    private func spreadDigits(_ text: String, startingAt startIndex: Int) {
        let characters = Array(text)
        var writeIndex = startIndex
        var charIndex = 0

        while writeIndex < digitCount && charIndex < characters.count {
            digits[writeIndex] = String(characters[charIndex])
            writeIndex += 1
            charIndex += 1
        }

        // Focus the cell after the last written, or close keyboard if complete.
        if writeIndex < digitCount {
            focusedIndex = writeIndex
        } else {
            focusedIndex = nil
        }
    }

    // MARK: - Sync helpers

    /// Returns the concatenation of all current cell values.
    private func composedCode() -> String {
        digits.joined()
    }

    /// Updates the parent's `code` binding with the current composed value.
    private func publishComposedCode() {
        let newCode = composedCode()
        if code != newCode {
            code = newCode
        }
    }

    /// Reseeds the per-cell state from the parent's `code`.
    /// Truncates if the parent passes more than `digitCount` digits.
    private func seedCellsFromCode() {
        let characters = Array(code.filter { $0.isNumber }.prefix(digitCount))
        var next: [String] = Array(repeating: "", count: digitCount)
        for (i, c) in characters.enumerated() {
            next[i] = String(c)
        }
        digits = next
    }

    // MARK: - Visual helpers

    private func borderColor(for index: Int) -> Color {
        if errorMessage != nil {
            return AppColors.errorText
        }
        if focusedIndex == index {
            return AppColors.brandRed
        }
        return Color.white.opacity(0.2)
    }

    private func borderWidth(for index: Int) -> CGFloat {
        if errorMessage != nil { return 1.5 }
        if focusedIndex == index { return 1.5 }
        return 1.0
    }
}

// MARK: - Preview

#Preview("OTPCodeInput — States") {
    struct PreviewWrapper: View {
        @State private var empty = ""
        @State private var partial = "123"
        @State private var complete = "123456"
        @State private var errorCode = "999999"

        var body: some View {
            VStack(spacing: AppSpacing.xl) {
                OTPCodeInput(code: $empty, errorMessage: nil, isDisabled: false)
                OTPCodeInput(code: $partial, errorMessage: nil, isDisabled: false)
                OTPCodeInput(code: $complete, errorMessage: nil, isDisabled: false)
                OTPCodeInput(
                    code: $errorCode,
                    errorMessage: "El código ingresado es incorrecto. Revisá el correo y volvé a intentarlo.",
                    isDisabled: false
                )
            }
            .padding(AppSpacing.xl)
            .background(AppColors.primaryBackground)
        }
    }

    return PreviewWrapper()
        .preferredColorScheme(.dark)
}
