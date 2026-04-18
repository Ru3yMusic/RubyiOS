// Session.swift
// RubyTune — Domain Layer
//
// Represents an active authentication session.
// Encapsulates tokens and the associated user identity.

import Foundation

/// Represents an active authentication session for a RubyTune user.
///
/// Immutable by design — a new session is created on each successful
/// authentication or token refresh cycle.
struct Session: Equatable {

    // MARK: - Properties

    /// Short-lived JWT used to authenticate API requests.
    let accessToken: String

    /// Long-lived token used to obtain a new access token without re-login.
    let refreshToken: String

    /// The authenticated user this session belongs to.
    let user: User

    /// UTC date after which the access token is considered expired.
    let expiresAt: Date

    // MARK: - Computed

    /// Returns `true` if the access token has expired at the given date.
    func isExpired(at date: Date = .now) -> Bool {
        date >= expiresAt
    }
}
