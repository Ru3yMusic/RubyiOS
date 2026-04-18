// User.swift
// RubyTune — Domain Layer
//
// Core entity representing an authenticated user.
// Lives in the Domain layer — no framework dependencies.

import Foundation

/// Represents an authenticated user within the RubyTune domain.
///
/// This entity is framework-agnostic and must not import SwiftUI or UIKit.
/// It is the source of truth for user identity across the application.
struct User: Equatable, Identifiable {

    // MARK: - Properties

    /// Unique identifier for the user (UUID string from backend).
    let id: String

    /// Primary email address associated with the account.
    let email: String

    /// Optional display name shown in the UI (e.g. "Franco P.").
    let displayName: String?

    /// Optional remote URL for the user's profile picture.
    let avatarURL: URL?
}
