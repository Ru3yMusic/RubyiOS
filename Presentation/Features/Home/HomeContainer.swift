// HomeContainer.swift
// RubyTune — Presentation / Features / Home
//
// CONTAINER for the real Home feed.
//
// Responsibilities:
//   - Owns `HomeViewModel` (sections + sheet state).
//   - Reads / writes the shared `AudioPlayerService` and
//     `MockLibraryStore` (singletons) to drive playback and likes.
//   - Wires every callback the presentational `HomeView` exposes.
//   - Presents the song-options bottom sheet.
//
// Detail destinations (album / artist / song detail screens) don't
// exist yet — those callbacks no-op for now. Future work will route
// them through their own coordinator.

import SwiftUI

/// Container that wires `HomeViewModel`, the audio player and the
/// library store to the stateless `HomeView`.
struct HomeContainer: View {

    // MARK: - Inputs from the parent (MainCoordinator)

    let audio: AudioPlayerService
    let library: MockLibraryStore
    let onAvatarTap: () -> Void
    let bottomInset: CGFloat

    // MARK: - State

    @State private var viewModel: HomeViewModel

    /// Internal navigation path for Home / Music pushes. Reuses
    /// `LibraryRoute` exactly the same way Library and Profile do —
    /// no parallel route enum, no duplicate destinations. Music is
    /// rendered inside Home's body, so it shares this stack via the
    /// binding passed down to `MusicContainer`.
    @State private var homePath: [LibraryRoute] = []

    // MARK: - Init

    init(
        initialPlayerSeed: PlayerSeed,
        audio: AudioPlayerService,
        library: MockLibraryStore,
        onAvatarTap: @escaping () -> Void,
        bottomInset: CGFloat
    ) {
        self.audio = audio
        self.library = library
        self.onAvatarTap = onAvatarTap
        self.bottomInset = bottomInset
        _viewModel = State(initialValue: HomeViewModel(initialPlayerSeed: initialPlayerSeed))
    }

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $homePath) {
            homeRoot
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: LibraryRoute.self) { route in
                    switch route {
                    case .playlistDetail(let kind):
                        PlaylistDetailContainer(
                            kind: kind,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $homePath
                        )
                    case .artistDetail(let id):
                        ArtistDetailContainer(
                            artistId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $homePath
                        )
                    case .albumDetail(let id):
                        AlbumDetailContainer(
                            albumId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $homePath
                        )
                    case .songDetail(let id):
                        SongDetailContainer(
                            songId: id,
                            audio: audio,
                            library: library,
                            bottomInset: bottomInset,
                            navigationPath: $homePath
                        )
                    }
                }
        }
    }

    // MARK: - Home root

    private var homeRoot: some View {
        // Pin observation of the stores that closures below read lazily,
        // so this container re-renders the moment any of them change.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.followedArtistIds

        return HomeView(
            avatarUrl: MockAuthStore.shared.currentUser?.resolvedProfilePhotoUrl,
            selectedTopTab: Binding(
                get: { viewModel.selectedTopTab },
                set: { viewModel.selectedTopTab = $0 }
            ),
            onAvatarTap: onAvatarTap,
            listenNowSongs: viewModel.listenNowSongs,
            albumsForYou: viewModel.albumsForYou,
            recommendedArtists: viewModel.recommendedArtists,
            artistName: viewModel.artistName(for:),
            albumArtistName: viewModel.artistName(for:),
            isCurrentSong: { audio.isCurrent(songId: $0.id) },
            isPlaying: audio.isPlaying,
            isLikedInline: { library.isLiked(songId: $0.id) },
            isAlbumPlaying: isAlbumPlaying(_:),
            isArtistPlaying: isArtistPlaying(_:),
            isFollowed: { library.isFollowing(artistId: $0.id) },
            onSongPlay: handleSongPlay(_:),
            onSongTitleTap: { song in homePath.append(.songDetail(id: song.id)) },
            onSongMenu: { song in viewModel.openSheet(for: song) },
            onAlbumTap: { album in homePath.append(.albumDetail(id: album.id)) },
            onAlbumPlay: handleAlbumPlay(_:),
            onArtistTap: { artist in homePath.append(.artistDetail(id: artist.id)) },
            onArtistPlay: handleArtistPlay(_:),
            onArtistFollow: { artist in library.toggleFollow(artistId: artist.id) },
            bottomInset: bottomInset,
            musicContent: {
                MusicContainer(
                    audio: audio,
                    library: library,
                    navigationPath: $homePath
                )
            }
        )
        .sheet(
            isPresented: Binding(
                get: { viewModel.sheetSong != nil },
                set: { newValue in if !newValue { viewModel.closeSheet() } }
            ),
            onDismiss: { viewModel.closeSheet() }
        ) {
            if let song = viewModel.sheetSong {
                SongOptionsSheet(
                    song: song,
                    artistName: viewModel.artistName(for: song),
                    isLiked: library.isLiked(songId: song.id),
                    onToggleLike: {
                        library.toggleLike(songId: song.id)
                        viewModel.closeSheet()
                    },
                    onAddToPlaylist: { viewModel.closeSheet() },
                    onGoToArtist:    { viewModel.closeSheet() },
                    onGoToAlbum:     { viewModel.closeSheet() }
                )
            }
        }
    }

    // MARK: - Playback helpers

    /// Whether the player is currently playing any song from the album.
    private func isAlbumPlaying(_ album: MockAlbum) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.albumId == album.id
    }

    /// Whether the player is currently playing any song from the artist.
    private func isArtistPlaying(_ artist: MockArtist) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.artistId == artist.id
    }

    private func handleSongPlay(_ song: MockSong) {
        if audio.isCurrent(songId: song.id) {
            audio.toggle()
        } else {
            audio.load(song: song, autoplay: true)
        }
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
}

// MARK: - Preview

#Preview("HomeContainer — Live") {
    HomeContainer(
        initialPlayerSeed: PlayerSeed(songId: "2pac-all-eyez-on-me", shouldPlay: false),
        audio: AudioPlayerService.shared,
        library: MockLibraryStore.shared,
        onAvatarTap: {},
        bottomInset: 120
    )
    .preferredColorScheme(.dark)
}
