// LoginContainer.swift
// RubyTune — Presentation / Features / Authentication / Login
//
// CONTAINER component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Owns and creates the LoginViewModel via DependencyContainer
//   - Owns the background slider state (current index + auto-advance timer)
//   - Wires callbacks for the three CTAs (Google / Iniciar sesión / Crear Cuenta)
//   - Handles side effects: error alerts + pushing onto the auth navigation stack
//   - Contains NO layout or visual logic
//
// Navigation is performed by appending routes to `navigationPath`, which is
// owned by `AuthCoordinator`. The ViewModel knows nothing about navigation.
//
// LoginView knows nothing about LoginViewModel, DependencyContainer, routes,
// or the slider timer — it just renders whatever it is told to render.

import SwiftUI

/// Container for the Login feature.
///
/// Acts as the welcome / entry screen of the app. Owns the `LoginViewModel`,
/// drives the background image slider (auto-rotation every few seconds), and
/// delegates all visual rendering to the `LoginView` presentational component.
///
/// Receives a binding to the shared auth navigation path so that tapping
/// "Iniciar sesión" can push the `.signIn` route (email + password). The
/// legacy `.emailInput` → OTP path is no longer reached from this screen.
struct LoginContainer: View {

    // MARK: - Navigation

    /// Binding to the auth flow navigation path, owned by `AuthCoordinator`.
    /// Used to push new destinations onto the stack.
    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    /// The ViewModel is owned here — not in LoginView.
    /// @State keeps it alive for the container's lifetime.
    @State private var viewModel = DependencyContainer.live.makeLoginViewModel()

    /// Currently visible slide of the background image carousel.
    /// Drives both `BackgroundSlider` and `PaginationDots` inside `LoginView`.
    @State private var currentSlideIndex: Int = 0

    /// Token that drives the auto-advance task. Mutating it cancels the
    /// in-flight wait and restarts a fresh `slideInterval` countdown — this is
    /// how `resetSliderTimer()` "resets" the carousel without juggling raw
    /// `Timer` instances.
    @State private var slideTimerToken: UUID = UUID()

    // MARK: - Slider Configuration

    /// Asset catalog names for the welcome background slider.
    /// Missing assets fall back to a transparent layer (gradient stays visible),
    /// so the screen never crashes during development.
    private let backgroundAssetNames: [String] = [
        "authBackground1",
        "authBackground2",
        "authBackground3",
    ]

    /// Seconds between auto-advances of the background slider.
    private let slideInterval: TimeInterval = 5.0

    // MARK: - Body

    var body: some View {
        LoginView(
            isLoading: viewModel.isLoading,
            errorMessage: viewModel.errorMessage,
            backgroundAssetNames: backgroundAssetNames,
            currentSlideIndex: currentSlideIndex,
            onGoogleTap: {
                // Mock action — kept wired to the existing mock use case so
                // the loading spinner still demonstrates the flow. The
                // ViewModel sets `isAuthenticated = true` on success; this
                // container observes that flag below.
                Task { await viewModel.signInWithGoogle() }
            },
            onSignInTap: {
                // Tapping "Iniciar sesión" pushes the email + password
                // sign-in screen. The legacy email → OTP route still
                // exists but is no longer the welcome screen entry point.
                navigationPath.append(.signIn)
            },
            onCreateAccountTap: {
                // Pushes step 1 of the multi-step register wizard.
                navigationPath.append(.registerEmail)
            },
            onDotTap: { index in
                jumpToSlide(index)
            },
            onScreenTap: {
                resetSliderTimer()
            }
        )
        // MARK: - Side Effects

        // Error alert — shown whenever errorMessage is set
        .alert(
            "Ups, algo salió mal",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.clearError() } }
            )
        ) {
            Button("Entendido", role: .cancel) {
                viewModel.clearError()
            }
        } message: {
            if let message = viewModel.errorMessage {
                Text(message)
            }
        }

        // Auto-advance loop. Bound to `slideTimerToken`: any time the token
        // changes, the in-flight task is cancelled and a fresh countdown
        // begins — that's how `resetSliderTimer()` works.
        .task(id: slideTimerToken) {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(slideInterval))
                guard !Task.isCancelled else { return }
                advanceSlide()
            }
        }

        // Authentication signal — set by the ViewModel on Google success.
        // Home doesn't exist yet, so we only log; navigation comes later.
        .onChange(of: viewModel.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated {
                print("USER AUTHENTICATED")
            }
        }
    }

    // MARK: - Helpers

    /// Advances to the next slide, wrapping back to 0 at the end.
    /// No-op when the asset list is empty.
    private func advanceSlide() {
        guard !backgroundAssetNames.isEmpty else { return }
        currentSlideIndex = (currentSlideIndex + 1) % backgroundAssetNames.count
    }

    /// Jumps the carousel to a specific slide and resets the auto-advance
    /// countdown so the user gets the full `slideInterval` on the chosen slide.
    private func jumpToSlide(_ index: Int) {
        guard !backgroundAssetNames.isEmpty,
              backgroundAssetNames.indices.contains(index) else { return }
        currentSlideIndex = index
        resetSliderTimer()
    }

    /// Restarts the auto-advance countdown without mutating the current slide.
    /// Called when the user taps the screen.
    private func resetSliderTimer() {
        slideTimerToken = UUID()
    }
}

// MARK: - Preview

#Preview("LoginContainer — Live") {
    struct Wrapper: View {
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
                        default:
                            EmptyView()
                        }
                    }
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
