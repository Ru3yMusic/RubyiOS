// AlbumDetailViewModel.swift
// RubyTune — Presentation / Features / Album
//
// State for the Album Detail screen. Holds only the ephemeral UI state
// (per-song 3-dots sheet target). Catalog reads happen in the Container
// so the VM stays decoupled from `MockMusicCatalog`. Mirrors
// `ArtistDetailViewModel` and `PlaylistDetailViewModel` so the three
// detail surfaces feel consistent.

import SwiftUI

/// State + helpers for `AlbumDetailContainer` / `AlbumDetailView`.
@Observable
final class AlbumDetailViewModel {

    // MARK: - Identity

    /// Catalog id of the album whose detail is being rendered. Set once
    /// at init; the Container re-creates the VM when the user pushes a
    /// different `.albumDetail` from "Más de [artista]".
    let albumId: String

    // MARK: - Sheet state

    /// Song currently shown by the per-song 3-dots options sheet.
    var sheetSong: MockSong? = nil

    // MARK: - Init

    init(albumId: String) {
        self.albumId = albumId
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

    /// Total duration of the given song list as `"X min Y s"` to match
    /// the web's `albumMetaLabel`.
    func totalDurationLabel(for songs: [MockSong]) -> String {
        let total = songs.reduce(0) { $0 + $1.durationSeconds }
        let minutes = total / 60
        let seconds = total % 60
        return "\(minutes) min \(seconds) s"
    }
}
