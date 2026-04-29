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

    /// Seed extracted directly from the path's tail when the user finished
    /// onboarding. Computed (not `@State`) so the very first body evaluation
    /// after `OnboardingCompleteContainer` appends `.home(seed)` already
    /// returns `MainCoordinator` — without first rendering the auth
    /// `NavigationStack` with `.home` pushed on top.
    ///
    /// Why this matters: `MainCoordinator` mounts `HomeContainer`,
    /// `LibraryContainer` and `profileOverlay`, each of which owns its
    /// own `NavigationStack`. Mounting all of that *inside* the auth
    /// `NavigationStack` produces nested stacks with different path types
    /// (`[AuthRoute]` outside, `[LibraryRoute]` inside) — which on iOS 17+
    /// crashes with `SwiftUI.AnyNavigationPath.Error.comparisonTypeMismatch`
    /// the moment Home tries to render. The previous `@State` + `onChange`
    /// pattern delayed the swap by one frame, leaving SwiftUI to push
    /// `.home` into the outer stack and instantiate the inner stacks —
    /// which is exactly the moment the user got "kicked out" of the app
    /// after tapping "Escuchar ahora" / "Ahora no".
    private var signedInSeed: PlayerSeed? {
        if case .home(let seed) = path.last { return seed }
        return nil
    }

    @ViewBuilder
    var body: some View {
        if let seed = signedInSeed {
            // Logged-in scaffold. `authNavigationPath` keeps the binding
            // so `MainCoordinator.handleSignOut()` can `removeAll()` and
            // bring us back to the auth `NavigationStack` below.
            MainCoordinator(
                initialPlayerSeed: seed,
                authNavigationPath: $path
            )
        } else {
            NavigationStack(path: $path) {
                LoginContainer(navigationPath: $path)
                    .navigationDestination(for: AuthRoute.self) { route in
                        destination(for: route)
                    }
            }
        }
    }

    /// Destinations rendered by the auth `NavigationStack`. `.home` is
    /// intentionally a placeholder — by the time SwiftUI re-evaluates the
    /// body after `.home(seed)` is appended, `signedInSeed` already
    /// resolves to non-nil and the body returns `MainCoordinator` instead
    /// of this `NavigationStack`. The case must still exist so the switch
    /// below stays exhaustive over `AuthRoute`.
    @ViewBuilder
    private func destination(for route: AuthRoute) -> some View {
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
        case .home:
            // Unreachable at runtime: the body's `signedInSeed` computed
            // property turns non-nil the moment `.home` lands at the
            // path's tail, so the body switches to `MainCoordinator`
            // before SwiftUI ever tries to materialise this destination.
            // Kept so the switch above stays exhaustive.
            Color.clear
        }
    }
}

// MARK: - Preview

#Preview("AuthCoordinator — Live") {
    AuthCoordinator()
        .preferredColorScheme(.dark)
}
