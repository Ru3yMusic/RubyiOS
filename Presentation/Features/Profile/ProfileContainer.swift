// ProfileContainer.swift
// RubyTune — Presentation / Features / Profile
//
// CONTAINER for the Profile screen reached from the side drawer. Owns
// `ProfileViewModel`, reads the active user from `MockAuthStore` and
// the public-playlists / followed-artists slices from
// `MockLibraryStore`. Hosts the "Detalles del perfil" sheet and pushes
// `PlaylistDetailContainer` via the parent's `[LibraryRoute]` path
// when the user taps a public playlist.
//
// MainCoordinator mounts this container as an overlay between the tab
// content and the bottom chrome — mini player + tab bar stay visible
// while Profile is on screen.

import SwiftUI

/// Container that wires `ProfileViewModel`, `MockAuthStore` and
/// `MockLibraryStore` to the stateless `ProfileView`, and presents
/// the "Detalles del perfil" edit sheet.
struct ProfileContainer: View {

    // MARK: - Inputs from MainCoordinator

    let library: MockLibraryStore
    let bottomInset: CGFloat
    let onBack: () -> Void

    /// Internal navigation path for Profile pushes (Playlist Detail).
    /// Reuses `LibraryRoute` so `PlaylistDetailContainer` works without
    /// any modification — same shape, same destinations.
    @Binding var navigationPath: [LibraryRoute]

    // MARK: - State

    @State private var viewModel = ProfileViewModel()

    // MARK: - Body

    var body: some View {
        // Pin observation: closures inside subviews read these stores
        // lazily, so the container needs to "see" them directly to
        // re-render when likes / playlists / follows mutate.
        let _ = library.playlists
        let _ = library.followedArtistIds

        return ProfileView(
            displayName: displayName,
            avatarUrl: viewModel.currentUser?.resolvedProfilePhotoUrl,
            publicPlaylistsCount: publicPlaylists.count,
            publicPlaylists: publicPlaylists,
            followedArtists: followedArtists,
            ownerName: displayName,
            onBack: onBack,
            onAvatarTap: { viewModel.openEditSheet() },
            onPlaylistTap: handlePlaylistTap(_:),
            onArtistTap: handleArtistTap(_:),
            bottomInset: bottomInset
        )
        .onAppear { viewModel.loadUser() }
        .sheet(isPresented: Binding(
            get: { viewModel.isEditOpen },
            set: { viewModel.isEditOpen = $0 }
        )) {
            EditProfileSheet(
                avatarUrl: viewModel.editPhotoUrl,
                name: Binding(
                    get: { viewModel.editName },
                    set: { viewModel.editName = $0 }
                ),
                photoUrl: Binding(
                    get: { viewModel.editPhotoUrl },
                    set: { viewModel.editPhotoUrl = $0 }
                ),
                onPickPhoto: { /* TODO: real PhotoPicker */ },
                onClearPhoto: { viewModel.clearEditPhoto() },
                onSave:    { viewModel.applyEdit() },
                onCancel:  { viewModel.closeEditSheet() }
            )
        }
    }

    // MARK: - Resolved data

    private var displayName: String {
        viewModel.currentUser?.displayName ?? "RubyTune"
    }

    private var publicPlaylists: [MockPlaylist] {
        library.playlists
            .filter { $0.visibility == .public }
            .sorted { $0.createdAt > $1.createdAt }
    }

    private var followedArtists: [MockArtist] {
        let ids = library.followedArtistIds
        return MockMusicCatalog.artists.filter { ids.contains($0.id) }
    }

    // MARK: - Actions

    private func handlePlaylistTap(_ playlist: MockPlaylist) {
        navigationPath.append(.playlistDetail(.custom(id: playlist.id)))
    }

    private func handleArtistTap(_ artist: MockArtist) {
        navigationPath.append(.artistDetail(id: artist.id))
    }
}

// MARK: - Preview

#Preview("ProfileContainer — Live") {
    struct Wrapper: View {
        @State private var path: [LibraryRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                ProfileContainer(
                    library: MockLibraryStore.shared,
                    bottomInset: 120,
                    onBack: {},
                    navigationPath: $path
                )
            }
        }
    }
    return Wrapper().preferredColorScheme(.dark)
}
