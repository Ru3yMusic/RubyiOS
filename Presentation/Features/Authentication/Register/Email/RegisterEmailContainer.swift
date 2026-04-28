// RegisterEmailContainer.swift
// RubyTune — Presentation / Features / Authentication / Register / Email
//
// CONTAINER for step 1 of the register wizard.
//
// Responsibilities:
//   - Owns `RegisterEmailViewModel`
//   - Wraps the presentational view in `RegisterScreenScaffold`
//   - On Continue: builds an initial `RegisterDraft` with the email and
//     pushes `.registerPassword(draft:)`
//   - Shows the validation error as a native `.alert(...)`
//   - On Back: pops `navigationPath`

import SwiftUI

struct RegisterEmailContainer: View {

    @Binding var navigationPath: [AuthRoute]

    @State private var viewModel = RegisterEmailViewModel()

    var body: some View {
        RegisterScreenScaffold(
            currentStep: 1,
            onBack: { popOrDismiss() }
        ) {
            RegisterEmailView(
                email: $viewModel.email,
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
        guard let validEmail = viewModel.validate() else { return }
        var draft = RegisterDraft()
        draft.email = validEmail
        navigationPath.append(.registerPassword(draft: draft))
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

#Preview("RegisterEmailContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                RegisterEmailContainer(navigationPath: $path)
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
