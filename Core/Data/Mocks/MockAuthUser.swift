// MockAuthUser.swift
// RubyTune — Core / Data / Mocks
//
// Persistence DTO for the local UserDefaults-backed mock auth store.
// Field names mirror the web/backend (`displayName`, `profilePhotoUrl`,
// `role`, `status`, `authProvider`, `isEmailVerified`, `onboardingCompleted`,
// `favoriteArtistIds`) so the future migration to the real
// `POST /api/v1/auth/login` response is a direct rename.
//
// NOTE: Intentionally separate from the in-memory Domain `User`. The Domain
// `User` is what `MockAuthRepository` returns on Google / OTP flows. This
// DTO is the local row stored under `ruby_mock_auth_users` while the email
// + password flow runs entirely on-device.

import Foundation

/// Local persistence record for a registered user (mock auth flow).
///
/// Custom `init(from decoder:)` keeps already-persisted users from older
/// builds loadable: every non-identity field falls back to a default
/// when the JSON on disk doesn't have it. Same pattern as `MockPlaylist`.
struct MockAuthUser: Codable, Equatable, Identifiable {
    let id: String
    var email: String
    var password: String
    var displayName: String
    var profilePhotoUrl: String?
    var role: MockAuthRole
    var status: MockAuthStatus
    var authProvider: MockAuthProvider
    var isEmailVerified: Bool
    var onboardingCompleted: Bool
    var favoriteArtistIds: [String]
}

extension MockAuthUser {
    /// Single source of truth for "is the avatar usable?" — drops `nil`,
    /// empty strings, and whitespace-only values so the UI renders the
    /// fallback icon instead of trying to load an invalid URL.
    var resolvedProfilePhotoUrl: String? {
        guard let url = profilePhotoUrl,
              !url.trimmingCharacters(in: .whitespaces).isEmpty
        else { return nil }
        return url
    }

    enum CodingKeys: String, CodingKey {
        case id, email, password, displayName, profilePhotoUrl,
             role, status, authProvider,
             isEmailVerified, onboardingCompleted, favoriteArtistIds
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.email = try c.decode(String.self, forKey: .email)
        self.password = try c.decode(String.self, forKey: .password)
        self.displayName = try c.decode(String.self, forKey: .displayName)
        self.profilePhotoUrl = try? c.decode(String.self, forKey: .profilePhotoUrl)
        self.role = (try? c.decode(MockAuthRole.self, forKey: .role)) ?? .user
        self.status = (try? c.decode(MockAuthStatus.self, forKey: .status)) ?? .active
        self.authProvider = (try? c.decode(MockAuthProvider.self, forKey: .authProvider)) ?? .email
        self.isEmailVerified = (try? c.decode(Bool.self, forKey: .isEmailVerified)) ?? true
        self.onboardingCompleted = (try? c.decode(Bool.self, forKey: .onboardingCompleted)) ?? false
        self.favoriteArtistIds = (try? c.decode([String].self, forKey: .favoriteArtistIds)) ?? []
    }
}

/// Role string aligned with the backend enum (`USER`, `ADMIN`).
enum MockAuthRole: String, Codable, Equatable {
    case user  = "USER"
    case admin = "ADMIN"
}

/// Account lifecycle status aligned with the backend enum.
enum MockAuthStatus: String, Codable, Equatable {
    case active   = "ACTIVE"
    case blocked  = "BLOCKED"
    case inactive = "INACTIVE"
}

/// Authentication source aligned with the backend enum.
enum MockAuthProvider: String, Codable, Equatable {
    case email  = "EMAIL"
    case google = "GOOGLE"
}
