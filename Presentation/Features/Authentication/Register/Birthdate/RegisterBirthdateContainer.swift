// RegisterBirthdateContainer.swift
// RubyTune — Presentation / Features / Authentication / Register / Birthdate
//
// CONTAINER for step 3 of the register wizard.
//
// Responsibilities:
//   - Receives the partial `RegisterDraft` (email + password already set).
//   - Owns `RegisterBirthdateViewModel`.
//   - Wraps the presentational view in `RegisterScreenScaffold`.
//   - On Continue: validates, stores ISO `YYYY-MM-DD` into the draft and
//     pushes step 4 (`.registerGender`).
//   - Shows the validation error as a native `.alert(...)`.
//   - On Back: pops `navigationPath`.

import SwiftUI

struct RegisterBirthdateContainer: View {

    /// Draft accumulated so far.
    let draft: RegisterDraft

    @Binding var navigationPath: [AuthRoute]

    @State private var viewModel = RegisterBirthdateViewModel()

    var body: some View {
        RegisterScreenScaffold(
            currentStep: 3,
            onBack: { popOrDismiss() }
        ) {
            RegisterBirthdateView(
                selectedDay: $viewModel.selectedDay,
                selectedMonthIndex: $viewModel.selectedMonthIndex,
                selectedYear: $viewModel.selectedYear,
                dayRange: viewModel.dayRange,
                yearRange: viewModel.yearRange,
                monthShortNames: viewModel.monthShortNames,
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
        guard let isoDate = viewModel.validate() else { return }
        var nextDraft = draft
        nextDraft.birthDate = isoDate
        navigationPath.append(.registerGender(draft: nextDraft))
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

#Preview("RegisterBirthdateContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []

        private var seed: RegisterDraft {
            var d = RegisterDraft()
            d.email = "test@rubytune.com"
            d.password = "Secret123"
            d.confirmPassword = "Secret123"
            return d
        }

        var body: some View {
            NavigationStack(path: $path) {
                RegisterBirthdateContainer(
                    draft: seed,
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
