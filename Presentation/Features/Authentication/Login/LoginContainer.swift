// LoginContainer.swift
// RubyTune — Presentation / Features / Authentication / Login
//
// CONTAINER component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Owns and creates the LoginViewModel via DependencyContainer
//   - Observes ViewModel state changes
//   - Passes data and callbacks DOWN to LoginView (the presentational component)
//   - Handles side effects: error alerts + pushing onto the auth navigation stack
//   - Contains NO layout or visual logic
//
// Navigation is performed by appending routes to `navigationPath`, which is
// owned by `AuthCoordinator`. The ViewModel knows nothing about navigation.
//
// LoginView knows nothing about LoginViewModel, DependencyContainer, or routes.

import SwiftUI

/// Container for the Login feature.
///
/// Owns the `LoginViewModel`, wires callbacks, and delegates all visual
/// rendering to the `LoginView` presentational component.
///
/// Receives a binding to the shared auth navigation path so that tapping
/// "Continuar con correo electrónico" can push the `.emailInput` route.
struct LoginContainer: View {

    // MARK: - Navigation

    /// Binding to the auth flow navigation path, owned by `AuthCoordinator`.
    /// Used to push new destinations onto the stack.
    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    /// The ViewModel is owned here — not in LoginView.
    /// @State keeps it alive for the container's lifetime.
    @State private var viewModel = DependencyContainer.live.makeLoginViewModel()

    // MARK: - Body

    var body: some View {
        LoginView(
            isLoading: viewModel.isLoading,
            errorMessage: viewModel.errorMessage,
            onGoogleTap: {
                Task { await viewModel.signInWithGoogle() }
            },
            onEmailTap: {
                // Navigation lives in the Container, not in the ViewModel.
                // Push the email input screen onto the auth stack.
                navigationPath.append(.emailInput)
            },
            onSignInTap: {
                viewModel.goToSignIn()
            },
            onSignUpTap: {
                viewModel.goToSignUp()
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
                        }
                    }
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
