// SongDetailViewModel.swift
// RubyTune — Presentation / Features / Song
//
// State for the Song Detail screen. Holds only ephemeral UI state
// (per-song 3-dots sheet target, "Mostrar más / menos" lyrics flag).
// Catalog reads happen in the Container so the VM stays decoupled
// from `MockMusicCatalog`. Mirrors `AlbumDetailViewModel` /
// `ArtistDetailViewModel` so the four detail surfaces feel consistent.

import SwiftUI

/// State + helpers for `SongDetailContainer` / `SongDetailView`.
@Observable
final class SongDetailViewModel {

    // MARK: - Identity

    /// Catalog id of the song whose detail is being rendered. Set once
    /// at init; the Container re-creates the VM if the user pushes a
    /// different `.songDetail` from the same album song list.
    let songId: String

    // MARK: - Sheet state

    /// Drives the per-song 3-dots options sheet. `nil` keeps it closed.
    var sheetSong: MockSong? = nil

    // MARK: - Lyrics state

    /// `true` when the user has tapped "Mostrar más" and wants the full
    /// lyrics; `false` keeps the preview capped at `lyricsPreviewLimit`.
    var showFullLyrics: Bool = false

    /// Mirrors the web's `lyricsPreviewLimit = 8`. Lines beyond this are
    /// hidden until the user expands the section.
    let lyricsPreviewLimit = 8

    // MARK: - Init

    init(songId: String) {
        self.songId = songId
    }

    // MARK: - Sheet helpers

    func openSongSheet(for song: MockSong) {
        sheetSong = song
    }

    func closeSongSheet() {
        sheetSong = nil
    }

    func toggleLyrics() {
        showFullLyrics.toggle()
    }

    // MARK: - Lookups

    /// Resolves the artist name for a song; falls back to "Artista".
    func artistName(for song: MockSong) -> String {
        MockMusicCatalog.artist(id: song.artistId)?.name ?? "Artista"
    }

    /// Pretty `m:ss` representation of a song's duration.
    func durationLabel(for song: MockSong) -> String {
        let m = song.durationSeconds / 60
        let s = song.durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    /// Thousands-separated string for `playCount`. Returns nil when the
    /// catalog hasn't seeded the field for this song.
    func playCountLabel(for song: MockSong) -> String? {
        guard let count = song.playCount else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: count))
    }

    // MARK: - Lyrics helpers

    /// Splits raw lyrics by newlines, trims, and drops empty lines.
    /// Mirrors the web's `normalizedLyricsLines` so behavior is
    /// identical between platforms.
    func normalizedLyricsLines(for song: MockSong?) -> [String] {
        guard let raw = song?.lyrics, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return []
        }
        return raw
            .replacingOccurrences(of: "\r", with: "")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// True when the song has any non-empty lyrics line.
    func hasLyrics(for song: MockSong?) -> Bool {
        !normalizedLyricsLines(for: song).isEmpty
    }

    /// True when the song has more than `lyricsPreviewLimit` lines and
    /// therefore needs the toggle button.
    func hasLongLyrics(for song: MockSong?) -> Bool {
        normalizedLyricsLines(for: song).count > lyricsPreviewLimit
    }

    /// All lines if `showFullLyrics` is on, otherwise the first
    /// `lyricsPreviewLimit`.
    func visibleLyricsLines(for song: MockSong?) -> [String] {
        let lines = normalizedLyricsLines(for: song)
        if showFullLyrics { return lines }
        return Array(lines.prefix(lyricsPreviewLimit))
    }
}
