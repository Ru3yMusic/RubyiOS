// ArtistDetailContainer.swift
// RubyTune — Presentation / Features / Artist
//
// CONTAINER for the Artist Detail screen. Resolves catalog data:
// the artist itself, its songs, its albums, and the "Otros artistas"
// pool. Wires playback (`AudioPlayerService`), follows / likes
// (`MockLibraryStore`) and presents `SongOptionsSheet` for the
// per-song 3-dots menu.
//
// Mirrors the shape of `PlaylistDetailContainer`: takes the parent's
// `Binding<[LibraryRoute]>` so the back button and "Otros artistas"
// pushes work without coupling to a specific feature folder.

import SwiftUI

/// Container that wires `ArtistDetailViewModel`, the audio player and
/// the library store to the stateless `ArtistDetailView`.
struct ArtistDetailContainer: View {

    // MARK: - Inputs from the parent

    let artistId: String
    let audio: AudioPlayerService
    let library: MockLibraryStore
    let bottomInset: CGFloat
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel: ArtistDetailViewModel

    init(
        artistId: String,
        audio: AudioPlayerService,
        library: MockLibraryStore,
        bottomInset: CGFloat,
        navigationPath: Binding<[LibraryRoute]>
    ) {
        self.artistId = artistId
        self.audio = audio
        self.library = library
        self.bottomInset = bottomInset
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: ArtistDetailViewModel(artistId: artistId))
    }

    // MARK: - Body

    var body: some View {
        // Pin observation: subviews read these stores lazily through
        // closures, so the container needs to "see" them directly to
        // re-render on every relevant mutation.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.followedArtistIds

        return content
            .sheet(item: Binding(
                get: { viewModel.sheetSong },
                set: { viewModel.sheetSong = $0 }
            )) { song in
                SongOptionsSheet(
                    song: song,
                    artistName: viewModel.artistName(for: song),
                    isLiked: library.isLiked(songId: song.id),
                    onToggleLike: {
                        library.toggleLike(songId: song.id)
                        viewModel.closeSongSheet()
                    },
                    onAddToPlaylist: { viewModel.closeSongSheet() },
                    onGoToArtist:    { viewModel.closeSongSheet() },
                    onGoToAlbum:     { viewModel.closeSongSheet() }
                )
            }
    }

    // MARK: - Stateless surface

    private var content: some View {
        ArtistDetailView(
            artistName: artist?.name ?? "Artista",
            artistPhotoUrl: artist?.photoUrl ?? "",
            listenersLabel: listenersLabel,
            isFollowed: library.isFollowing(artistId: artistId),
            isArtistPlaying: isArtistPlaying,
            hasSongs: !songs.isEmpty,
            songs: songs,
            songArtistName: viewModel.artistName(for:),
            durationLabel: viewModel.durationLabel(for:),
            isCurrentSong: { audio.currentSong?.id == $0.id },
            isPlayingSong: { audio.isPlaying && audio.currentSong?.id == $0.id },
            isLikedSong:   { library.isLiked(songId: $0.id) },
            albums: albums,
            albumArtistName: { _ in artist?.name ?? "—" },
            isAlbumPlaying: isAlbumPlaying(_:),
            similarArtists: similarArtists,
            isSimilarArtistPlaying: isOtherArtistPlaying(_:),
            isSimilarArtistFollowed: { library.isFollowing(artistId: $0.id) },
            onBack: handleBack,
            onPlayArtist: handlePlayArtist,
            onToggleFollow: handleToggleFollow,
            onPlaySong: handlePlaySong(_:),
            onToggleLikeSong: handleToggleLikeSong(_:),
            onSongMenu: { viewModel.openSongSheet(for: $0) },
            onSongTitleTap: { song in navigationPath.append(.songDetail(id: song.id)) },
            onAlbumTap: { album in navigationPath.append(.albumDetail(id: album.id)) },
            onAlbumPlay: handleAlbumPlay(_:),
            onSimilarArtistTap: handleSimilarArtistTap(_:),
            onSimilarArtistPlay: handleSimilarArtistPlay(_:),
            onSimilarArtistFollow: { library.toggleFollow(artistId: $0.id) },
            bottomInset: bottomInset
        )
    }

    // MARK: - Resolved data

    private var artist: MockArtist? {
        MockMusicCatalog.artist(id: artistId)
    }

    private var songs: [MockSong] {
        MockMusicCatalog.songs(byArtistId: artistId)
    }

    private var albums: [MockAlbum] {
        MockMusicCatalog.albums.filter { $0.artistId == artistId }
    }

    private var similarArtists: [MockArtist] {
        MockMusicCatalog.artists.filter { $0.id != artistId }
    }

    /// Mirrors the web's "X oyentes mensuales" line. Falls back to a
    /// neutral label when the catalog hasn't populated the counts yet.
    private var listenersLabel: String {
        if let monthly = artist?.monthlyListeners, !monthly.isEmpty {
            return "\(monthly) oyentes mensuales"
        }
        if let followers = artist?.followersCount, !followers.isEmpty {
            return "\(followers) oyentes mensuales"
        }
        return "Artista en RubyTune"
    }

    /// `true` when the active player item belongs to this artist AND
    /// playback is running. Drives the hero's play/pause icon.
    private var isArtistPlaying: Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.artistId == artistId
    }

    private func isAlbumPlaying(_ album: MockAlbum) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.albumId == album.id
    }

    private func isOtherArtistPlaying(_ other: MockArtist) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.artistId == other.id
    }

    // MARK: - Navigation

    private func handleBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    /// "Otros artistas" tap pushes a fresh artist detail onto the same
    /// stack. The user can stack as many as they want and pop one at a
    /// time via the back button.
    private func handleSimilarArtistTap(_ other: MockArtist) {
        navigationPath.append(.artistDetail(id: other.id))
    }

    // MARK: - Playback

    /// Hero PLAY: if the active player item already belongs to this
    /// artist, behave as a play/pause toggle. Otherwise load the first
    /// song with autoplay. No queue / autoplay-next yet.
    private func handlePlayArtist() {
        if let current = audio.currentSong, current.artistId == artistId {
            audio.toggle()
            return
        }
        guard let first = songs.first else { return }
        audio.load(song: first, autoplay: true)
    }

    private func handlePlaySong(_ song: MockSong) {
        if audio.currentSong?.id == song.id {
            audio.toggle()
            return
        }
        audio.load(song: song, autoplay: true)
    }

    private func handleAlbumPlay(_ album: MockAlbum) {
        if let current = audio.currentSong, current.albumId == album.id {
            audio.toggle()
            return
        }
        guard let first = MockMusicCatalog.songs.first(where: { $0.albumId == album.id }) else { return }
        audio.load(song: first, autoplay: true)
    }

    private func handleSimilarArtistPlay(_ other: MockArtist) {
        if let current = audio.currentSong, current.artistId == other.id {
            audio.toggle()
            return
        }
        guard let first = MockMusicCatalog.songs(byArtistId: other.id).first else { return }
        audio.load(song: first, autoplay: true)
    }

    // MARK: - Likes / follows

    private func handleToggleFollow() {
        library.toggleFollow(artistId: artistId)
    }

    private func handleToggleLikeSong(_ song: MockSong) {
        library.toggleLike(songId: song.id)
    }
}

// MARK: - Preview

#Preview("ArtistDetailContainer — Live") {
    struct Wrapper: View {
        @State private var path: [LibraryRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                ArtistDetailContainer(
                    artistId: "2pac",
                    audio: AudioPlayerService.shared,
                    library: MockLibraryStore.shared,
                    bottomInset: 120,
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper().preferredColorScheme(.dark)
}
