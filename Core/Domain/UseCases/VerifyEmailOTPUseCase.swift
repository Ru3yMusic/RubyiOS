// VerifyEmailOTPUseCase.swift
// RubyTune — Domain Layer
//
// Encapsulates the business logic for verifying an email OTP code.
// This is step 2 of the email authentication flow.

import Foundation

/// Use case responsible for verifying the OTP code entered by the user.
///
/// This is step 2 of the email authentication flow.
/// Step 1 is handled by `RequestEmailOTPUseCase`.
struct VerifyEmailOTPUseCase {

    // MARK: - Dependencies

    private let repository: AuthRepository

    // MARK: - Initializer

    /// Creates a new instance with the given repository.
    /// - Parameter repository: The auth repository to delegate OTP verification to.
    init(repository: AuthRepository) {
        self.repository = repository
    }

    // MARK: - Execution

    /// Verifies the OTP code for the given email and returns a session on success.
    ///
    /// - Parameters:
    ///   - email: The email address the OTP was sent to.
    ///   - code: The 6-digit code entered by the user.
    /// - Throws: `AuthError.invalidOTP` if the code doesn't match,
    ///   `AuthError.expiredOTP` if the code has expired.
    /// - Returns: A valid `Session` on successful verification.
    func execute(email: String, code: String) async throws -> Session {
        // TODO: Add client-side 6-digit format validation here for faster feedback.
        // TODO: Add analytics event "otp_verified" when analytics are integrated.
        return try await repository.verifyEmailOTP(email: email, code: code)
    }
}
