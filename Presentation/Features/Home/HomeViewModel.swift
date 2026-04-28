// HomeViewModel.swift
// RubyTune — Presentation / Features / Home
//
// ViewModel for the real Home feed. Owns the upper-tab selection
// (Todas / Música) and the song-options sheet target. Section data
// comes straight from `MockMusicCatalog` for now — the future API
// layer will swap these reads without any view-side change.
//
// The ViewModel does NOT touch the audio player or the library store
// directly; the Container does, so this VM stays pure and previewable.

import SwiftUI

/// State + lookups for the Home screen.
@Observable
final class HomeViewModel {

    // MARK: - Inputs

    /// The seed received from sign-in / onboarding. Container loads it
    /// into `AudioPlayerService` on appear; the VM only keeps it for
    /// reference / debugging.
    let initialPlayerSeed: PlayerSeed

    // MARK: - Tab selection

    /// Currently active upper tab. Defaults to "Todas".
    var selectedTopTab: HomeTopTab = .all

    // MARK: - Sheet state

    /// Song currently shown by the options sheet, or `nil` when closed.
    var sheetSong: MockSong? = nil

    // MARK: - Section data (mock-sourced)

    /// "Escuchar ahora" — every catalog song, in catalog order.
    let listenNowSongs: [MockSong] = MockMusicCatalog.songs

    /// "Álbumes para Ti" — every catalog album.
    let albumsForYou: [MockAlbum] = MockMusicCatalog.albums

    /// "Artistas recomendados" — every catalog artist.
    let recommendedArtists: [MockArtist] = MockMusicCatalog.artists

    // MARK: - Init

    init(initialPlayerSeed: PlayerSeed) {
        self.initialPlayerSeed = initialPlayerSeed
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

    /// Returns the first song belonging to the album, used as the
    /// representative track when the user taps an album's play button.
    func firstSong(forAlbumId albumId: String) -> MockSong? {
        MockMusicCatalog.songs.first { $0.albumId == albumId }
    }

    /// Returns the first song belonging to the artist, used as the
    /// representative track when the user taps an artist's play button.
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
