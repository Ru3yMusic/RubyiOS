// OTPVerificationContainer.swift
// RubyTune — Presentation / Features / Authentication / OTPVerification
//
// CONTAINER component in the Container/Presentational pattern.
//
// Responsibilities:
//   - Owns the OTPVerificationViewModel via DependencyContainer
//   - Drives the cooldown timer (1Hz) while the screen is on-screen
//   - Observes verificationSuccessful to trigger navigation to Home
//   - Handles side effects: error alerts, custom Back button
//
// The View knows nothing about the ViewModel, DI, timers, or routes.

import SwiftUI

/// Container for the OTP verification feature.
///
/// Receives the `email` to verify against and a binding to the shared auth
/// navigation path. Owns the ViewModel, ticks the resend cooldown every
/// second, and consumes `verificationSuccessful` to perform navigation.
struct OTPVerificationContainer: View {

    // MARK: - Input

    /// Email address the code was sent to. Injected by the coordinator.
    let email: String

    /// Binding to the shared auth navigation path, owned by `AuthCoordinator`.
    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    /// ViewModel lives for the lifetime of this container instance.
    @State private var viewModel: OTPVerificationViewModel

    /// 1Hz timer used to decrement the resend cooldown.
    /// Declared as a `Timer.TimerPublisher` so we can `.autoconnect()` on it
    /// and tear it down with the view's lifecycle.
    private let cooldownTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    // MARK: - Init

    init(email: String, navigationPath: Binding<[AuthRoute]>) {
        self.email = email
        self._navigationPath = navigationPath
        // Swift requires the ViewModel to be initialized here because
        // it depends on `email`, which is an init parameter.
        self._viewModel = State(
            initialValue: DependencyContainer.live.makeOTPVerificationViewModel(email: email)
        )
    }

    // MARK: - Body

    var body: some View {
        OTPVerificationView(
            email: viewModel.email,
            code: $viewModel.code,
            isLoading: viewModel.isLoading,
            isResending: viewModel.isResending,
            errorMessage: viewModel.errorMessage,
            canSubmit: viewModel.canSubmit,
            canResend: viewModel.canResend,
            resendSecondsRemaining: viewModel.resendSecondsRemaining,
            onVerifyTap: {
                Task { await viewModel.verifyCode() }
            },
            onResendTap: {
                Task { await viewModel.resendCode() }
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

        // Decrement the resend cooldown every second.
        .onReceive(cooldownTimer) { _ in
            viewModel.tickCooldown()
        }

        // Error alert — shown for any async error.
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

        // Verification succeeded — navigate to Home (not yet implemented).
        // When AuthRoute.home is added, uncomment the push below.
        .onChange(of: viewModel.verificationSuccessful) { _, newValue in
            guard newValue else { return }

            // TODO: Navegar a Home cuando la pantalla de Home esté lista.
            //       Ejemplo: navigationPath.append(.home) — o bien resetear
            //       el stack y pasar a otro flow con un router superior.

            viewModel.consumeVerificationSuccess()
        }
    }
}

// MARK: - Preview

#Preview("OTPVerificationContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                OTPVerificationContainer(
                    email: "usuario@rubytune.com",
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
