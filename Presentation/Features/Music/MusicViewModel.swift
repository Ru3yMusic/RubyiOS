// MusicViewModel.swift
// RubyTune — Presentation / Features / Music
//
// ViewModel for the "Música" tab inside Home. Holds the four sections
// surfaced by `MusicView` and the song-options sheet target. Section
// data comes straight from `MockMusicCatalog`.
//
// Same shape as `HomeViewModel` so the two views feel consistent and
// the shared row/card components (`HomeListenNowRow`, `HomeAlbumCard`,
// `HomeArtistCard`) can be reused without adapters.

import SwiftUI

/// State + lookups for the Music tab of Home.
@Observable
final class MusicViewModel {

    // MARK: - Section data (mock-sourced)

    /// "Canciones populares" — every catalog song.
    let popularSongs: [MockSong] = MockMusicCatalog.songs

    /// "Álbumes destacados" — every catalog album.
    let featuredAlbums: [MockAlbum] = MockMusicCatalog.albums

    /// "Artistas" — every catalog artist.
    let artists: [MockArtist] = MockMusicCatalog.artists

    /// "Recomendado para ti" — a small shuffled subset of the catalog.
    /// Computed once at init so the order is stable while the screen
    /// is on-screen (no jitter on every redraw).
    let recommendedSongs: [MockSong]

    // MARK: - Sheet state

    /// Song currently shown by the options sheet, or `nil` when closed.
    var sheetSong: MockSong? = nil

    // MARK: - Init

    init() {
        self.recommendedSongs = Array(MockMusicCatalog.songs.shuffled().prefix(5))
    }

    // MARK: - Lookups

    /// Resolves the artist name for a given song; falls back to "—".
    func artistName(for song: MockSong) -> String {
        MockMusicCatalog.artist(id: song.artistId)?.name ?? "—"
    }

    /// Resolves the artist name for a given album; falls back to "—".
    func artistName(for album: MockAlbum) -> String {
        MockMusicCatalog.artist(id: album.artistId)?.name ?? "—"
    }

    /// First song belonging to an album — used as the representative
    /// track when the user taps the album's play overlay.
    func firstSong(forAlbumId albumId: String) -> MockSong? {
        MockMusicCatalog.songs.first { $0.albumId == albumId }
    }

    /// First song belonging to an artist — used as the representative
    /// track when the user taps the artist's play overlay.
    func firstSong(forArtistId artistId: String) -> MockSong? {
        MockMusicCatalog.songs.first { $0.artistId == artistId }
    }

    // MARK: - Sheet helpers

    func openSheet(for song: MockSong) {
        sheetSong = song
    }

    func closeSheet() {
        sheetSong = nil
    }
}
