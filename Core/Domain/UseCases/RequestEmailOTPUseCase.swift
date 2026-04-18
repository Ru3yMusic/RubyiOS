// RequestEmailOTPUseCase.swift
// RubyTune — Domain Layer
//
// Encapsulates the business logic for requesting an email OTP.
// Currently a passthrough but exists to allow future validation rules,
// rate-limiting checks, or analytics hooks before hitting the repository.

import Foundation

/// Use case responsible for requesting a one-time password sent to an email address.
///
/// This is step 1 of the email authentication flow.
/// Step 2 is handled by `VerifyEmailOTPUseCase`.
struct RequestEmailOTPUseCase {

    // MARK: - Dependencies

    private let repository: AuthRepository

    // MARK: - Initializer

    /// Creates a new instance with the given repository.
    /// - Parameter repository: The auth repository to delegate the OTP request to.
    init(repository: AuthRepository) {
        self.repository = repository
    }

    // MARK: - Execution

    /// Requests an OTP to be sent to the specified email address.
    ///
    /// - Parameter email: The user's email address. Must be a valid format.
    /// - Throws: `AuthError.invalidCredentials` if the email is malformed,
    ///   `AuthError.networkFailure` on connectivity issues.
    func execute(email: String) async throws {
        // TODO: Add client-side email format validation here for faster feedback.
        // TODO: Add analytics event "otp_requested" when analytics are integrated.
        try await repository.requestEmailOTP(email: email)
    }
}
