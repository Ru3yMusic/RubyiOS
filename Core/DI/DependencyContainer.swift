// DependencyContainer.swift
// RubyTune — DI Layer
//
// Simple dependency injection container.
// Provides a single place to wire up concrete implementations to abstractions.
// Uses a static `.preview` instance wired with mocks for SwiftUI Previews.
//
// TODO: Reemplazar MockAuthRepository con la implementación real cuando
// se integren los microservicios de RubyMusic.

import Foundation

/// Central dependency container for RubyTune.
///
/// Holds all shared dependencies and acts as a factory for ViewModels.
/// In a larger app this would be replaced by a proper DI framework,
/// but for the current scope this lightweight approach is sufficient.
///
/// Usage:
/// ```swift
/// let container = DependencyContainer.live
/// let viewModel = container.makeLoginViewModel()
/// ```
struct DependencyContainer {

    // MARK: - Dependencies

    /// The repository used for all authentication operations.
    let authRepository: AuthRepository

    // MARK: - Static Instances

    /// Live container wired with mock repository (replace with real implementation for production).
    ///
    /// TODO: Replace `MockAuthRepository()` with `RubyMusicAuthRepository(baseURL: ...)`
    /// when the real backend client is available.
    static let live = DependencyContainer(
        authRepository: MockAuthRepository()
    )

    /// Preview-safe container wired with mocks for SwiftUI Previews and tests.
    static let preview = DependencyContainer(
        authRepository: MockAuthRepository()
    )

    // MARK: - Factory Methods

    /// Creates a fully wired `LoginViewModel` ready for use in `LoginContainer`.
    ///
    /// - Returns: A `LoginViewModel` with all use cases injected.
    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(
            loginWithGoogleUseCase: LoginWithGoogleUseCase(repository: authRepository),
            requestEmailOTPUseCase: RequestEmailOTPUseCase(repository: authRepository),
            verifyEmailOTPUseCase: VerifyEmailOTPUseCase(repository: authRepository)
        )
    }

    /// Creates a fully wired `EmailInputViewModel` for use in `EmailInputContainer`.
    ///
    /// Only `RequestEmailOTPUseCase` is needed on this screen —
    /// verification happens on the next screen (OTP verification).
    ///
    /// - Returns: An `EmailInputViewModel` with its use case injected.
    func makeEmailInputViewModel() -> EmailInputViewModel {
        EmailInputViewModel(
            requestEmailOTPUseCase: RequestEmailOTPUseCase(repository: authRepository)
        )
    }

    /// Creates a fully wired `OTPVerificationViewModel` for use in `OTPVerificationContainer`.
    ///
    /// Needs both use cases:
    /// - `VerifyEmailOTPUseCase` to verify the typed code
    /// - `RequestEmailOTPUseCase` to resend a new code when the user asks for it
    ///
    /// - Parameter email: The email the code was sent to. Injected by the route.
    /// - Returns: An `OTPVerificationViewModel` with its use cases injected.
    func makeOTPVerificationViewModel(email: String) -> OTPVerificationViewModel {
        OTPVerificationViewModel(
            email: email,
            verifyEmailOTPUseCase: VerifyEmailOTPUseCase(repository: authRepository),
            requestEmailOTPUseCase: RequestEmailOTPUseCase(repository: authRepository)
        )
    }
}
