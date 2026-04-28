// SongDetailContainer.swift
// RubyTune — Presentation / Features / Song
//
// CONTAINER for the Song Detail screen. Resolves catalog data: the
// song itself, its artist, its album (when present) and the album's
// other songs. Wires playback (`AudioPlayerService`), likes / follows
// (`MockLibraryStore`) and presents `SongOptionsSheet` for the
// per-song 3-dots menu.
//
// Mirrors the shape of `AlbumDetailContainer` and
// `ArtistDetailContainer`: takes the parent's `Binding<[LibraryRoute]>`
// so the back button and "Ir al artista / Ir al álbum" pushes work
// without coupling to a specific feature folder.

import SwiftUI

/// Container that wires `SongDetailViewModel`, the audio player and
/// the library store to the stateless `SongDetailView`.
struct SongDetailContainer: View {

    // MARK: - Inputs from the parent

    let songId: String
    let audio: AudioPlayerService
    let library: MockLibraryStore
    let bottomInset: CGFloat
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel: SongDetailViewModel

    init(
        songId: String,
        audio: AudioPlayerService,
        library: MockLibraryStore,
        bottomInset: CGFloat,
        navigationPath: Binding<[LibraryRoute]>
    ) {
        self.songId = songId
        self.audio = audio
        self.library = library
        self.bottomInset = bottomInset
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: SongDetailViewModel(songId: songId))
    }

    // MARK: - Body

    var body: some View {
        // Pin observation: the view reads these stores lazily through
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
            )) { sheetTarget in
                SongOptionsSheet(
                    song: sheetTarget,
                    artistName: viewModel.artistName(for: sheetTarget),
                    isLiked: library.isLiked(songId: sheetTarget.id),
                    onToggleLike: {
                        library.toggleLike(songId: sheetTarget.id)
                        viewModel.closeSongSheet()
                    },
                    onAddToPlaylist: { viewModel.closeSongSheet() },
                    onGoToArtist: {
                        let artistId = sheetTarget.artistId
                        viewModel.closeSongSheet()
                        navigateToArtist(artistId)
                    },
                    onGoToAlbum: {
                        let albumId = sheetTarget.albumId
                        viewModel.closeSongSheet()
                        guard !albumId.isEmpty,
                              MockMusicCatalog.albums.contains(where: { $0.id == albumId }) else {
                            return
                        }
                        navigateToAlbum(albumId)
                    }
                )
            }
    }

    // MARK: - Stateless surface

    private var content: some View {
        SongDetailView(
            songTitle: song?.title ?? "Canción",
            songCoverUrl: song?.coverUrl ?? "",
            artistName: artist?.name ?? "Artista",
            artistPhotoUrl: artist?.photoUrl,
            albumTitle: album?.title,
            releaseYearLabel: releaseYearLabel,
            durationLabelHero: heroDurationLabel,
            playCountLabel: heroPlayCountLabel,
            isCurrentSongPlaying: isCurrentSongPlaying,
            isCurrentSongLiked: isCurrentSongLiked,
            hasLyrics: viewModel.hasLyrics(for: song),
            hasLongLyrics: viewModel.hasLongLyrics(for: song),
            showFullLyrics: viewModel.showFullLyrics,
            visibleLyricsLines: viewModel.visibleLyricsLines(for: song),
            isArtistFollowed: isArtistFollowed,
            hasAlbumSection: hasAlbumSection,
            albumCoverUrl: album?.coverUrl,
            albumSongs: albumSongs,
            albumSongDurationLabel: viewModel.durationLabel(for:),
            isAlbumSongCurrent: { audio.currentSong?.id == $0.id },
            isAlbumSongPlaying: { audio.isPlaying && audio.currentSong?.id == $0.id },
            onBack: handleBack,
            onPlayCurrent: handlePlayCurrent,
            onToggleLikeCurrent: handleToggleLikeCurrent,
            onMenuCurrent: handleMenuCurrent,
            onToggleLyrics: { viewModel.toggleLyrics() },
            onArtistTap: handleArtistTap,
            onToggleFollowArtist: handleToggleFollowArtist,
            onAlbumHeaderTap: handleAlbumHeaderTap,
            onAlbumSongTap: handleAlbumSongTap(_:),
            bottomInset: bottomInset
        )
    }

    // MARK: - Resolved data

    private var song: MockSong? {
        MockMusicCatalog.song(id: songId)
    }

    private var artist: MockArtist? {
        guard let artistId = song?.artistId else { return nil }
        return MockMusicCatalog.artist(id: artistId)
    }

    private var album: MockAlbum? {
        guard let id = song?.albumId, !id.isEmpty else { return nil }
        return MockMusicCatalog.albums.first(where: { $0.id == id })
    }

    /// Other songs in the same album. Empty when the song isn't tied to
    /// any album in the mock catalog.
    private var albumSongs: [MockSong] {
        guard let albumId = album?.id else { return [] }
        return MockMusicCatalog.songs.filter { $0.albumId == albumId }
    }

    /// Whether to show the bottom album section. Mirrors the web's
    /// `currentAlbum() && hasAlbumSongs()`.
    private var hasAlbumSection: Bool {
        album != nil && !albumSongs.isEmpty
    }

    /// `m:ss` for the meta row.
    private var heroDurationLabel: String {
        guard let song = song else { return "0:00" }
        return viewModel.durationLabel(for: song)
    }

    private var heroPlayCountLabel: String? {
        guard let song = song else { return nil }
        return viewModel.playCountLabel(for: song)
    }

    private var releaseYearLabel: String? {
        guard let year = album?.releaseYear else { return nil }
        return String(year)
    }

    private var isCurrentSongLiked: Bool {
        library.isLiked(songId: songId)
    }

    private var isArtistFollowed: Bool {
        guard let artistId = artist?.id else { return false }
        return library.isFollowing(artistId: artistId)
    }

    /// `true` when the active player item is this song AND playing.
    private var isCurrentSongPlaying: Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.id == songId
    }

    // MARK: - Navigation

    private func handleBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    private func handleArtistTap() {
        guard let artistId = artist?.id else { return }
        navigateToArtist(artistId)
    }

    private func handleAlbumHeaderTap() {
        guard let albumId = album?.id else { return }
        navigateToAlbum(albumId)
    }

    /// Smart-push for artist: if the screen immediately below the
    /// current Song Detail in the stack is already the same Artist
    /// Detail we're navigating to, pop instead of pushing a duplicate.
    /// Falls back to a normal `append` in every other case.
    ///
    /// Rationale: arriving at SongDetail from an ArtistDetail and then
    /// tapping "Ir al artista" should feel like a natural back, not a
    /// new push that piles up the stack.
    private func navigateToArtist(_ artistId: String) {
        if navigationPath.count >= 2,
           case .artistDetail(let previousId) = navigationPath[navigationPath.count - 2],
           previousId == artistId {
            navigationPath.removeLast()
            return
        }
        navigationPath.append(.artistDetail(id: artistId))
    }

    /// Smart-push for album: if the screen immediately below the
    /// current Song Detail in the stack is already the same Album
    /// Detail we're navigating to, pop instead of pushing a duplicate.
    /// Falls back to a normal `append` in every other case.
    private func navigateToAlbum(_ albumId: String) {
        if navigationPath.count >= 2,
           case .albumDetail(let previousId) = navigationPath[navigationPath.count - 2],
           previousId == albumId {
            navigationPath.removeLast()
            return
        }
        navigationPath.append(.albumDetail(id: albumId))
    }

    // MARK: - Playback

    /// Hero PLAY: if the active player item is already this song, behave
    /// as a play/pause toggle. Otherwise load and autoplay.
    private func handlePlayCurrent() {
        guard let song = song else { return }
        if audio.currentSong?.id == song.id {
            audio.toggle()
            return
        }
        audio.load(song: song, autoplay: true)
    }

    private func handleAlbumSongTap(_ albumSong: MockSong) {
        if audio.currentSong?.id == albumSong.id {
            audio.toggle()
            return
        }
        audio.load(song: albumSong, autoplay: true)
    }

    // MARK: - Likes / follows

    private func handleToggleLikeCurrent() {
        library.toggleLike(songId: songId)
    }

    private func handleToggleFollowArtist() {
        guard let artistId = artist?.id else { return }
        library.toggleFollow(artistId: artistId)
    }

    private func handleMenuCurrent() {
        guard let song = song else { return }
        viewModel.openSongSheet(for: song)
    }
}

// MARK: - Preview

#Preview("SongDetailContainer — Live") {
    struct Wrapper: View {
        @State private var path: [LibraryRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                SongDetailContainer(
                    songId: "2pac-all-eyez-on-me",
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
