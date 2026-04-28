// OnboardingCompleteContainer.swift
// RubyTune — Presentation / Features / Onboarding
//
// CONTAINER for the onboarding confirmation step. Wires the confirmation
// view to its VM and the navigation stack:
//   - On `onAppear` persists onboarding completion through `MockOnboardingStore`.
//   - On either CTA builds a `PlayerSeed` (with the appropriate `shouldPlay`)
//     and pushes `.home` onto the navigation path.
//
// Hides the system navigation bar so this reads as the wizard's terminal
// confirmation rather than a regular pushed screen with a chevron.

import SwiftUI

struct OnboardingCompleteContainer: View {

    // MARK: - Inputs

    let selectedArtistIds: [String]

    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    @State private var viewModel: OnboardingCompleteViewModel

    private let store = MockOnboardingStore()

    private let authStore = MockAuthStore.shared

    // MARK: - Init

    init(selectedArtistIds: [String], navigationPath: Binding<[AuthRoute]>) {
        self.selectedArtistIds = selectedArtistIds
        self._navigationPath = navigationPath
        self._viewModel = State(
            initialValue: OnboardingCompleteViewModel(selectedArtistIds: selectedArtistIds)
        )
    }

    // MARK: - Body

    var body: some View {
        OnboardingCompleteView(
            onListenNow: { goHome(shouldPlay: true) },
            onLater: { goHome(shouldPlay: false) }
        )
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            store.markCompleted(artistIds: selectedArtistIds)
            authStore.markOnboardingCompleted(favoriteArtistIds: selectedArtistIds)
        }
    }

    // MARK: - Navigation

    private func goHome(shouldPlay: Bool) {
        guard let seed = viewModel.makePlayerSeed(shouldPlay: shouldPlay) else { return }
        navigationPath.append(.home(playerSeed: seed))
    }
}

// MARK: - Preview

#Preview("OnboardingCompleteContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                OnboardingCompleteContainer(
                    selectedArtistIds: ["2pac", "joji", "cigarettes-after-sex"],
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
