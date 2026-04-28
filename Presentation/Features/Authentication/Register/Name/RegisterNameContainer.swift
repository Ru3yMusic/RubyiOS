// RegisterNameContainer.swift
// RubyTune — Presentation / Features / Authentication / Register / Name
//
// CONTAINER for step 5 (final) of the register wizard.
//
// Responsibilities:
//   - Receives the partial `RegisterDraft` (email/password/birthDate/gender).
//   - Owns `RegisterNameViewModel`.
//   - Wraps the presentational view in `RegisterScreenScaffold`.
//   - On "Crear cuenta": validates the form, registers the user via
//     `MockAuthStore` (which also installs the session) and pushes
//     `.artistPicker` to start onboarding.
//   - Surfaces validation / duplicate-email errors as a native `.alert(...)`.
//   - On Back: pops `navigationPath`.

import SwiftUI

struct RegisterNameContainer: View {

    /// Draft accumulated through steps 1-4 (email, password, birthDate, gender).
    let draft: RegisterDraft

    @Binding var navigationPath: [AuthRoute]

    @State private var viewModel = RegisterNameViewModel()

    private let authStore = MockAuthStore.shared

    var body: some View {
        RegisterScreenScaffold(
            currentStep: 5,
            onBack: { popOrDismiss() }
        ) {
            RegisterNameView(
                name: $viewModel.name,
                termsAccepted: $viewModel.termsAccepted,
                privacyAccepted: $viewModel.privacyAccepted,
                marketingOptOut: $viewModel.marketingOptOut,
                dataSharingAccepted: $viewModel.dataSharingAccepted,
                onCreateTap: handleCreateAccount
            )
        }
        .alert(
            viewModel.alertTitle ?? "",
            isPresented: alertBinding
        ) {
            Button("Entendido", role: .cancel) {
                viewModel.clearAlert()
            }
        } message: {
            if let message = viewModel.alertMessage {
                Text(message)
            }
        }
    }

    private func handleCreateAccount() {
        guard let validatedName = viewModel.validate() else { return }
        var nextDraft = draft
        nextDraft.name = validatedName
        nextDraft.termsAccepted = true
        nextDraft.privacyAccepted = true

        // Persist the new user in the local mock auth store so they can
        // sign in afterwards. Field names mirror the future backend payload.
        do {
            try authStore.register(
                email: nextDraft.email,
                password: nextDraft.password,
                displayName: nextDraft.name
            )
        } catch MockAuthError.duplicateEmail {
            viewModel.alertTitle = "Correo en uso"
            viewModel.alertMessage = "Ya existe una cuenta registrada con este correo."
            return
        } catch {
            viewModel.alertTitle = "Ups, algo salió mal"
            viewModel.alertMessage = "No pudimos crear tu cuenta. Inténtalo de nuevo."
            return
        }

        // Hand-off to onboarding (artist picker → confirmation → Home).
        navigationPath.append(.artistPicker)
    }

    private func popOrDismiss() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.alertTitle != nil },
            set: { newValue in
                if !newValue { viewModel.clearAlert() }
            }
        )
    }
}

#Preview("RegisterNameContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []

        private var seed: RegisterDraft {
            var d = RegisterDraft()
            d.email = "test@rubytune.com"
            d.password = "Secret123"
            d.confirmPassword = "Secret123"
            d.birthDate = "2000-06-15"
            d.gender = "FEMENINO"
            return d
        }

        var body: some View {
            NavigationStack(path: $path) {
                RegisterNameContainer(
                    draft: seed,
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
