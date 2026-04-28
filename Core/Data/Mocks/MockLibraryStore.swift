// MockLibraryStore.swift
// RubyTune — Core / Data / Mocks
//
// Per-user mock library:
//   - "Tus me gusta"   — `likedSongIds`            (single source of truth for likes)
//   - Artistas seguidos — `followedArtistIds`      (single source for follow / "Agregar artistas")
//   - Álbumes guardados — `savedAlbumIds`          (Library only)
//   - Playlists         — `playlists`              (created via the "+ Crear" CTA)
//
// Backed by `UserDefaults` with keys namespaced by user id so signing
// out and signing in as someone else doesn't bleed state. Falls back
// to the `"guest"` namespace when there is no current session, so
// previews and the brief moment between sign-out and sign-in still work.
//
// Singleton + `@Observable` so SwiftUI views re-render the moment a
// like/follow/save/playlist mutation lands. `switchUser(userId:)` is
// called by the main coordinator on appear and on sign-out.

import Foundation
import Observation

/// Visibility flag used by `MockPlaylist`.
enum MockPlaylistVisibility: String, Codable, Equatable {
    case `public`  = "PUBLIC"
    case `private` = "PRIVATE"

    /// User-facing label shown in the Playlist Detail meta row.
    var displayLabel: String {
        switch self {
        case .public:  return "Pública"
        case .private: return "Privada"
        }
    }
}

/// Local persistence record for a user-created playlist. Field names
/// (`id`, `name`, `songIds`, `createdAt`, `updatedAt`, `visibility`,
/// `coverUrl`, `description`) mirror the future backend schema so the
/// eventual API swap is a direct rename.
///
/// Custom `init(from decoder:)` keeps already-persisted playlists from
/// older builds loadable: every new field falls back to a default when
/// the JSON on disk doesn't have it.
struct MockPlaylist: Codable, Equatable, Identifiable {
    let id: String
    var name: String
    var songIds: [String]
    let createdAt: Date
    var updatedAt: Date
    var visibility: MockPlaylistVisibility
    var coverUrl: String?
    var description: String?

    init(
        id: String = UUID().uuidString,
        name: String,
        songIds: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        visibility: MockPlaylistVisibility = .public,
        coverUrl: String? = nil,
        description: String? = nil
    ) {
        self.id = id
        self.name = name
        self.songIds = songIds
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.visibility = visibility
        self.coverUrl = coverUrl
        self.description = description
    }

    enum CodingKeys: String, CodingKey {
        case id, name, songIds, createdAt, updatedAt, visibility, coverUrl, description
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.songIds = (try? c.decode([String].self, forKey: .songIds)) ?? []
        let created = (try? c.decode(Date.self, forKey: .createdAt)) ?? Date()
        self.createdAt = created
        self.updatedAt = (try? c.decode(Date.self, forKey: .updatedAt)) ?? created
        self.visibility = (try? c.decode(MockPlaylistVisibility.self, forKey: .visibility)) ?? .public
        self.coverUrl = try? c.decode(String.self, forKey: .coverUrl)
        self.description = try? c.decode(String.self, forKey: .description)
    }
}

/// App-wide store for the current user's library (likes, follows,
/// saved albums, custom playlists). Single source of truth — the mini
/// player, Home, Music and Library all read from here.
///
/// All callers come from SwiftUI view bodies, so the type stays
/// thread-safe without an explicit `@MainActor` annotation.
@Observable
final class MockLibraryStore {

    /// Shared singleton consumed by every surface that displays/likes.
    static let shared = MockLibraryStore()

    // MARK: - Observable state

    /// Songs the active user has marked as liked.
    private(set) var likedSongIds: Set<String> = []

    /// Artists the active user has chosen to follow. Reused as the
    /// "saved artists" set for the Library — see header comment.
    private(set) var followedArtistIds: Set<String> = []

    /// Albums the active user has added to the library.
    private(set) var savedAlbumIds: Set<String> = []

    /// User-created playlists. Newest-last in storage order; UI sorts
    /// by `createdAt` desc when rendering.
    private(set) var playlists: [MockPlaylist] = []

    // MARK: - Private

    private let defaults: UserDefaults

    /// The user id whose data is currently loaded. `"guest"` between
    /// sessions — keeps unauthenticated taps working without crashing.
    private var userId: String

    private var likedKey:        String { "ruby_liked_song_ids_\(userId)" }
    private var followedKey:     String { "ruby_followed_artist_ids_\(userId)" }
    private var savedAlbumsKey:  String { "ruby_saved_album_ids_\(userId)" }
    private var playlistsKey:    String { "ruby_playlists_\(userId)" }

    // MARK: - Init

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.userId = MockAuthStore.shared.currentUser?.id ?? "guest"
        reload()
    }

    // MARK: - User namespace

    /// Switches the active user namespace and reloads everything. Pass
    /// `nil` to fall back to `"guest"` (e.g. on sign-out).
    func switchUser(userId: String?) {
        self.userId = userId ?? "guest"
        reload()
    }

    // MARK: - Likes

    /// `true` when `songId` is in the active user's liked set.
    func isLiked(songId: String) -> Bool {
        likedSongIds.contains(songId)
    }

    /// Toggles `songId` in the active user's liked set and persists.
    func toggleLike(songId: String) {
        if likedSongIds.contains(songId) {
            likedSongIds.remove(songId)
        } else {
            likedSongIds.insert(songId)
        }
        defaults.set(Array(likedSongIds), forKey: likedKey)
    }

    // MARK: - Follows

    /// `true` when `artistId` is in the active user's followed set.
    func isFollowing(artistId: String) -> Bool {
        followedArtistIds.contains(artistId)
    }

    /// Toggles `artistId` in the active user's followed set and persists.
    func toggleFollow(artistId: String) {
        if followedArtistIds.contains(artistId) {
            followedArtistIds.remove(artistId)
        } else {
            followedArtistIds.insert(artistId)
        }
        defaults.set(Array(followedArtistIds), forKey: followedKey)
    }

    /// Replaces the followed set with `ids`. Used by the bulk "Elige
    /// tus artistas" modal so a single confirmation lands the whole
    /// selection without dozens of individual toggles.
    func setFollowedArtists(_ ids: Set<String>) {
        followedArtistIds = ids
        defaults.set(Array(ids), forKey: followedKey)
    }

    // MARK: - Saved albums

    /// `true` when `albumId` is in the active user's saved set.
    func isAlbumSaved(albumId: String) -> Bool {
        savedAlbumIds.contains(albumId)
    }

    /// Toggles `albumId` in the active user's saved set and persists.
    func toggleSavedAlbum(albumId: String) {
        if savedAlbumIds.contains(albumId) {
            savedAlbumIds.remove(albumId)
        } else {
            savedAlbumIds.insert(albumId)
        }
        defaults.set(Array(savedAlbumIds), forKey: savedAlbumsKey)
    }

    /// Replaces the saved-albums set with `ids`. Used by the bulk
    /// "Explorar Álbumes" modal.
    func setSavedAlbums(_ ids: Set<String>) {
        savedAlbumIds = ids
        defaults.set(Array(ids), forKey: savedAlbumsKey)
    }

    // MARK: - Playlists

    /// Returns the playlist with the given id, if present.
    func playlist(id: String) -> MockPlaylist? {
        playlists.first { $0.id == id }
    }

    /// Appends a new playlist to the active user's list. Returns the
    /// created playlist so callers can navigate to it if they want.
    @discardableResult
    func addPlaylist(name: String) -> MockPlaylist {
        let playlist = MockPlaylist(name: name)
        playlists.append(playlist)
        savePlaylists()
        return playlist
    }

    /// Renames an existing playlist. No-op when `id` is unknown.
    func renamePlaylist(id: String, to newName: String) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[index].name = newName
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    /// Updates the playlist `name` and `description` in one mutation.
    /// Used by the "Editar portada" sheet so the toast/feedback fires
    /// once instead of twice. No-op when `id` is unknown.
    func setPlaylistIdentity(id: String, name: String, description: String?) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[index].name = name
        playlists[index].description = description?.isEmpty == true ? nil : description
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    /// Updates only the playlist's cover URL. Pass `nil` to clear it.
    func setPlaylistCoverUrl(id: String, to coverUrl: String?) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[index].coverUrl = (coverUrl?.isEmpty == true) ? nil : coverUrl
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    /// Flips the playlist's visibility between `.public` and `.private`.
    func togglePlaylistVisibility(id: String) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[index].visibility = (playlists[index].visibility == .public) ? .private : .public
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    /// Removes a playlist by id. No-op when `id` is unknown.
    func deletePlaylist(id: String) {
        playlists.removeAll { $0.id == id }
        savePlaylists()
    }

    /// Adds `songId` to the playlist's `songIds`. No-op when the
    /// playlist doesn't exist or already contains the song.
    func addSong(songId: String, toPlaylistId playlistId: String) {
        guard let index = playlists.firstIndex(where: { $0.id == playlistId }) else { return }
        guard !playlists[index].songIds.contains(songId) else { return }
        playlists[index].songIds.append(songId)
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    /// Removes `songId` from the playlist's `songIds`. No-op when the
    /// playlist doesn't exist or doesn't contain the song.
    func removeSong(songId: String, fromPlaylistId playlistId: String) {
        guard let index = playlists.firstIndex(where: { $0.id == playlistId }) else { return }
        guard playlists[index].songIds.contains(songId) else { return }
        playlists[index].songIds.removeAll { $0 == songId }
        playlists[index].updatedAt = Date()
        savePlaylists()
    }

    // MARK: - Helpers

    private func reload() {
        likedSongIds      = Set(defaults.stringArray(forKey: likedKey) ?? [])
        followedArtistIds = Set(defaults.stringArray(forKey: followedKey) ?? [])
        savedAlbumIds     = Set(defaults.stringArray(forKey: savedAlbumsKey) ?? [])
        playlists         = loadPlaylists()
    }

    private func loadPlaylists() -> [MockPlaylist] {
        guard let data = defaults.data(forKey: playlistsKey) else { return [] }
        return (try? JSONDecoder().decode([MockPlaylist].self, from: data)) ?? []
    }

    private func savePlaylists() {
        guard let data = try? JSONEncoder().encode(playlists) else { return }
        defaults.set(data, forKey: playlistsKey)
    }
}
