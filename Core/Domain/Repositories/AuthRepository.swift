// AuthRepository.swift
// RubyTune — Domain Layer
//
// Protocol defining the authentication contract.
// The Domain layer depends on this abstraction — never on a concrete implementation.
// Concrete implementations live in Core/Data/.

import Foundation

/// Contract for all authentication operations in RubyTune.
///
/// Conforming types are responsible for communicating with the appropriate
/// backend (REST API, Firebase, mock, etc.). The domain layer only knows
/// about this protocol — never about concrete implementations.
///
/// All methods are `async throws` and surface `AuthError` on failure.
protocol AuthRepository {

    /// Initiates the Google Sign-In OAuth flow and returns a valid session on success.
    ///
    /// - Throws: `AuthError.cancelledByUser` if the user dismisses the sheet,
    ///   `AuthError.networkFailure` on connectivity issues.
    /// - Returns: A `Session` containing tokens and the authenticated `User`.
    func signInWithGoogle() async throws -> Session

    /// Requests a one-time password (OTP) to be sent to the given email address.
    ///
    /// - Parameter email: The email address to send the OTP to.
    /// - Throws: `AuthError.invalidCredentials` if the email format is invalid,
    ///   `AuthError.networkFailure` on connectivity issues.
    func requestEmailOTP(email: String) async throws

    /// Verifies an OTP code for the given email and returns a session on success.
    ///
    /// - Parameters:
    ///   - email: The email address the OTP was sent to.
    ///   - code: The 6-digit code entered by the user.
    /// - Throws: `AuthError.invalidOTP` if the code is wrong,
    ///   `AuthError.expiredOTP` if the code has expired.
    /// - Returns: A `Session` containing tokens and the authenticated `User`.
    func verifyEmailOTP(email: String, code: String) async throws -> Session
}
