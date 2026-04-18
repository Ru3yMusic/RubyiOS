// AuthDTOs.swift
// RubyTune — Data Layer
//
// Data Transfer Objects for authentication API responses.
// These structs map 1:1 to the JSON shapes returned by the RubyMusic backend.
// They are NOT domain entities — use toDomain() to convert them.
//
// TODO: Reemplazar con implementación real contra microservicios RubyMusic

import Foundation

// MARK: - UserDTO

/// Represents the raw JSON shape of a user object from the RubyMusic API.
struct UserDTO: Codable {

    // MARK: Properties

    /// Backend-assigned unique identifier (UUID v4).
    let id: String

    /// Primary email address of the user.
    let email: String

    /// Optional display name. May be nil for new accounts.
    let displayName: String?

    /// Optional avatar URL string. Needs URL conversion before use.
    let avatarURL: String?

    // MARK: - CodingKeys

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case avatarURL   = "avatar_url"
    }

    // MARK: - Domain Conversion

    /// Converts this DTO into a domain `User` entity.
    ///
    /// The `avatarURL` string is parsed into a `URL` if possible; invalid
    /// URLs are silently dropped (prefer `nil` over a crash).
    func toDomain() -> User {
        User(
            id: id,
            email: email,
            displayName: displayName,
            avatarURL: avatarURL.flatMap { URL(string: $0) }
        )
    }
}

// MARK: - SessionDTO

/// Represents the raw JSON shape of an authentication session from the RubyMusic API.
struct SessionDTO: Codable {

    // MARK: Properties

    /// Short-lived JWT for API authorization.
    let accessToken: String

    /// Long-lived token used to refresh the access token.
    let refreshToken: String

    /// The authenticated user embedded in the session response.
    let user: UserDTO

    /// ISO-8601 string representing when the access token expires.
    let expiresAt: String

    // MARK: - CodingKeys

    enum CodingKeys: String, CodingKey {
        case accessToken  = "access_token"
        case refreshToken = "refresh_token"
        case user
        case expiresAt    = "expires_at"
    }

    // MARK: - Domain Conversion

    /// Converts this DTO into a domain `Session` entity.
    ///
    /// Falls back to `Date.distantFuture` if `expiresAt` cannot be parsed,
    /// so the app doesn't crash — but the session will appear to never expire
    /// until the backend rejects the token. This should be monitored.
    func toDomain() -> Session {
        let formatter = ISO8601DateFormatter()
        let expirationDate = formatter.date(from: expiresAt) ?? .distantFuture

        return Session(
            accessToken: accessToken,
            refreshToken: refreshToken,
            user: user.toDomain(),
            expiresAt: expirationDate
        )
    }
}
