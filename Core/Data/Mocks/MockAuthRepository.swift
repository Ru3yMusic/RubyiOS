// MockAuthRepository.swift
// RubyTune — Data Layer (Mocks)
//
// In-memory mock implementation of AuthRepository.
// Simulates network delays and realistic success/failure scenarios.
// Used in development, Previews, and unit tests.
//
// TODO: Reemplazar con implementación real contra microservicios RubyMusic

import Foundation

/// Mock implementation of `AuthRepository` for development and testing.
///
/// Simulates realistic async delays and covers the main success/failure
/// scenarios for each authentication method without hitting any real backend.
///
/// - Important: Never use this class in production builds.
final class MockAuthRepository: AuthRepository {

    // MARK: - Mock Data

    private let mockUser = User(
        id: "mock-user-001",
        email: "usuario.demo@rubytune.com",
        displayName: "Usuario Demo",
        avatarURL: nil
    )

    // MARK: - AuthRepository

    /// Simulates a Google Sign-In OAuth flow with a 1.5 second network delay.
    ///
    /// Always succeeds and returns a mock session for the demo user.
    func signInWithGoogle() async throws -> Session {
        // Simulate OAuth round-trip latency
        try await Task.sleep(nanoseconds: 1_500_000_000)

        return Session(
            accessToken: "mock-access-token-google-\(UUID().uuidString)",
            refreshToken: "mock-refresh-token-google-\(UUID().uuidString)",
            user: mockUser,
            expiresAt: Date.now.addingTimeInterval(3600) // 1 hour from now
        )
    }

    /// Simulates sending an OTP to the given email with a 1 second delay.
    ///
    /// - Throws: `AuthError.invalidCredentials` if the email doesn't contain "@".
    func requestEmailOTP(email: String) async throws {
        // Simulate server-side email delivery latency
        try await Task.sleep(nanoseconds: 1_000_000_000)

        guard email.contains("@") else {
            throw AuthError.invalidCredentials
        }

        // In production: server sends OTP to email address.
        // Here we do nothing — the valid code is always "123456".
    }

    /// Simulates OTP verification with a 1 second delay.
    ///
    /// - Throws: `AuthError.invalidOTP` for any code other than "123456".
    /// - Returns: A mock session on successful verification.
    func verifyEmailOTP(email: String, code: String) async throws -> Session {
        // Simulate server-side verification latency
        try await Task.sleep(nanoseconds: 1_000_000_000)

        guard code == "123456" else {
            throw AuthError.invalidOTP
        }

        return Session(
            accessToken: "mock-access-token-email-\(UUID().uuidString)",
            refreshToken: "mock-refresh-token-email-\(UUID().uuidString)",
            user: User(
                id: "mock-user-email-001",
                email: email,
                displayName: nil,
                avatarURL: nil
            ),
            expiresAt: Date.now.addingTimeInterval(3600)
        )
    }
}
