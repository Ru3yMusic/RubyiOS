// EmailInputViewModel.swift
// RubyTune — Presentation / Features / Authentication / EmailInput
//
// ViewModel for the email input screen (step 1 of the email OTP flow).
// Uses @Observable (Swift 5.9+) — no @Published required.
//
// Responsibilities:
//   - Hold the email text being typed
//   - Run client-side email validation (regex) and expose inline errors
//   - Call RequestEmailOTPUseCase when the user taps "Enviar código"
//   - Expose a loading flag + error message for the Container to render
//   - Signal success so the Container can navigate to OTP verification
//
// Navigation is NOT handled here — the Container owns the `NavigationPath`.
// The ViewModel only exposes state; the Container decides where to go.

import SwiftUI

/// ViewModel for the RubyTune email input screen.
///
/// Manages the email text, client-side validation, async OTP request,
/// and error state. On successful request, flips `otpRequestedSuccessfully`
/// so the Container can trigger navigation to the OTP verification screen.
@Observable
final class EmailInputViewModel {

    // MARK: - State

    /// Email text entered by the user. Two-way bound from the input field.
    var email: String = ""

    /// `true` while a request-OTP call is in flight.
    private(set) var isLoading: Bool = false

    /// Non-nil when an async error has occurred (network, backend validation, etc.).
    var errorMessage: String? = nil

    /// Flips to `true` when the OTP has been successfully requested.
    /// The Container observes this to trigger navigation to the OTP screen,
    /// then calls `consumeOTPSuccess()` to reset it.
    private(set) var otpRequestedSuccessfully: Bool = false

    // MARK: - Dependencies

    private let requestEmailOTPUseCase: RequestEmailOTPUseCase

    // MARK: - Initializer

    /// Creates a fully wired `EmailInputViewModel`.
    /// - Parameter requestEmailOTPUseCase: The use case that requests an OTP.
    init(requestEmailOTPUseCase: RequestEmailOTPUseCase) {
        self.requestEmailOTPUseCase = requestEmailOTPUseCase
    }

    // MARK: - Computed State

    /// `true` when the email matches a minimally valid format.
    ///
    /// Pattern: `local@domain.tld`. We stay permissive on purpose —
    /// stricter validation lives on the backend to avoid rejecting
    /// unusual but technically valid addresses (+ aliases, long TLDs, etc.).
    var isEmailValid: Bool {
        let regex = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return email.range(of: regex, options: .regularExpression) != nil
    }

    /// Inline validation error shown under the input.
    /// Intentionally `nil` when the field is empty, so we don't yell at users
    /// before they start typing.
    var validationError: String? {
        guard !email.isEmpty else { return nil }
        return isEmailValid ? nil : "Ingresá un correo electrónico válido."
    }

    /// `true` when the "Enviar código" button should be tappable.
    /// Requires a valid email and no in-flight request.
    var canSubmit: Bool {
        isEmailValid && !isLoading
    }

    // MARK: - Actions

    /// Requests an OTP for the current email.
    ///
    /// Guarded by `canSubmit` — does nothing if the email is invalid or a
    /// request is already in flight. On success, sets `otpRequestedSuccessfully`.
    /// On failure, populates `errorMessage` with a Rioplatense Spanish message.
    @MainActor
    func sendCode() async {
        guard canSubmit else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await requestEmailOTPUseCase.execute(email: email)
            otpRequestedSuccessfully = true
        } catch let authError as AuthError {
            errorMessage = authError.errorDescription
        } catch {
            errorMessage = AuthError.unknown(error).errorDescription
        }

        isLoading = false
    }

    // MARK: - Helpers

    /// Clears the error message (called when the user dismisses the alert).
    func clearError() {
        errorMessage = nil
    }

    /// Resets the success flag after the Container has consumed it by navigating.
    /// Without this, re-entering the screen would immediately re-trigger navigation.
    func consumeOTPSuccess() {
        otpRequestedSuccessfully = false
    }
}
