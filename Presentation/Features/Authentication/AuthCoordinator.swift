// AuthCoordinator.swift
// RubyTune — Presentation / Features / Authentication
//
// Root coordinator for the authentication flow.
//
// Owns the `NavigationStack` and the typed `path` of `AuthRoute` values.
// Each feature container in the auth flow receives the path as a `@Binding`
// so it can push new routes or pop itself without coupling to sibling screens.
//
// This is the only place in the auth flow that knows about the NavigationStack.
// Feature containers only know about `AuthRoute` and the `navigationPath` binding.

import SwiftUI

/// Root view of the RubyTune auth flow. Owns the NavigationStack.
///
/// Layout:
/// - Root destination: `LoginContainer`
/// - Pushed destinations (one per `AuthRoute` case):
///     - `.emailInput` → `EmailInputContainer`
///     - `.otpVerification(email:)` → `OTPVerificationContainer`
///     - `.signIn` → `SignInContainer`
///     - `.registerEmail` → `RegisterEmailContainer`
///     - `.registerPassword(draft:)` → `RegisterPasswordContainer`
///     - `.registerBirthdate(draft:)` → `RegisterBirthdateContainer`
///     - `.registerGender(draft:)` → `RegisterGenderContainer`
///     - `.registerName(draft:)` → `RegisterNameContainer`
///     - `.artistPicker` → `ArtistPickerContainer`
///     - `.onboardingComplete(selectedArtistIds:)` → `OnboardingCompleteContainer`
///     - `.home(playerSeed:)` → `MainCoordinator` (root of the logged-in app)
///
/// Adding a new screen is a 2-step change:
///   1) Add the case to `AuthRoute`
///   2) Add the matching branch in `.navigationDestination` below
struct AuthCoordinator: View {

    /// Typed navigation stack for the auth flow.
    /// Starts empty — `LoginContainer` is the root.
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            LoginContainer(navigationPath: $path)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case .emailInput:
                        EmailInputContainer(navigationPath: $path)
                    case .otpVerification(let email):
                        OTPVerificationContainer(
                            email: email,
                            navigationPath: $path
                        )
                    case .signIn:
                        SignInContainer(navigationPath: $path)
                    case .registerEmail:
                        RegisterEmailContainer(navigationPath: $path)
                    case .registerPassword(let draft):
                        RegisterPasswordContainer(
                            draft: draft,
                            navigationPath: $path
                        )
                    case .registerBirthdate(let draft):
                        RegisterBirthdateContainer(
                            draft: draft,
                            navigationPath: $path
                        )
                    case .registerGender(let draft):
                        RegisterGenderContainer(
                            draft: draft,
                            navigationPath: $path
                        )
                    case .registerName(let draft):
                        RegisterNameContainer(
                            draft: draft,
                            navigationPath: $path
                        )
                    case .artistPicker:
                        ArtistPickerContainer(navigationPath: $path)
                    case .onboardingComplete(let selectedArtistIds):
                        OnboardingCompleteContainer(
                            selectedArtistIds: selectedArtistIds,
                            navigationPath: $path
                        )
                    case .home(let playerSeed):
                        MainCoordinator(
                            initialPlayerSeed: playerSeed,
                            authNavigationPath: $path
                        )
                    }
                }
        }
    }
}

// MARK: - Preview

#Preview("AuthCoordinator — Live") {
    AuthCoordinator()
        .preferredColorScheme(.dark)
}
