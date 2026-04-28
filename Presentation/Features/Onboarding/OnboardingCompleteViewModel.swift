// OnboardingCompleteViewModel.swift
// RubyTune — Presentation / Features / Onboarding
//
// ViewModel for the onboarding confirmation screen ("¡Listo!"). Holds the
// list of artist ids the user picked in `ArtistPicker` and knows how to
// turn that into a `PlayerSeed` for the Home placeholder by sampling a
// random song from `MockMusicCatalog`.
//
// This screen has no inputs — only two terminal actions:
//   - "Escuchar ahora"  → builds a seed with `shouldPlay = true`
//   - "Ahora no"        → builds a seed with `shouldPlay = false`

import SwiftUI

/// Minimal ViewModel backing the onboarding confirmation screen.
@Observable
final class OnboardingCompleteViewModel {

    /// Artists chosen during onboarding (typically 3+).
    let selectedArtistIds: [String]

    init(selectedArtistIds: [String]) {
        self.selectedArtistIds = selectedArtistIds
    }

    /// Builds the hand-off payload for Home by picking a random song among
    /// the chosen artists, falling back to the first song in the catalog
    /// so navigation never dead-ends. Returns `nil` only if the catalog
    /// itself is empty (which would be a code-level bug, not a user state).
    func makePlayerSeed(shouldPlay: Bool) -> PlayerSeed? {
        let song = MockMusicCatalog.randomSong(amongArtistIds: selectedArtistIds)
            ?? MockMusicCatalog.songs.first
        guard let song else { return nil }
        return PlayerSeed(songId: song.id, shouldPlay: shouldPlay)
    }
}
