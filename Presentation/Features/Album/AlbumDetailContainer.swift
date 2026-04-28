// AlbumDetailContainer.swift
// RubyTune — Presentation / Features / Album
//
// CONTAINER for the Album Detail screen. Resolves catalog data:
// the album, its artist, its songs and the "Más de [artista]" pool.
// Wires playback (`AudioPlayerService`), saved-albums (`MockLibraryStore`)
// and presents `SongOptionsSheet` for the per-song 3-dots menu.
//
// Mirrors the shape of `ArtistDetailContainer` and
// `PlaylistDetailContainer`: takes the parent's `Binding<[LibraryRoute]>`
// so the back button and "Más de [artista]" pushes work without
// coupling to a specific feature folder.

import SwiftUI

/// Container that wires `AlbumDetailViewModel`, the audio player and
/// the library store to the stateless `AlbumDetailView`.
struct AlbumDetailContainer: View {

    // MARK: - Inputs from the parent

    let albumId: String
    let audio: AudioPlayerService
    let library: MockLibraryStore
    let bottomInset: CGFloat
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel: AlbumDetailViewModel

    init(
        albumId: String,
        audio: AudioPlayerService,
        library: MockLibraryStore,
        bottomInset: CGFloat,
        navigationPath: Binding<[LibraryRoute]>
    ) {
        self.albumId = albumId
        self.audio = audio
        self.library = library
        self.bottomInset = bottomInset
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: AlbumDetailViewModel(albumId: albumId))
    }

    // MARK: - Body

    var body: some View {
        // Pin observation: the view reads these stores lazily through
        // closures, so the container needs to "see" them directly to
        // re-render on every relevant mutation.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.savedAlbumIds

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
                    onGoToArtist:    {
                        let artistId = song.artistId
                        viewModel.closeSongSheet()
                        navigationPath.append(.artistDetail(id: artistId))
                    },
                    onGoToAlbum:     { viewModel.closeSongSheet() }
                )
            }
    }

    // MARK: - Stateless surface

    private var content: some View {
        AlbumDetailView(
            albumTitle: album?.title ?? "Álbum",
            albumCoverUrl: album?.coverUrl ?? "",
            artistName: artist?.name ?? "Artista",
            artistPhotoUrl: artist?.photoUrl,
            metaLabel: metaLabel,
            isAlbumPlaying: isAlbumPlaying,
            isAlbumSaved: library.isAlbumSaved(albumId: albumId),
            hasSongs: !songs.isEmpty,
            songs: songs,
            songArtistName: viewModel.artistName(for:),
            durationLabel: viewModel.durationLabel(for:),
            isCurrentSong: { audio.currentSong?.id == $0.id },
            isPlayingSong: { audio.isPlaying && audio.currentSong?.id == $0.id },
            isLikedSong:   { library.isLiked(songId: $0.id) },
            relatedAlbums: relatedAlbums,
            relatedAlbumArtistName: { artistName(forArtistId: $0.artistId) },
            isRelatedAlbumPlaying: isRelatedAlbumPlaying(_:),
            onBack: handleBack,
            onPlayAlbum: handlePlayAlbum,
            onToggleSave: handleToggleSave,
            onArtistTap: handleArtistTap,
            onPlaySong: handlePlaySong(_:),
            onToggleLikeSong: handleToggleLikeSong(_:),
            onSongMenu: { viewModel.openSongSheet(for: $0) },
            onSongTitleTap: { song in navigationPath.append(.songDetail(id: song.id)) },
            onRelatedAlbumTap: handleRelatedAlbumTap(_:),
            onRelatedAlbumPlay: handleRelatedAlbumPlay(_:),
            bottomInset: bottomInset
        )
    }

    // MARK: - Resolved data

    private var album: MockAlbum? {
        MockMusicCatalog.albums.first(where: { $0.id == albumId })
    }

    private var artist: MockArtist? {
        guard let artistId = album?.artistId else { return nil }
        return MockMusicCatalog.artist(id: artistId)
    }

    /// Songs of this album, ordered by catalog insertion.
    private var songs: [MockSong] {
        MockMusicCatalog.songs.filter { $0.albumId == albumId }
    }

    /// Other albums by the same artist, excluding the current one. Empty
    /// when the artist has no other albums in the mock catalog.
    private var relatedAlbums: [MockAlbum] {
        guard let artistId = album?.artistId else { return [] }
        return MockMusicCatalog.albums.filter { $0.artistId == artistId && $0.id != albumId }
    }

    /// Mirrors the web's `albumMetaLabel`: "N canción/canciones · X min Y s".
    private var metaLabel: String {
        let count = songs.count
        let unit = count == 1 ? "canción" : "canciones"
        let duration = viewModel.totalDurationLabel(for: songs)
        return "\(count) \(unit) · \(duration)"
    }

    private func artistName(forArtistId id: String) -> String {
        MockMusicCatalog.artist(id: id)?.name ?? "—"
    }

    /// `true` when the active player item belongs to this album AND
    /// playback is running. Compared by song-id (more robust than
    /// trusting `currentSong.albumId`, same as the web).
    private var isAlbumPlaying: Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return songs.contains { $0.id == current.id }
    }

    private func isRelatedAlbumPlaying(_ album: MockAlbum) -> Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return current.albumId == album.id
    }

    // MARK: - Navigation

    private func handleBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    private func handleArtistTap() {
        guard let artistId = album?.artistId else { return }
        navigationPath.append(.artistDetail(id: artistId))
    }

    /// "Más de [artista]" tap pushes another Album Detail onto the same
    /// stack. Stackable: the user can keep drilling and back pops one at
    /// a time.
    private func handleRelatedAlbumTap(_ other: MockAlbum) {
        navigationPath.append(.albumDetail(id: other.id))
    }

    // MARK: - Playback

    /// Hero PLAY: if the active player item already belongs to this
    /// album, behave as a play/pause toggle. Otherwise load the first
    /// song with autoplay. No queue / autoplay-next yet.
    private func handlePlayAlbum() {
        if let current = audio.currentSong, current.albumId == albumId {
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

    private func handleRelatedAlbumPlay(_ other: MockAlbum) {
        if let current = audio.currentSong, current.albumId == other.id {
            audio.toggle()
            return
        }
        guard let first = MockMusicCatalog.songs.first(where: { $0.albumId == other.id }) else { return }
        audio.load(song: first, autoplay: true)
    }

    // MARK: - Library

    private func handleToggleSave() {
        library.toggleSavedAlbum(albumId: albumId)
    }

    private func handleToggleLikeSong(_ song: MockSong) {
        library.toggleLike(songId: song.id)
    }
}

// MARK: - Preview

#Preview("AlbumDetailContainer — Live") {
    struct Wrapper: View {
        @State private var path: [LibraryRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                AlbumDetailContainer(
                    albumId: "2pac-album",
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
