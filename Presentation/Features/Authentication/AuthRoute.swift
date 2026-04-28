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

    /// Email + password sign-in screen for users with an existing account.
    /// Replaces the OTP entry path as the default "Iniciar sesión" target.
    case signIn

    // MARK: - Register Wizard
    //
    // Steps 2..5 carry the partially-filled `RegisterDraft` forward as an
    // associated value. The draft accumulates the user's inputs across the
    // wizard. Step 1 has no payload because it's the entry point — the
    // container builds the initial draft on success and pushes step 2.

    /// Step 1 of the multi-step register wizard — user enters their email.
    case registerEmail

    /// Step 2 — user creates a password.
    case registerPassword(draft: RegisterDraft)

    /// Step 3 — user picks their birthdate.
    case registerBirthdate(draft: RegisterDraft)

    /// Step 4 — user picks how they identify (gender).
    case registerGender(draft: RegisterDraft)

    /// Step 5 — user types their display name and accepts terms/privacy.
    case registerName(draft: RegisterDraft)

    // MARK: - Onboarding & Home (transitional)
    //
    // These routes live here temporarily so the post-register flow can be
    // demonstrated end-to-end. Once a `RootCoordinator` / `MainCoordinator`
    // exists, `home` (and likely the onboarding cases) move out of the auth
    // graph — auth should not own logged-in destinations long-term.
    //
    // TODO: Move `.home` to `MainCoordinator` when the root coordinator exists.
    // TODO: Consider giving onboarding its own coordinator (`OnboardingRoute`).

    /// Onboarding step 1 — user picks 3+ artists they like.
    case artistPicker

    /// Onboarding step 2 — confirmation screen with "Escuchar ahora" / "Ahora no".
    case onboardingComplete(selectedArtistIds: [String])

    /// Final destination after onboarding. Receives a `PlayerSeed` so it knows
    /// which song to surface and whether playback should be auto-started.
    case home(playerSeed: PlayerSeed)

}
