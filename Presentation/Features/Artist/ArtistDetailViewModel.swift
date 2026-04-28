// ArtistDetailViewModel.swift
// RubyTune — Presentation / Features / Artist
//
// State for the Artist Detail screen. The VM holds ephemeral UI state
// only — the per-song 3-dots sheet target. All catalog reads happen in
// the Container so the VM stays decoupled from `MockMusicCatalog`.
//
// Mirrors the pattern used by `PlaylistDetailViewModel` and
// `MusicViewModel` so all "feed-style" surfaces feel consistent.

import SwiftUI

/// State + helpers for `ArtistDetailContainer` / `ArtistDetailView`.
@Observable
final class ArtistDetailViewModel {

    // MARK: - Identity

    /// Catalog id of the artist whose detail is being rendered. Set
    /// once at init.
    let artistId: String

    // MARK: - Sheet state

    /// Song currently shown by the per-song 3-dots options sheet.
    var sheetSong: MockSong? = nil

    // MARK: - Init

    init(artistId: String) {
        self.artistId = artistId
    }

    // MARK: - Sheet helpers

    func openSongSheet(for song: MockSong) {
        sheetSong = song
    }

    func closeSongSheet() {
        sheetSong = nil
    }

    // MARK: - Helpers

    /// Resolves the artist name for a song; falls back to "—".
    func artistName(for song: MockSong) -> String {
        MockMusicCatalog.artist(id: song.artistId)?.name ?? "—"
    }

    /// Pretty `m:ss` representation of a song's duration.
    func durationLabel(for song: MockSong) -> String {
        let m = song.durationSeconds / 60
        let s = song.durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
