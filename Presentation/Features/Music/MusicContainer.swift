// MusicContainer.swift
// RubyTune — Presentation / Features / Music
//
// CONTAINER for the Music tab. Owns `MusicViewModel`, reads/writes the
// shared `AudioPlayerService` and `MockLibraryStore`, and presents the
// `SongOptionsSheet`. Mirrors the wiring in `HomeContainer` so play /
// pause / like / follow stay in sync between Todas and Música.
//
// This view sits inside Home's existing ScrollView (when the upper tab
// is "Música"), so it neither owns its own scroll nor draws its own
// background — it inherits both from Home.

import SwiftUI

/// Container that wires `MusicViewModel`, the audio player and the
/// library store to the stateless `MusicView`.
struct MusicContainer: View {

    // MARK: - Inputs from HomeContainer

    let audio: AudioPlayerService
    let library: MockLibraryStore

    /// Shared navigation path with `HomeContainer`. Music sits inside
    /// Home's `NavigationStack` (it renders inside the same scroll
    /// view), so artist taps here push into the SAME stack as Home —
    /// no parallel navigation, no duplicate routes.
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel = MusicViewModel()

    // MARK: - Body

    var body: some View {
        // Pin observation of the stores so this container re-renders
        // whenever any of them changes — closures below read them
        // lazily from inside `MusicView`'s child views.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.followedArtistIds

        return MusicView(
            popularSongs: viewModel.popularSongs,
            featuredAlbums: viewModel.featuredAlbums,
            artists: viewModel.artists,
            recommendedSongs: viewModel.recommendedSongs,
            artistName: viewModel.artistName(for:),
            albumArtistName: viewModel.artistName(for:),
            isCurrentSong: { audio.isCurrent(songId: $0.id) },
            isPlaying: audio.isPlaying,
            isLikedInline: { library.isLiked(songId: $0.id) },
            isAlbumPlaying: isAlbumPlaying(_:),
            isArtistPlaying: isArtistPlaying(_:),
            isFollowed: { library.isFollowing(artistId: $0.id) },
            onSongPlay: handleSongPlay(_:),
            onSongTitleTap: { song in navigationPath.append(.songDetail(id: song.id)) },
            onSongMenu: { song in viewModel.openSheet(for: song) },
            onAlbumTap: { album in navigationPath.append(.albumDetail(id: album.id)) },
            onAlbumPlay: handleAlbumPlay(_:),
            onArtistTap: { artist in navigationPath.append(.artistDetail(id: artist.id)) },
            onArtistPlay: handleArtistPlay(_:),
            onArtistFollow: { artist in library.toggleFollow(artistId: artist.id) }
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

#Preview("MusicContainer — Live") {
    MusicContainer(
        audio: AudioPlayerService.shared,
        library: MockLibraryStore.shared,
        navigationPath: .constant([])
    )
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
