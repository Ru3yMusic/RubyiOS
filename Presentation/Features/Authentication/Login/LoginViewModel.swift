// LoginViewModel.swift
// RubyTune — Presentation / Features / Authentication / Login
//
// ViewModel for the login screen. Uses @Observable (Swift 5.9+).
// Owns the login use cases and exposes reactive state for the view.
// Error messages are localized in Rioplatense Spanish.

import SwiftUI

/// ViewModel for the RubyTune login screen.
///
/// Manages async authentication flows, loading state, and error messaging.
/// Uses the `@Observable` macro (Swift 5.9+) — no need for `@Published`.
///
/// Designed to be owned by `LoginContainer` and passed as a parameter
/// (not observed directly) by `LoginView`.
@Observable
final class LoginViewModel {

    // MARK: - State

    /// `true` while a Google Sign-In request is in flight.
    private(set) var isLoading: Bool = false

    /// Non-nil when an authentication error has occurred. Displayed to the user.
    var errorMessage: String? = nil

    // MARK: - Dependencies

    private let loginWithGoogleUseCase: LoginWithGoogleUseCase
    private let requestEmailOTPUseCase: RequestEmailOTPUseCase
    private let verifyEmailOTPUseCase: VerifyEmailOTPUseCase

    // MARK: - Initializer

    /// Creates a fully wired `LoginViewModel`.
    ///
    /// - Parameters:
    ///   - loginWithGoogleUseCase: Use case for Google OAuth sign-in.
    ///   - requestEmailOTPUseCase: Use case for requesting an email OTP.
    ///   - verifyEmailOTPUseCase: Use case for verifying an email OTP code.
    init(
        loginWithGoogleUseCase: LoginWithGoogleUseCase,
        requestEmailOTPUseCase: RequestEmailOTPUseCase,
        verifyEmailOTPUseCase: VerifyEmailOTPUseCase
    ) {
        self.loginWithGoogleUseCase = loginWithGoogleUseCase
        self.requestEmailOTPUseCase = requestEmailOTPUseCase
        self.verifyEmailOTPUseCase = verifyEmailOTPUseCase
    }

    // MARK: - Actions

    /// Initiates the Google Sign-In OAuth flow.
    ///
    /// Sets `isLoading` while the request is in flight.
    /// On success, the session is available for the container to handle navigation.
    /// On failure, `errorMessage` is set with a Spanish-localized description.
    @MainActor
    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil

        do {
            let session = try await loginWithGoogleUseCase.execute()
            // TODO: Notificar al Container la sesión para navegar a Home
            _ = session
        } catch let authError as AuthError {
            errorMessage = authError.errorDescription
        } catch {
            errorMessage = AuthError.unknown(error).errorDescription
        }

        isLoading = false
    }

    /// Navigates to the existing account sign-in flow.
    func goToSignIn() {
        // TODO: Implementar navegación a pantalla de inicio de sesión con contraseña
        // cuando esa pantalla esté disponible.
    }

    /// Navigates to the account creation / registration flow.
    func goToSignUp() {
        // TODO: Implementar navegación a pantalla de creación de cuenta
        // cuando esa pantalla esté disponible.
    }

    // MARK: - Helpers

    /// Clears the current error message. Called when the user dismisses an error.
    func clearError() {
        errorMessage = nil
    }
}
