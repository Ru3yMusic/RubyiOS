// RegisterGenderContainer.swift
// RubyTune — Presentation / Features / Authentication / Register / Gender
//
// CONTAINER for step 4 of the register wizard.
//
// Responsibilities:
//   - Receives the partial `RegisterDraft` (email/password/birthDate set).
//   - Owns `RegisterGenderViewModel`.
//   - Wraps the presentational view in `RegisterScreenScaffold`.
//   - On Continue: validates, stores the selected option's raw value into
//     the draft and pushes step 5 (`.registerName`).
//   - Shows the validation error as a native `.alert(...)`.
//   - On Back: pops `navigationPath`.

import SwiftUI

struct RegisterGenderContainer: View {

    /// Draft accumulated so far.
    let draft: RegisterDraft

    @Binding var navigationPath: [AuthRoute]

    @State private var viewModel = RegisterGenderViewModel()

    var body: some View {
        RegisterScreenScaffold(
            currentStep: 4,
            onBack: { popOrDismiss() }
        ) {
            RegisterGenderView(
                options: GenderOption.allCases,
                selected: $viewModel.selected,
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
        guard let rawValue = viewModel.validate() else { return }
        var nextDraft = draft
        nextDraft.gender = rawValue
        navigationPath.append(.registerName(draft: nextDraft))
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

#Preview("RegisterGenderContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []

        private var seed: RegisterDraft {
            var d = RegisterDraft()
            d.email = "test@rubytune.com"
            d.password = "Secret123"
            d.confirmPassword = "Secret123"
            d.birthDate = "2000-06-15"
            return d
        }

        var body: some View {
            NavigationStack(path: $path) {
                RegisterGenderContainer(
                    draft: seed,
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
