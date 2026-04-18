// AuthRoute.swift
// RubyTune — Presentation / Features / Authentication
//
// Typed navigation routes for the auth flow.
// Used as the value type of `NavigationStack`'s path in `AuthCoordinator`.
//
// Adding a new auth screen is a two-step change:
//   1) Add a new case here (e.g. `.otpVerification(email: String)`)
//   2) Add the matching `case` branch in `AuthCoordinator.navigationDestination`
// That's it — the rest of the app picks it up because the routing is type-safe.

import Foundation

/// Destinations reachable through the RubyTune authentication flow.
///
/// Conforms to `Hashable` so it can be used as the value type for
/// `NavigationStack(path:)`.
enum AuthRoute: Hashable {

    /// Email input screen — user types their address to request an OTP.
    case emailInput

    /// OTP verification screen — user types the 6-digit code sent to their email.
    ///
    /// The `email` associated value is carried through so the verification
    /// screen knows which address to verify against and display.
    case otpVerification(email: String)

    // MARK: - Planned (not yet wired)

    // TODO: case signUpForm
    // TODO: case passwordSignIn
}
