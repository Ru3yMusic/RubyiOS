// LoginViewModelTests.swift
// RubyTune — Tests
//
// Unit tests for LoginViewModel.
// Run these in Xcode — they cannot be executed on Windows.
//
// Tests cover:
//   - signInWithGoogle() success path (loading state lifecycle)
//   - signInWithGoogle() error path (errorMessage set with Spanish message)
//   - continueWithEmail() toggles showEmailFlow

import XCTest
@testable import RubyTune

// MARK: - Helpers

/// A controllable mock repository for precise test scenarios.
private final class ControllableMockRepository: AuthRepository {

    /// If set, `signInWithGoogle()` throws this error.
    var googleSignInError: Error?

    /// The session returned on a successful sign-in.
    var mockSession: Session = Session(
        accessToken: "test-access-token",
        refreshToken: "test-refresh-token",
        user: User(
            id: "test-user-id",
            email: "test@rubytune.com",
            displayName: "Test User",
            avatarURL: nil
        ),
        expiresAt: Date.distantFuture
    )

    func signInWithGoogle() async throws -> Session {
        if let error = googleSignInError { throw error }
        return mockSession
    }

    func requestEmailOTP(email: String) async throws {
        // No-op for these tests
    }

    func verifyEmailOTP(email: String, code: String) async throws -> Session {
        return mockSession
    }
}

// MARK: - LoginViewModelTests

@MainActor
final class LoginViewModelTests: XCTestCase {

    // MARK: - Subject Under Test

    private var repository: ControllableMockRepository!
    private var sut: LoginViewModel!

    override func setUp() {
        super.setUp()
        repository = ControllableMockRepository()
        sut = LoginViewModel(
            loginWithGoogleUseCase: LoginWithGoogleUseCase(repository: repository),
            requestEmailOTPUseCase: RequestEmailOTPUseCase(repository: repository),
            verifyEmailOTPUseCase: VerifyEmailOTPUseCase(repository: repository)
        )
    }

    override func tearDown() {
        sut = nil
        repository = nil
        super.tearDown()
    }

    // MARK: - signInWithGoogle() — Success Path

    /// When sign-in succeeds, isLoading must go true then false, and errorMessage stays nil.
    func test_signInWithGoogle_success_clearsLoadingState() async {
        // Given: repository returns a valid session (default behavior)
        XCTAssertFalse(sut.isLoading, "isLoading should start false")
        XCTAssertNil(sut.errorMessage, "errorMessage should start nil")

        // When
        await sut.signInWithGoogle()

        // Then
        XCTAssertFalse(sut.isLoading, "isLoading should be false after completion")
        XCTAssertNil(sut.errorMessage, "errorMessage should remain nil on success")
    }

    // MARK: - signInWithGoogle() — Error Path

    /// When sign-in throws AuthError.networkFailure, errorMessage is set in Spanish.
    func test_signInWithGoogle_networkError_setsSpanishErrorMessage() async {
        // Given
        repository.googleSignInError = AuthError.networkFailure(
            underlying: NSError(domain: "test", code: -1009)
        )

        // When
        await sut.signInWithGoogle()

        // Then
        XCTAssertFalse(sut.isLoading, "isLoading should be false after error")
        XCTAssertNotNil(sut.errorMessage, "errorMessage must be set when sign-in fails")

        let message = try! XCTUnwrap(sut.errorMessage)
        XCTAssertTrue(
            message.contains("conexión") || message.contains("internet"),
            "Error message should mention connectivity in Spanish. Got: \(message)"
        )
    }

    /// When sign-in throws AuthError.cancelledByUser, errorMessage reflects cancellation.
    func test_signInWithGoogle_cancelledByUser_setsSpanishErrorMessage() async {
        // Given
        repository.googleSignInError = AuthError.cancelledByUser

        // When
        await sut.signInWithGoogle()

        // Then
        let message = try! XCTUnwrap(sut.errorMessage)
        XCTAssertTrue(
            message.contains("Cancelaste"),
            "Error message should indicate user cancellation in Spanish. Got: \(message)"
        )
    }

    /// When sign-in throws an unknown error, errorMessage uses the fallback Spanish message.
    func test_signInWithGoogle_unknownError_setsFallbackErrorMessage() async {
        // Given
        repository.googleSignInError = NSError(domain: "UnknownDomain", code: 999)

        // When
        await sut.signInWithGoogle()

        // Then
        let message = try! XCTUnwrap(sut.errorMessage)
        XCTAssertFalse(message.isEmpty, "errorMessage must not be empty on unknown error")
    }

    // MARK: - continueWithEmail()

    /// continueWithEmail() should toggle showEmailFlow to true.
    func test_continueWithEmail_setsShowEmailFlowTrue() {
        // Given
        XCTAssertFalse(sut.showEmailFlow, "showEmailFlow should start false")

        // When
        sut.continueWithEmail()

        // Then
        XCTAssertTrue(sut.showEmailFlow, "showEmailFlow must be true after continueWithEmail()")
    }

    // MARK: - clearError()

    /// clearError() should nil out the errorMessage.
    func test_clearError_nilsOutErrorMessage() async {
        // Given: cause an error first
        repository.googleSignInError = AuthError.cancelledByUser
        await sut.signInWithGoogle()
        XCTAssertNotNil(sut.errorMessage)

        // When
        sut.clearError()

        // Then
        XCTAssertNil(sut.errorMessage, "clearError() must nil out errorMessage")
    }
}
