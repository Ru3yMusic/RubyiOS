// MockAuthRepositoryTests.swift
// RubyTune — Tests
//
// Unit tests for MockAuthRepository.
// Verifies the mock's simulated behaviors are correct and stable
// so tests that depend on it have a reliable contract.
//
// Run these in Xcode — they cannot be executed on Windows.

import XCTest
@testable import RubyTune

final class MockAuthRepositoryTests: XCTestCase {

    // MARK: - Subject Under Test

    private var sut: MockAuthRepository!

    override func setUp() {
        super.setUp()
        sut = MockAuthRepository()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - signInWithGoogle()

    /// signInWithGoogle() should return a session with non-empty access and refresh tokens.
    func test_signInWithGoogle_returnsSessionWithNonEmptyTokens() async throws {
        // When
        let session = try await sut.signInWithGoogle()

        // Then
        XCTAssertFalse(session.accessToken.isEmpty, "accessToken must not be empty")
        XCTAssertFalse(session.refreshToken.isEmpty, "refreshToken must not be empty")
        XCTAssertFalse(session.user.id.isEmpty, "user.id must not be empty")
        XCTAssertFalse(session.user.email.isEmpty, "user.email must not be empty")
    }

    /// signInWithGoogle() returns a session that is not yet expired.
    func test_signInWithGoogle_returnsNonExpiredSession() async throws {
        // When
        let session = try await sut.signInWithGoogle()

        // Then
        XCTAssertFalse(
            session.isExpired(),
            "Mock session should not be expired at time of creation"
        )
    }

    /// signInWithGoogle() returns unique tokens on each call (UUID-based).
    func test_signInWithGoogle_returnsUniqueTokensPerCall() async throws {
        // When
        let session1 = try await sut.signInWithGoogle()
        let session2 = try await sut.signInWithGoogle()

        // Then
        XCTAssertNotEqual(
            session1.accessToken, session2.accessToken,
            "Each sign-in should produce a unique access token"
        )
    }

    // MARK: - requestEmailOTP()

    /// requestEmailOTP with a valid email should not throw.
    func test_requestEmailOTP_validEmail_doesNotThrow() async {
        // Given
        let validEmail = "usuario@rubytune.com"

        // When / Then
        do {
            try await sut.requestEmailOTP(email: validEmail)
            // Success — no assertion needed
        } catch {
            XCTFail("requestEmailOTP should not throw for a valid email. Got: \(error)")
        }
    }

    /// requestEmailOTP with an email missing "@" should throw AuthError.invalidCredentials.
    func test_requestEmailOTP_invalidEmailMissingAtSign_throwsInvalidCredentials() async {
        // Given
        let invalidEmail = "usuariosinArroba.com"

        // When
        do {
            try await sut.requestEmailOTP(email: invalidEmail)
            XCTFail("Should have thrown AuthError.invalidCredentials")
        } catch let error as AuthError {
            // Then
            XCTAssertEqual(
                error, .invalidCredentials,
                "Expected .invalidCredentials for email without '@'"
            )
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    /// requestEmailOTP with an empty string should throw AuthError.invalidCredentials.
    func test_requestEmailOTP_emptyEmail_throwsInvalidCredentials() async {
        // Given
        let emptyEmail = ""

        // When
        do {
            try await sut.requestEmailOTP(email: emptyEmail)
            XCTFail("Should have thrown AuthError.invalidCredentials")
        } catch let error as AuthError {
            // Then
            XCTAssertEqual(error, .invalidCredentials)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - verifyEmailOTP()

    /// verifyEmailOTP with code "123456" should return a valid session.
    func test_verifyEmailOTP_correctCode_returnsSession() async throws {
        // Given
        let email = "test@rubytune.com"
        let validCode = "123456"

        // When
        let session = try await sut.verifyEmailOTP(email: email, code: validCode)

        // Then
        XCTAssertFalse(session.accessToken.isEmpty, "Session accessToken must not be empty")
        XCTAssertEqual(
            session.user.email, email,
            "Session user email should match the input email"
        )
    }

    /// verifyEmailOTP with any code other than "123456" should throw AuthError.invalidOTP.
    func test_verifyEmailOTP_wrongCode_throwsInvalidOTP() async {
        // Given
        let email = "test@rubytune.com"
        let wrongCodes = ["000000", "654321", "abcdef", "12345", ""]

        for code in wrongCodes {
            do {
                _ = try await sut.verifyEmailOTP(email: email, code: code)
                XCTFail("Should have thrown .invalidOTP for code: '\(code)'")
            } catch let error as AuthError {
                XCTAssertEqual(
                    error, .invalidOTP,
                    "Expected .invalidOTP for code '\(code)', got \(error)"
                )
            } catch {
                XCTFail("Unexpected error type for code '\(code)': \(error)")
            }
        }
    }

    /// verifyEmailOTP correct code returns a session that is not yet expired.
    func test_verifyEmailOTP_correctCode_returnsNonExpiredSession() async throws {
        // When
        let session = try await sut.verifyEmailOTP(email: "a@b.com", code: "123456")

        // Then
        XCTAssertFalse(session.isExpired(), "Verified session should not be immediately expired")
    }
}
