// OTPVerificationViewModel.swift
// RubyTune — Presentation / Features / Authentication / OTPVerification
//
// ViewModel for the OTP verification screen (step 2 of the email OTP flow).
// Uses @Observable (Swift 5.9+).
//
// Responsibilities:
//   - Hold the 6-digit code being entered
//   - Client-side validation (exactly 6 digits)
//   - Call VerifyEmailOTPUseCase when the user taps "Verificar"
//   - Expose loading + error state for the Container to render
//   - Handle a 30-second resend cooldown and call RequestEmailOTPUseCase
//   - Signal success so the Container can navigate to Home
//
// Navigation is NOT handled here — the Container owns the navigation path.

import SwiftUI

/// ViewModel for the OTP verification screen.
///
/// Manages the 6-digit code, async verification, resend cooldown, and errors.
/// On successful verification, exposes `verificationSuccessful = true` so the
/// Container can navigate to Home.
@Observable
final class OTPVerificationViewModel {

    // MARK: - Constants

    /// Cooldown (in seconds) after requesting/resending an OTP before the
    /// user is allowed to resend again. Prevents accidental spamming.
    private static let resendCooldownSeconds: Int = 30

    /// Required length of the OTP.
    private static let otpLength: Int = 6

    // MARK: - State

    /// The email address the code was sent to. Shown in the subtitle and
    /// used for both verification and resend.
    let email: String

    /// The 6-digit code being entered. Bound to the `OTPCodeInput` molecule.
    var code: String = ""

    /// `true` while a verify call is in flight.
    private(set) var isLoading: Bool = false

    /// `true` while a resend call is in flight.
    private(set) var isResending: Bool = false

    /// Non-nil when an async error has occurred (wrong code, network, etc.).
    var errorMessage: String? = nil

    /// Flips to `true` when the code has been verified successfully.
    /// The Container observes this to trigger navigation to Home.
    private(set) var verificationSuccessful: Bool = false

    /// Seconds remaining until the user can resend the code again.
    /// When `0`, the "Reenviar" link becomes tappable.
    private(set) var resendSecondsRemaining: Int = 0

    // MARK: - Dependencies

    private let verifyEmailOTPUseCase: VerifyEmailOTPUseCase
    private let requestEmailOTPUseCase: RequestEmailOTPUseCase

    // MARK: - Initializer

    /// Creates a fully wired `OTPVerificationViewModel`.
    /// - Parameters:
    ///   - email: The email address the OTP was sent to.
    ///   - verifyEmailOTPUseCase: The use case that verifies the OTP.
    ///   - requestEmailOTPUseCase: The use case used to resend a new OTP.
    init(
        email: String,
        verifyEmailOTPUseCase: VerifyEmailOTPUseCase,
        requestEmailOTPUseCase: RequestEmailOTPUseCase
    ) {
        self.email = email
        self.verifyEmailOTPUseCase = verifyEmailOTPUseCase
        self.requestEmailOTPUseCase = requestEmailOTPUseCase

        // A fresh OTP was just sent by the previous screen, so start the
        // cooldown immediately to avoid an instant re-send.
        self.resendSecondsRemaining = Self.resendCooldownSeconds
    }

    // MARK: - Computed State

    /// `true` when the code is exactly 6 numeric digits.
    var isCodeComplete: Bool {
        code.count == Self.otpLength && code.allSatisfy { $0.isNumber }
    }

    /// `true` when the "Verificar" button should be tappable.
    /// Requires a complete code, no in-flight verify, no in-flight resend.
    var canSubmit: Bool {
        isCodeComplete && !isLoading && !isResending
    }

    /// `true` when the user can tap "Reenviar".
    var canResend: Bool {
        resendSecondsRemaining <= 0 && !isLoading && !isResending
    }

    // MARK: - Actions

    /// Verifies the entered code against the backend (via the use case).
    ///
    /// On success, sets `verificationSuccessful = true` so the Container can
    /// navigate. On failure, populates `errorMessage` and clears the code so
    /// the user can type again.
    @MainActor
    func verifyCode() async {
        guard canSubmit else { return }

        isLoading = true
        errorMessage = nil

        do {
            let session = try await verifyEmailOTPUseCase.execute(email: email, code: code)
            // TODO: Persist session (Keychain) when session storage is in place.
            _ = session
            verificationSuccessful = true
        } catch let authError as AuthError {
            errorMessage = authError.errorDescription
            // Clear the code so the user can re-type without backspacing 6 times.
            code = ""
        } catch {
            errorMessage = AuthError.unknown(error).errorDescription
            code = ""
        }

        isLoading = false
    }

    /// Requests a new OTP and restarts the cooldown timer.
    ///
    /// Guarded by `canResend` — does nothing while cooldown is active.
    @MainActor
    func resendCode() async {
        guard canResend else { return }

        isResending = true
        errorMessage = nil
        code = ""

        do {
            try await requestEmailOTPUseCase.execute(email: email)
            resendSecondsRemaining = Self.resendCooldownSeconds
        } catch let authError as AuthError {
            errorMessage = authError.errorDescription
        } catch {
            errorMessage = AuthError.unknown(error).errorDescription
        }

        isResending = false
    }

    // MARK: - Timer

    /// Called every second by the Container to decrement the cooldown.
    /// Using this pattern (instead of an internal Task) keeps the ViewModel
    /// deterministic and easily testable — no hidden timers.
    func tickCooldown() {
        guard resendSecondsRemaining > 0 else { return }
        resendSecondsRemaining -= 1
    }

    // MARK: - Helpers

    /// Clears the error message (called when the user dismisses the alert).
    func clearError() {
        errorMessage = nil
    }

    /// Resets the success flag after the Container has consumed it by navigating.
    func consumeVerificationSuccess() {
        verificationSuccessful = false
    }
}
