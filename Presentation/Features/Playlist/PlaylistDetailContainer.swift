// PlaylistDetailContainer.swift
// RubyTune — Presentation / Features / Playlist
//
// CONTAINER for the Playlist Detail screen. Resolves the source of
// truth for both flavors:
//   - `.custom(id:)`  reads `MockLibraryStore.playlists`
//   - `.likedSongs`   reads `MockLibraryStore.likedSongIds`
//
// Owns `PlaylistDetailViewModel`, presents the four sheets
// (more options / edit / add-songs / per-song 3-dots), the delete
// confirmation alert, and pops the parent `LibraryRoute` path on back
// or after a successful delete.
//
// Mini player + tab bar belong to `MainCoordinator` and stay visible
// during the push because Library's internal `NavigationStack` is a
// sibling of those layers in the `ZStack`.

import SwiftUI

/// Container that wires `PlaylistDetailViewModel`, the audio player
/// and the library store to the stateless `PlaylistDetailView`.
struct PlaylistDetailContainer: View {

    // MARK: - Inputs from LibraryContainer

    let kind: PlaylistDetailKind
    let audio: AudioPlayerService
    let library: MockLibraryStore
    let bottomInset: CGFloat
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel: PlaylistDetailViewModel

    init(
        kind: PlaylistDetailKind,
        audio: AudioPlayerService,
        library: MockLibraryStore,
        bottomInset: CGFloat,
        navigationPath: Binding<[LibraryRoute]>
    ) {
        self.kind = kind
        self.audio = audio
        self.library = library
        self.bottomInset = bottomInset
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: PlaylistDetailViewModel(kind: kind))
    }

    // MARK: - Body

    var body: some View {
        // Pin observation: closures inside subviews read these stores
        // lazily, so the container needs to "see" them directly to
        // re-render when likes / playlists / playback state mutate.
        let _ = audio.currentSong
        let _ = audio.isPlaying
        let _ = library.likedSongIds
        let _ = library.playlists

        return content
            .onAppear { reloadRecommendations() }
            .sheet(isPresented: Binding(
                get: { viewModel.isMoreSheetOpen },
                set: { viewModel.isMoreSheetOpen = $0 }
            )) {
                PlaylistMoreSheet(
                    visibility: visibility,
                    onAddSongs: handleMoreAddSongs,
                    onEditCover: handleMoreEditCover,
                    onTogglePrivacy: handleTogglePrivacy,
                    onDelete: handleDeleteRequested,
                    onCancel: { viewModel.isMoreSheetOpen = false }
                )
            }
            .sheet(isPresented: Binding(
                get: { viewModel.isEditSheetOpen },
                set: { viewModel.isEditSheetOpen = $0 }
            )) {
                PlaylistEditSheet(
                    name: Binding(
                        get: { viewModel.editName },
                        set: { viewModel.editName = $0 }
                    ),
                    description: Binding(
                        get: { viewModel.editDescription },
                        set: { viewModel.editDescription = $0 }
                    ),
                    onSave: handleEditSave,
                    onCancel: { viewModel.closeEditSheet() }
                )
            }
            .sheet(isPresented: Binding(
                get: { viewModel.isAddSongsSheetOpen },
                set: { viewModel.isAddSongsSheetOpen = $0 }
            )) {
                PlaylistAddSongsSheet(
                    allSongs: MockMusicCatalog.songs,
                    likedSongs: likedSongsList,
                    alreadyInPlaylist: alreadyInPlaylistIds,
                    search: Binding(
                        get: { viewModel.addSongsSearchText },
                        set: { viewModel.addSongsSearchText = $0 }
                    ),
                    activeTab: Binding(
                        get: { viewModel.addSongsActiveTab },
                        set: { viewModel.addSongsActiveTab = $0 }
                    ),
                    selected: Binding(
                        get: { viewModel.addSongsSelected },
                        set: { viewModel.addSongsSelected = $0 }
                    ),
                    artistName: viewModel.artistName(for:),
                    onConfirm: handleAddSongsConfirm,
                    onCancel: { viewModel.closeAddSongsSheet() }
                )
            }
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
                        reloadRecommendations()
                    },
                    onAddToPlaylist: { viewModel.closeSongSheet() },
                    onGoToArtist:    { viewModel.closeSongSheet() },
                    onGoToAlbum:     { viewModel.closeSongSheet() }
                )
            }
            .alert(
                "Eliminar playlist",
                isPresented: Binding(
                    get: { viewModel.isDeleteConfirmOpen },
                    set: { viewModel.isDeleteConfirmOpen = $0 }
                )
            ) {
                Button("Eliminar", role: .destructive, action: handleDeleteConfirmed)
                Button("Cancelar", role: .cancel) {
                    viewModel.isDeleteConfirmOpen = false
                }
            } message: {
                Text("¿Seguro que quieres eliminar \"\(title)\"? Esta acción no se puede deshacer.")
            }
    }

    // MARK: - Stateless surface

    private var content: some View {
        PlaylistDetailView(
            isLikedSongs: isLikedSongs,
            title: title,
            descriptionText: descriptionText,
            coverUrl: coverUrl,
            ownerName: ownerName,
            ownerAvatarUrl: ownerAvatarUrl,
            songsCount: songs.count,
            totalDurationLabel: viewModel.totalDurationLabel(for: songs),
            visibilityLabel: visibilityLabel,
            isPlaylistPlaying: isPlaylistPlaying,
            songs: songs,
            artistName: viewModel.artistName(for:),
            albumTitle: viewModel.albumTitle(for:),
            durationLabel: viewModel.durationLabel(for:),
            isCurrentSong: { audio.currentSong?.id == $0.id },
            isPlayingSong: { audio.isPlaying && audio.currentSong?.id == $0.id },
            isLiked:       { library.isLiked(songId: $0.id) },
            recommendedSongs: viewModel.recommendedSongs,
            onBack:                 handleBack,
            onMoreTap:              handleMoreTap,
            onPlayPlaylist:         handlePlayPlaylist,
            onAddSongsTap:          handleAddSongsTap,
            onPlaySong:             handlePlaySong(_:),
            onToggleSongAction:     handleToggleSongAction(_:),
            onSongMenu:             handleSongMenu(_:),
            onSongTitleTap:         handleSongTitleTap(_:),
            onCoverTap:             handleCoverTap,
            onPlayRecommended:      handlePlayRecommended(_:),
            onAddRecommended:       handleAddRecommended(_:),
            onReloadRecommendations: reloadRecommendations,
            bottomInset: bottomInset
        )
    }

    // MARK: - Resolved data

    private var isLikedSongs: Bool {
        if case .likedSongs = kind { return true }
        return false
    }

    private var customId: String? {
        if case .custom(let id) = kind { return id }
        return nil
    }

    private var currentPlaylist: MockPlaylist? {
        guard let id = customId else { return nil }
        return library.playlist(id: id)
    }

    /// Owns the playlist contents resolved against the catalog. Order:
    /// for `.custom`, follows `playlist.songIds` (insertion order); for
    /// `.likedSongs`, follows the catalog order so the list is stable
    /// across re-renders even though `Set` is unordered.
    private var songs: [MockSong] {
        switch kind {
        case .likedSongs:
            let liked = library.likedSongIds
            return MockMusicCatalog.songs.filter { liked.contains($0.id) }
        case .custom:
            guard let playlist = currentPlaylist else { return [] }
            return playlist.songIds.compactMap { MockMusicCatalog.song(id: $0) }
        }
    }

    private var title: String {
        if isLikedSongs { return "Tus me gusta" }
        return currentPlaylist?.name ?? "Playlist"
    }

    private var descriptionText: String? {
        if isLikedSongs {
            return library.likedSongIds.isEmpty ? nil : "Las canciones que más quieres."
        }
        return currentPlaylist?.description
    }

    /// Cover URL resolved with the same fallback chain as the web's
    /// `displayCoverUrl()`, plus a "first song cover" step requested by
    /// iOS spec:
    ///   1. Liked songs flavor → nil (the view shows the heart hero).
    ///   2. The playlist's own `coverUrl` if set.
    ///   3. The first song's `coverUrl` when the playlist has content.
    ///   4. nil → the view renders the placeholder centered on top of
    ///      the vinyl.
    private var coverUrl: String? {
        guard !isLikedSongs else { return nil }
        if let saved = currentPlaylist?.coverUrl, !saved.isEmpty {
            return saved
        }
        return songs.first?.coverUrl
    }

    private var visibility: MockPlaylistVisibility {
        currentPlaylist?.visibility ?? .public
    }

    private var visibilityLabel: String {
        if isLikedSongs { return "Privada" }
        return visibility.displayLabel
    }

    private var ownerName: String {
        MockAuthStore.shared.currentUser?.displayName ?? "Tú"
    }

    private var ownerAvatarUrl: String? {
        MockAuthStore.shared.currentUser?.resolvedProfilePhotoUrl
    }

    /// `true` when the active player item belongs to this playlist's
    /// content AND is currently playing.
    private var isPlaylistPlaying: Bool {
        guard audio.isPlaying, let current = audio.currentSong else { return false }
        return songs.contains { $0.id == current.id }
    }

    /// Set of song ids already part of this playlist (or the liked set
    /// when `.likedSongs`). The add-songs sheet hides these.
    private var alreadyInPlaylistIds: Set<String> {
        if isLikedSongs {
            return library.likedSongIds
        }
        return Set(currentPlaylist?.songIds ?? [])
    }

    /// Songs currently in the user's "Tus me gusta" surfaced under the
    /// add-songs sheet's `liked` tab.
    private var likedSongsList: [MockSong] {
        let liked = library.likedSongIds
        return MockMusicCatalog.songs.filter { liked.contains($0.id) }
    }

    // MARK: - Navigation

    private func handleBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    // MARK: - Hero / list actions

    private func handleMoreTap() {
        guard !isLikedSongs else { return }
        viewModel.isMoreSheetOpen = true
    }

    private func handlePlayPlaylist() {
        // Same playlist already loaded → behave as play/pause toggle.
        if let current = audio.currentSong, songs.contains(where: { $0.id == current.id }) {
            audio.toggle()
            return
        }
        // Otherwise load the first song with autoplay. No queue / autoplay-next yet.
        guard let first = songs.first else { return }
        audio.load(song: first, autoplay: true)
    }

    private func handleAddSongsTap() {
        guard !isLikedSongs else { return }
        viewModel.openAddSongsSheet()
    }

    private func handlePlaySong(_ song: MockSong) {
        if audio.currentSong?.id == song.id {
            audio.toggle()
            return
        }
        audio.load(song: song, autoplay: true)
    }

    /// Action heart on a row toggles the user's like for that song —
    /// same source of truth (`MockLibraryStore.likedSongIds`) for both
    /// flavors. Recommendations refresh because the exclusion list
    /// changes.
    private func handleToggleSongAction(_ song: MockSong) {
        library.toggleLike(songId: song.id)
        reloadRecommendations()
    }

    private func handleSongMenu(_ song: MockSong) {
        viewModel.openSongSheet(for: song)
    }

    private func handleSongTitleTap(_ song: MockSong) {
        navigationPath.append(.songDetail(id: song.id))
    }

    private func handleCoverTap() {
        guard !isLikedSongs else { return }
        viewModel.openEditSheet(
            seedingName: currentPlaylist?.name ?? "",
            description: currentPlaylist?.description
        )
    }

    private func handlePlayRecommended(_ song: MockSong) {
        if audio.currentSong?.id == song.id {
            audio.toggle()
            return
        }
        audio.load(song: song, autoplay: true)
    }

    /// "Add" tap inside a recommendation row. For liked songs, this
    /// toggles the like. For custom playlists, it appends the song.
    private func handleAddRecommended(_ song: MockSong) {
        if isLikedSongs {
            library.toggleLike(songId: song.id)
        } else if let id = customId {
            library.addSong(songId: song.id, toPlaylistId: id)
        }
        reloadRecommendations()
    }

    private func reloadRecommendations() {
        let exclude = Set(songs.map { $0.id })
        viewModel.reloadRecommendations(excluding: exclude)
    }

    // MARK: - More sheet actions

    /// Closes the more sheet first, then opens the add-songs sheet on
    /// the next runloop tick — SwiftUI dislikes presenting a fresh
    /// sheet while another is still dismissing.
    private func handleMoreAddSongs() {
        viewModel.isMoreSheetOpen = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            viewModel.openAddSongsSheet()
        }
    }

    private func handleMoreEditCover() {
        viewModel.isMoreSheetOpen = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            viewModel.openEditSheet(
                seedingName: currentPlaylist?.name ?? "",
                description: currentPlaylist?.description
            )
        }
    }

    private func handleTogglePrivacy() {
        guard let id = customId else {
            viewModel.isMoreSheetOpen = false
            return
        }
        library.togglePlaylistVisibility(id: id)
        viewModel.isMoreSheetOpen = false
    }

    private func handleDeleteRequested() {
        viewModel.isMoreSheetOpen = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            viewModel.isDeleteConfirmOpen = true
        }
    }

    private func handleDeleteConfirmed() {
        viewModel.isDeleteConfirmOpen = false
        guard let id = customId else { return }
        // Pop first, then delete: avoids one render cycle where the
        // detail screen would still be on-screen with `currentPlaylist`
        // already nil (which briefly flashes "Playlist · 0 canciones").
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
        library.deletePlaylist(id: id)
    }

    // MARK: - Edit sheet actions

    /// Persists the edited name + description. Empty / whitespace-only
    /// names fall back to the current name so the playlist never ends
    /// up nameless.
    private func handleEditSave() {
        guard let id = customId else {
            viewModel.closeEditSheet()
            return
        }
        let trimmedName = viewModel.editName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? (currentPlaylist?.name ?? "Playlist") : trimmedName
        let trimmedDesc = viewModel.editDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        library.setPlaylistIdentity(
            id: id,
            name: finalName,
            description: trimmedDesc.isEmpty ? nil : trimmedDesc
        )
        viewModel.closeEditSheet()
    }

    // MARK: - Add songs sheet actions

    /// Confirms the multi-select. Iterates the chosen ids and appends
    /// each via the dedicated `addSong` mutation so duplicates stay
    /// out of the playlist's `songIds`.
    private func handleAddSongsConfirm() {
        guard let id = customId else {
            viewModel.closeAddSongsSheet()
            return
        }
        for songId in viewModel.addSongsSelected {
            library.addSong(songId: songId, toPlaylistId: id)
        }
        viewModel.closeAddSongsSheet()
        reloadRecommendations()
    }
}

// MARK: - Preview

#Preview("PlaylistDetailContainer — Liked") {
    NavigationStack {
        PlaylistDetailContainer(
            kind: .likedSongs,
            audio: AudioPlayerService.shared,
            library: MockLibraryStore.shared,
            bottomInset: 120,
            navigationPath: .constant([])
        )
    }
    .preferredColorScheme(.dark)
}
