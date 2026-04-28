// ArtistPickerViewModel.swift
// RubyTune — Presentation / Features / Onboarding
//
// ViewModel for the onboarding artist picker. Holds the list of artists
// shown to the user (sourced from `MockMusicCatalog` while the backend
// isn't wired) and tracks which ones are currently selected.
//
// Selection rules mirror the web's onboarding gate: the user must pick
// at least 3 artists before "Continuar" enables. With only 3 artists in
// the mock catalog, this means the user must select all three.

import SwiftUI

/// State + logic for the artist picker step of onboarding.
@Observable
final class ArtistPickerViewModel {

    // MARK: - Constants

    /// Minimum number of artists the user must pick before advancing.
    static let minSelection = 3

    // MARK: - Inputs (mock-sourced)

    /// All artists offered by the picker. Driven by `MockMusicCatalog`.
    let artists: [MockArtist] = MockMusicCatalog.artists

    // MARK: - State

    /// Set of artist ids currently selected.
    private(set) var selectedIds: Set<String> = []

    // MARK: - Derived

    /// Whether the user has selected enough artists to advance.
    var canContinue: Bool {
        selectedIds.count >= Self.minSelection
    }

    /// Live counter shown next to the heading (e.g. "0/3", "2/3", "3/3").
    var counterLabel: String {
        "\(selectedIds.count)/\(Self.minSelection)"
    }

    // MARK: - Intents

    /// Toggles selection for the given artist id.
    func toggle(_ artistId: String) {
        if selectedIds.contains(artistId) {
            selectedIds.remove(artistId)
        } else {
            selectedIds.insert(artistId)
        }
    }

    /// Whether the artist with the given id is currently selected.
    func isSelected(_ artistId: String) -> Bool {
        selectedIds.contains(artistId)
    }

    /// Stable, ordered snapshot of the current selection — handy when
    /// passing the result to the next route (`onboardingComplete`).
    func selectedArtistIdsSnapshot() -> [String] {
        artists.map(\.id).filter { selectedIds.contains($0) }
    }
}
