// AuthError.swift
// RubyTune — Domain Layer
//
// Defines all authentication-related errors surfaced through the Domain layer.
// Conforms to LocalizedError so the UI can display descriptive Spanish messages.

import Foundation

/// Errors that can occur during any authentication flow in RubyTune.
///
/// Each case maps to a user-facing Spanish message via `LocalizedError`.
/// The underlying system error is preserved when available for diagnostics.
enum AuthError: Error {

    // MARK: - Cases

    /// The user cancelled the authentication flow (e.g. dismissed Google Sign-In sheet).
    case cancelledByUser

    /// The provided credentials are invalid (wrong password, malformed email, etc.).
    case invalidCredentials

    /// A network-level failure occurred. Wraps the underlying system error.
    case networkFailure(underlying: Error)

    /// The OTP code entered by the user does not match the one sent.
    case invalidOTP

    /// The OTP code has expired and a new one must be requested.
    case expiredOTP

    /// An unexpected error occurred. Wraps the underlying error for diagnostics.
    case unknown(Error)
}

// MARK: - LocalizedError

extension AuthError: LocalizedError {

    /// A user-facing description of the error in Rioplatense Spanish.
    var errorDescription: String? {
        switch self {
        case .cancelledByUser:
            return "Cancelaste el inicio de sesión. Intentalo de nuevo cuando quieras."
        case .invalidCredentials:
            return "Las credenciales ingresadas no son válidas. Verificá tu correo y contraseña."
        case .networkFailure:
            return "Hubo un problema de conexión. Revisá tu internet y volvé a intentarlo."
        case .invalidOTP:
            return "El código ingresado es incorrecto. Revisá el correo y volvé a intentarlo."
        case .expiredOTP:
            return "El código expiró. Solicitá uno nuevo para continuar."
        case .unknown:
            return "Ocurrió un error inesperado. Por favor, intentalo de nuevo."
        }
    }
}

// MARK: - Equatable (for testing)

extension AuthError: Equatable {

    static func == (lhs: AuthError, rhs: AuthError) -> Bool {
        switch (lhs, rhs) {
        case (.cancelledByUser, .cancelledByUser): return true
        case (.invalidCredentials, .invalidCredentials): return true
        case (.networkFailure, .networkFailure): return true
        case (.invalidOTP, .invalidOTP): return true
        case (.expiredOTP, .expiredOTP): return true
        case (.unknown, .unknown): return true
        default: return false
        }
    }
}
