// PlaylistDetailViewModel.swift
// RubyTune — Presentation / Features / Playlist
//
// State for the Playlist Detail screen, which renders both:
//   - User-created playlists (`.custom(id:)`)
//   - The synthesized "Tus me gusta" playlist (`.likedSongs`)
//
// The VM holds ephemeral UI state only — sheet flags, the edit form,
// add-songs selection, recommendations, song-options sheet target.
// Reads against `MockLibraryStore` happen in the Container so this VM
// stays decoupled from the store reference.

import SwiftUI

/// State + helpers for `PlaylistDetailContainer` / `PlaylistDetailView`.
@Observable
final class PlaylistDetailViewModel {

    // MARK: - Identity

    /// What the screen is rendering. Set once at init.
    let kind: PlaylistDetailKind

    // MARK: - Sheets / overlays

    /// "More options" bottom sheet (3-dots on the hero).
    var isMoreSheetOpen: Bool = false

    /// "Editar portada" sheet (name + description).
    var isEditSheetOpen: Bool = false

    /// "Agregar a playlist" sheet (suggestions / liked tabs).
    var isAddSongsSheetOpen: Bool = false

    /// Confirmation alert before deleting the playlist.
    var isDeleteConfirmOpen: Bool = false

    /// Song currently shown by the per-song 3-dots options sheet.
    var sheetSong: MockSong? = nil

    // MARK: - Edit form (seeded from the current playlist on open)

    var editName: String = ""
    var editDescription: String = ""

    // MARK: - Add-songs sheet state

    /// Tabs offered by the add-songs sheet.
    enum AddSongsTab: Hashable {
        case suggestions
        case liked

        var title: String {
            switch self {
            case .suggestions: return "Sugerencias"
            case .liked:       return "Tus me gusta"
            }
        }
    }

    var addSongsSearchText: String = ""
    var addSongsActiveTab: AddSongsTab = .suggestions
    var addSongsSelected: Set<String> = []

    // MARK: - Recommendations

    /// Songs surfaced under the "Te recomendamos…" section. Reshuffled
    /// on demand via `reloadRecommendations(excluding:)`.
    private(set) var recommendedSongs: [MockSong] = []

    // MARK: - Init

    init(kind: PlaylistDetailKind) {
        self.kind = kind
    }

    // MARK: - Recommendations

    /// Refills `recommendedSongs` with up to 5 catalog songs that are
    /// not already in `excludingSongIds` (the playlist's content).
    func reloadRecommendations(excluding excludeIds: Set<String>) {
        let pool = MockMusicCatalog.songs.filter { !excludeIds.contains($0.id) }
        recommendedSongs = Array(pool.shuffled().prefix(5))
    }

    // MARK: - Edit form lifecycle

    /// Seeds the edit form with the current name/description and opens
    /// the "Editar portada" sheet.
    func openEditSheet(seedingName name: String, description: String?) {
        editName = name
        editDescription = description ?? ""
        isEditSheetOpen = true
    }

    func closeEditSheet() {
        isEditSheetOpen = false
    }

    // MARK: - Add-songs lifecycle

    /// Opens the add-songs sheet on the Sugerencias tab with no
    /// pre-selection.
    func openAddSongsSheet() {
        addSongsSearchText = ""
        addSongsActiveTab = .suggestions
        addSongsSelected = []
        isAddSongsSheetOpen = true
    }

    func closeAddSongsSheet() {
        isAddSongsSheetOpen = false
    }

    // MARK: - Per-song 3-dots sheet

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

    /// Resolves the album title for a song; falls back to "—".
    func albumTitle(for song: MockSong) -> String {
        MockMusicCatalog.albums.first(where: { $0.id == song.albumId })?.title ?? "—"
    }

    /// Pretty `mm:ss` representation of a song's duration.
    func durationLabel(for song: MockSong) -> String {
        let m = song.durationSeconds / 60
        let s = song.durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    /// Pretty `Hh Mm` representation of a list's total duration.
    func totalDurationLabel(for songs: [MockSong]) -> String {
        let total = songs.reduce(0) { $0 + $1.durationSeconds }
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours > 0 {
            return "\(hours) h \(minutes) min"
        }
        let seconds = total % 60
        if minutes > 0 {
            return "\(minutes) min \(seconds) s"
        }
        return "\(seconds) s"
    }
}
