// LibraryRoute.swift
// RubyTune — Presentation / Features / Library
//
// Typed routes for the Library tab's internal `NavigationStack`. Lives
// inside `LibraryContainer` so pushing a Playlist Detail keeps the
// bottom mini player + tab bar visible (those are owned by
// `MainCoordinator`, sibling of the tab content).

import Foundation

/// Destinations reachable from the Library / Profile / Artist / Album
/// navigation stacks. Shared so the same `PlaylistDetailContainer`,
/// `ArtistDetailContainer`, `AlbumDetailContainer` and
/// `SongDetailContainer` slot into any parent without duplicating route
/// enums per feature.
enum LibraryRoute: Hashable {
    /// Navigates to a Playlist Detail screen — either a custom playlist
    /// owned by the user, or the system "Tus me gusta" playlist.
    case playlistDetail(PlaylistDetailKind)

    /// Navigates to an Artist Detail screen for the given catalog id.
    case artistDetail(id: String)

    /// Navigates to an Album Detail screen for the given catalog id.
    case albumDetail(id: String)

    /// Navigates to a Song Detail screen for the given catalog id.
    case songDetail(id: String)
}

/// Whether the Playlist Detail is rendering a user-created playlist
/// (`custom`) or the synthesized "Tus me gusta" view that reads
/// `MockLibraryStore.likedSongIds` directly.
enum PlaylistDetailKind: Hashable {
    case likedSongs
    case custom(id: String)
}
