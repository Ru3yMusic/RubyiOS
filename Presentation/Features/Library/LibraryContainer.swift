// LibraryContainer.swift
// RubyTune — Presentation / Features / Library
//
// CONTAINER for the Library tab. Owns `LibraryViewModel`, reads/writes
// the shared `AudioPlayerService` and `MockLibraryStore`, hosts the
// two add-sheets ("Explorar Álbumes" / "Elige tus artistas"), the
// "+ Crear" chooser sheet, and an internal `NavigationStack` for
// pushing Playlist Detail.
//
// The internal nav stack is a *sibling* of `MainCoordinator`'s mini
// player + tab bar, so pushing detail screens never hides the chrome.
// `bottomInset` is propagated unchanged so feeds keep their bottom
// padding when the user is one or more pushes deep.

import SwiftUI

/// Container that wires `LibraryViewModel`, the audio player and the
/// library store to the stateless `LibraryView`, and owns the
/// per-tab navigation path.
struct LibraryContainer: View {

    // MARK: - Inputs from MainCoordinator

    let audio: AudioPlayerService
    let library: MockLibraryStore
    let onAvatarTap: () -> Void
    let bottomInset: CGFloat

    // MARK: - State

    @State private var viewModel = LibraryViewModel()

    /// Internal navigation path for the Library tab. Drives Playlist
    /// Detail pushes without touching `AuthCoordinator`'s outer stack.
    @State private var libraryPath: [LibraryRoute] = []

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $libraryPath) {
            libraryRoot
                .navigationDestination(for: LibraryRoute.self) { route in
                    switch route {
                    case .playlistDetail(let kind):
                        PlaylistDetailContainer(
                            kind: kind,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $libraryPath
                        )
                    case .artistDetail(let id):
                        ArtistDetailContainer(
                            artistId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $libraryPath
                        )
                    case .albumDetail(let id):
                        AlbumDetailContainer(
                            albumId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $libraryPath
                        )
                    case .songDetail(let id):
                        SongDetailContainer(
                            songId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $libraryPath
                        )
                    }
                }
        }
    }

    // MARK: - Library root

    private var libraryRoot: some View {
        // Pin observation of the stores: closures inside subviews read
        // them lazily, so this container needs to "see" them directly
        // to re-render on changes.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.followedArtistIds
        let _ = library.savedAlbumIds
        let _ = library.playlists

        return LibraryView(
            avatarUrl: MockAuthStore.shared.currentUser?.resolvedProfilePhotoUrl,
            onAvatarTap: onAvatarTap,
            onCreateMenuTap: { viewModel.isCreateChooserOpen = true },
            searchText: Binding(
                get: { viewModel.searchText },
                set: { viewModel.searchText = $0 }
            ),
            activeFilter: Binding(
                get: { viewModel.activeFilter },
                set: { viewModel.activeFilter = $0 }
            ),
            likedSongsCount: library.likedSongIds.count,
            playlists: viewModel.filteredPlaylists(library.playlists),
            savedAlbums: viewModel.filteredSavedAlbums(saved: library.savedAlbumIds),
            followedArtists: viewModel.filteredFollowedArtists(followed: library.followedArtistIds),
            albumArtistName: viewModel.artistName(for:),
            isAlbumPlaying: isAlbumPlaying(_:),
            isArtistPlaying: isArtistPlaying(_:),
            isFollowed: { library.isFollowing(artistId: $0.id) },
            onLikedTap: { libraryPath.append(.playlistDetail(.likedSongs)) },
            onAddAlbumsTap:  { viewModel.isAddAlbumsSheetOpen = true },
            onAddArtistsTap: { viewModel.isAddArtistsSheetOpen = true },
            onPlaylistTap: { playlist in
                libraryPath.append(.playlistDetail(.custom(id: playlist.id)))
            },
            onAlbumTap: { album in libraryPath.append(.albumDetail(id: album.id)) },
            onAlbumPlay: handleAlbumPlay(_:),
            onArtistTap: { artist in libraryPath.append(.artistDetail(id: artist.id)) },
            onArtistPlay: handleArtistPlay(_:),
            onArtistFollow: { artist in library.toggleFollow(artistId: artist.id) },
            bottomInset: bottomInset
        )
        .sheet(isPresented: Binding(
            get: { viewModel.isAddAlbumsSheetOpen },
            set: { viewModel.isAddAlbumsSheetOpen = $0 }
        )) {
            LibraryAddAlbumsSheet(
                allAlbums: MockMusicCatalog.albums,
                initialSelection: library.savedAlbumIds,
                artistName: viewModel.artistName(for:),
                onConfirm: { picks in
                    library.setSavedAlbums(picks)
                    viewModel.isAddAlbumsSheetOpen = false
                },
                onCancel: { viewModel.isAddAlbumsSheetOpen = false }
            )
        }
        .sheet(isPresented: Binding(
            get: { viewModel.isAddArtistsSheetOpen },
            set: { viewModel.isAddArtistsSheetOpen = $0 }
        )) {
            LibraryAddArtistsSheet(
                allArtists: MockMusicCatalog.artists,
                initialSelection: library.followedArtistIds,
                onConfirm: { picks in
                    library.setFollowedArtists(picks)
                    viewModel.isAddArtistsSheetOpen = false
                },
                onCancel: { viewModel.isAddArtistsSheetOpen = false }
            )
        }
        .sheet(isPresented: Binding(
            get: { viewModel.isCreateChooserOpen },
            set: { viewModel.isCreateChooserOpen = $0 }
        )) {
            LibraryCreateChooserSheet(
                onCreatePlaylist: handleCreatePlaylistFromChooser,
                onOpenLikedSongs: handleOpenLikedSongsFromChooser
            )
        }
    }

    // MARK: - Playback helpers

    private func isAlbumPlaying(_ album: MockAlbum) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.albumId == album.id
    }

    private func isArtistPlaying(_ artist: MockArtist) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.artistId == artist.id
    }

    private func handleAlbumPlay(_ album: MockAlbum) {
        if let current = audio.currentSong, current.albumId == album.id {
            audio.toggle()
            return
        }
        if let song = viewModel.firstSong(forAlbumId: album.id) {
            audio.load(song: song, autoplay: true)
        }
    }

    private func handleArtistPlay(_ artist: MockArtist) {
        if let current = audio.currentSong, current.artistId == artist.id {
            audio.toggle()
            return
        }
        if let song = viewModel.firstSong(forArtistId: artist.id) {
            audio.load(song: song, autoplay: true)
        }
    }

    // MARK: - Crear chooser

    /// Creates a fresh playlist, closes the chooser sheet, and pushes
    /// the new playlist's detail screen so the user lands on it.
    private func handleCreatePlaylistFromChooser() {
        let new = library.addPlaylist(name: "Nueva playlist")
        viewModel.isCreateChooserOpen = false
        libraryPath.append(.playlistDetail(.custom(id: new.id)))
    }

    /// Closes the chooser sheet and navigates to "Tus me gusta".
    /// Does NOT create any new playlist — that surface is the system
    /// liked-songs view backed by `library.likedSongIds`.
    private func handleOpenLikedSongsFromChooser() {
        viewModel.isCreateChooserOpen = false
        libraryPath.append(.playlistDetail(.likedSongs))
    }
}

// MARK: - Preview

#Preview("LibraryContainer — Live") {
    LibraryContainer(
        audio: AudioPlayerService.shared,
        library: MockLibraryStore.shared,
        onAvatarTap: {},
        bottomInset: 120
    )
    .preferredColorScheme(.dark)
}
