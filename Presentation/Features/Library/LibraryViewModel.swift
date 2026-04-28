// LibraryViewModel.swift
// RubyTune — Presentation / Features / Library
//
// State for the Library tab. Holds the search query, the active filter
// chip, and the open / selected state for the two "add" modals.
// Filtering against `MockLibraryStore` is done lazily via helper
// methods so the container can pass everything HomeView-style as
// closures and the view stays purely declarative.

import SwiftUI

/// State + lookups for the Library tab.
@Observable
final class LibraryViewModel {

    // MARK: - Filter

    /// Filter chips shown above the content. Web has 4; iOS surfaces 2
    /// (per spec) — `.all` and `.playlists`.
    enum Filter: String, CaseIterable, Hashable {
        case all
        case playlists

        var title: String {
            switch self {
            case .all:       return "Todos"
            case .playlists: return "Playlists"
            }
        }
    }

    // MARK: - Top-level state

    /// Live search query applied to playlists, saved albums and
    /// followed artists. Case-insensitive. Empty string = no filter.
    var searchText: String = ""

    /// Active filter chip.
    var activeFilter: Filter = .all

    /// `true` when the "+ Crear" bottom sheet (Playlist / Tus me gusta) is open.
    var isCreateChooserOpen: Bool = false

    // MARK: - Modal: Agregar álbumes

    /// `true` when the "Explorar Álbumes" sheet is presented.
    var isAddAlbumsSheetOpen: Bool = false

    // MARK: - Modal: Agregar artistas

    /// `true` when the "Elige tus artistas" sheet is presented.
    var isAddArtistsSheetOpen: Bool = false

    // MARK: - Sheet: opciones de canción (3 puntos)

    /// Song currently shown by the options sheet, or `nil` when closed.
    var sheetSong: MockSong? = nil

    // MARK: - Filtering

    /// Filters `playlists` (newest first) by `searchText`.
    func filteredPlaylists(_ all: [MockPlaylist]) -> [MockPlaylist] {
        let sorted = all.sorted { $0.createdAt > $1.createdAt }
        return applySearch(sorted, key: { $0.name })
    }

    /// Filters the catalog albums saved by the user, by `searchText`.
    func filteredSavedAlbums(saved ids: Set<String>) -> [MockAlbum] {
        let saved = MockMusicCatalog.albums.filter { ids.contains($0.id) }
        return applySearch(saved) { album in
            "\(album.title) \(MockMusicCatalog.artist(id: album.artistId)?.name ?? "")"
        }
    }

    /// Filters the catalog artists followed by the user, by `searchText`.
    func filteredFollowedArtists(followed ids: Set<String>) -> [MockArtist] {
        let followed = MockMusicCatalog.artists.filter { ids.contains($0.id) }
        return applySearch(followed, key: { $0.name })
    }

    // MARK: - Lookups

    /// Resolves the artist name for a given album; falls back to "—".
    func artistName(for album: MockAlbum) -> String {
        MockMusicCatalog.artist(id: album.artistId)?.name ?? "—"
    }

    /// Resolves the artist name for a given song; falls back to "—".
    func artistName(for song: MockSong) -> String {
        MockMusicCatalog.artist(id: song.artistId)?.name ?? "—"
    }

    /// First song belonging to an album — used as the representative
    /// track when the user taps an album's play overlay.
    func firstSong(forAlbumId albumId: String) -> MockSong? {
        MockMusicCatalog.songs.first { $0.albumId == albumId }
    }

    /// First song belonging to an artist — used as the representative
    /// track when the user taps an artist's play overlay.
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

    // MARK: - Internals

    private func applySearch<T>(
        _ items: [T],
        key: (T) -> String
    ) -> [T] {
        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !term.isEmpty else { return items }
        return items.filter { key($0).lowercased().contains(term) }
    }
}
