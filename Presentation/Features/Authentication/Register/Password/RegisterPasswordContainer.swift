// RegisterPasswordContainer.swift
// RubyTune — Presentation / Features / Authentication / Register / Password
//
// CONTAINER for step 2 of the register wizard.
//
// Responsibilities:
//   - Receives the partial `RegisterDraft` from step 1 (email already set).
//   - Owns `RegisterPasswordViewModel`.
//   - Wraps the presentational view in `RegisterScreenScaffold`.
//   - On Continue: validates, fills the draft's password fields and pushes
//     step 3 (`.registerBirthdate`).
//   - Shows the validation error as a native `.alert(...)`.
//   - On Back: pops `navigationPath`.

import SwiftUI

struct RegisterPasswordContainer: View {

    /// Draft accumulated so far (email is set; password/confirm are blank
    /// until this step succeeds).
    let draft: RegisterDraft

    @Binding var navigationPath: [AuthRoute]

    @State private var viewModel = RegisterPasswordViewModel()

    var body: some View {
        RegisterScreenScaffold(
            currentStep: 2,
            onBack: { popOrDismiss() }
        ) {
            RegisterPasswordView(
                password: $viewModel.password,
                confirmPassword: $viewModel.confirmPassword,
                onContinueTap: handleContinue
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

    private func handleContinue() {
        guard viewModel.validate() else { return }
        var nextDraft = draft
        nextDraft.password = viewModel.password
        nextDraft.confirmPassword = viewModel.confirmPassword
        navigationPath.append(.registerBirthdate(draft: nextDraft))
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

#Preview("RegisterPasswordContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []

        private var seed: RegisterDraft {
            var d = RegisterDraft()
            d.email = "test@rubytune.com"
            return d
        }

        var body: some View {
            NavigationStack(path: $path) {
                RegisterPasswordContainer(
                    draft: seed,
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
