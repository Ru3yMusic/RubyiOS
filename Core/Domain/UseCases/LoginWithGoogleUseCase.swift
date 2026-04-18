// LoginWithGoogleUseCase.swift
// RubyTune — Domain Layer
//
// Encapsulates the business logic for signing in via Google OAuth.
// Currently a passthrough, but exists to allow future injection of
// analytics, logging, session validation, or pre/post-login hooks.

import Foundation

/// Use case responsible for initiating and completing a Google Sign-In flow.
///
/// Follows the single-responsibility principle — this struct knows only
/// about authenticating via Google. It delegates the actual OAuth work
/// to the injected `AuthRepository`.
struct LoginWithGoogleUseCase {

    // MARK: - Dependencies

    private let repository: AuthRepository

    // MARK: - Initializer

    /// Creates a new instance with the given repository.
    /// - Parameter repository: The auth repository to delegate network/OAuth work to.
    init(repository: AuthRepository) {
        self.repository = repository
    }

    // MARK: - Execution

    /// Executes the Google Sign-In flow.
    ///
    /// - Throws: `AuthError` describing why authentication failed.
    /// - Returns: A valid `Session` on successful sign-in.
    func execute() async throws -> Session {
        // TODO: Add analytics event "login_attempt_google" here when analytics are integrated.
        let session = try await repository.signInWithGoogle()
        // TODO: Add analytics event "login_success_google" here when analytics are integrated.
        return session
    }
}
