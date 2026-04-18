// EmailInputContainer.swift
// RubyTune — Presentation / Features / Authentication / EmailInput
//
// CONTAINER component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Owns the EmailInputViewModel via DependencyContainer
//   - Observes ViewModel state changes
//   - Passes data and callbacks DOWN to EmailInputView (presentational)
//   - Handles side effects: error alerts, navigation to the next step
//   - Provides a custom Back button on the navigation bar
//
// The View knows nothing about the ViewModel, DI, or navigation paths.

import SwiftUI

/// Container for the email input feature.
///
/// Owns the `EmailInputViewModel`, wires its state to `EmailInputView`,
/// and consumes `otpRequestedSuccessfully` to perform navigation.
///
/// The `@Binding` on `navigationPath` is how this screen communicates
/// "push the next destination" or "go back" to the owning coordinator.
struct EmailInputContainer: View {

    // MARK: - Navigation

    /// Binding to the shared auth navigation path, owned by `AuthCoordinator`.
    /// Used to push the next route or pop this screen.
    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    /// ViewModel lives for the lifetime of this container instance.
    @State private var viewModel = DependencyContainer.live.makeEmailInputViewModel()

    // MARK: - Body

    var body: some View {
        EmailInputView(
            email: $viewModel.email,
            isLoading: viewModel.isLoading,
            validationError: viewModel.validationError,
            canSubmit: viewModel.canSubmit,
            onSendCode: {
                Task { await viewModel.sendCode() }
            }
        )
        // MARK: - Navigation bar
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    if !navigationPath.isEmpty {
                        navigationPath.removeLast()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .padding(AppSpacing.xs)
                }
                .accessibilityLabel("Volver")
                .accessibilityHint("Vuelve a la pantalla anterior")
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)

        // MARK: - Side effects

        // Error alert — shown for any async error (network, backend, etc.)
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

        // OTP requested successfully — push the verification screen.
        // The email is carried through the route so the next screen knows
        // which address to verify against and display in its subtitle.
        .onChange(of: viewModel.otpRequestedSuccessfully) { _, newValue in
            guard newValue else { return }
            navigationPath.append(.otpVerification(email: viewModel.email))
            viewModel.consumeOTPSuccess()
        }
    }
}

// MARK: - Preview

#Preview("EmailInputContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                EmailInputContainer(navigationPath: $path)
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
