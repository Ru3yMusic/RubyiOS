// SignInContainer.swift
// RubyTune — Presentation / Features / Authentication / SignIn
//
// CONTAINER for the email + password sign-in screen.
//
// Responsibilities:
//   - Owns `SignInViewModel`.
//   - Wires the view callbacks: back, submit, "Crear cuenta", forgot pwd.
//   - Maps a successful sign-in to a `PlayerSeed` and pushes `.home` directly
//     (NO ArtistPicker, NO OnboardingComplete — that path is exclusive to
//     fresh registrations).
//   - Renders the alert driven by the VM.
//
// The VM does NOT know about navigation; it only exposes `signedInUser`
// and alert state.

import SwiftUI

struct SignInContainer: View {

    // MARK: - Navigation

    @Binding var navigationPath: [AuthRoute]

    // MARK: - State

    @State private var viewModel = SignInViewModel()

    // MARK: - Body

    var body: some View {
        SignInView(
            email: $viewModel.email,
            password: $viewModel.password,
            onBackTap: handleBack,
            onForgotPasswordTap: handleForgotPassword,
            onSubmitTap: handleSubmit,
            onCreateAccountTap: handleCreateAccount
        )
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
        .onChange(of: viewModel.signedInUser?.id) { _, newId in
            guard newId != nil, let user = viewModel.signedInUser else { return }
            goHome(for: user)
            viewModel.consumeSignInSuccess()
        }
    }

    // MARK: - Actions

    private func handleBack() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }

    private func handleSubmit() {
        viewModel.submit()
    }

    private func handleCreateAccount() {
        navigationPath.append(.registerEmail)
    }

    private func handleForgotPassword() {
        // TODO: Wire password recovery once the backend supports it.
    }

    // MARK: - Navigation helpers

    /// Builds a `PlayerSeed` for Home and pushes it. Picks a random song
    /// from the user's favorite artists when available, otherwise falls
    /// back to the first song in the catalog so Home always has data.
    private func goHome(for user: MockAuthUser) {
        let seed: PlayerSeed
        if let song = MockMusicCatalog.randomSong(amongArtistIds: user.favoriteArtistIds) {
            seed = PlayerSeed(songId: song.id, shouldPlay: false)
        } else if let fallback = MockMusicCatalog.songs.first {
            seed = PlayerSeed(songId: fallback.id, shouldPlay: false)
        } else {
            return
        }
        navigationPath.append(.home(playerSeed: seed))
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

// MARK: - Preview

#Preview("SignInContainer — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                SignInContainer(navigationPath: $path)
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
