// ArtistPickerContainer.swift
// RubyTune — Presentation / Features / Onboarding
//
// CONTAINER for the artist picker step of onboarding. Owns the VM and
// glues it to the purely presentational `ArtistPickerView`. On Continue
// it pushes `.onboardingComplete` carrying the chosen artist ids; on
// Back it pops the navigation path.

import SwiftUI

struct ArtistPickerContainer: View {

    // MARK: - Inputs

    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    @State private var viewModel = ArtistPickerViewModel()

    // MARK: - Body

    var body: some View {
        ArtistPickerView(
            artists: viewModel.artists,
            counterLabel: viewModel.counterLabel,
            canContinue: viewModel.canContinue,
            isSelected: viewModel.isSelected,
            onToggle: viewModel.toggle,
            onContinue: handleContinue,
            onBack: popOrDismiss
        )
    }

    // MARK: - Navigation

    private func handleContinue() {
        guard viewModel.canContinue else { return }
        let ids = viewModel.selectedArtistIdsSnapshot()
        navigationPath.append(.onboardingComplete(selectedArtistIds: ids))
    }

    private func popOrDismiss() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }
}

// MARK: - Preview

#Preview("ArtistPickerContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                ArtistPickerContainer(navigationPath: $path)
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
