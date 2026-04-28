// MainCoordinator.swift
// RubyTune — Presentation / Features / Main
//
// Root view of the logged-in app. Mounted by `AuthCoordinator` from
// the `.home(playerSeed:)` route. Owns:
//   - The bottom tab selection.
//   - The side drawer overlay state.
//   - The shared `AudioPlayerService` and `MockLibraryStore` references.
//   - Sign-out: clears the active session, resets the player and pops
//     `AuthCoordinator` back to its root.
//
// On first appearance, hands the initial `PlayerSeed` to the audio
// player and tells the library store which user's data to load.

import SwiftUI

/// Logged-in scaffold: tabs at the bottom, mini player floating above
/// them, drawer that slides in from the leading edge.
struct MainCoordinator: View {

    // MARK: - Inputs

    let initialPlayerSeed: PlayerSeed

    /// Binding to `AuthCoordinator`'s navigation path so sign-out can
    /// pop everything back to the welcome screen.
    @Binding var authNavigationPath: [AuthRoute]

    // MARK: - State

    @State private var selectedTab: MainTab = .home
    @State private var isDrawerOpen: Bool = false
    @State private var didLoadSeed: Bool = false

    /// Whether the Profile overlay is currently mounted above the
    /// active tab content. Owned here so a tab switch can dismiss it.
    @State private var isProfileOpen: Bool = false

    /// Internal navigation path for Profile pushes (Playlist Detail).
    /// Reuses `LibraryRoute` since the only destination shape is the
    /// same — no need for a parallel route enum.
    @State private var profilePath: [LibraryRoute] = []

    /// Whether the Search modal sheet is presented. Triggered by the
    /// tab bar's "Buscar" button via `onSearchTap`.
    @State private var isSearchModalOpen: Bool = false

    private let audio = AudioPlayerService.shared
    private let library = MockLibraryStore.shared

    // MARK: - Layout knobs

    /// Approximate height of the floating mini player + tab bar combo.
    /// Used by `HomeContainer` to add bottom padding so the last item
    /// in the feed isn't hidden behind the chrome.
    private var bottomReservedHeight: CGFloat {
        audio.currentSong != nil ? 132 : 64
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if isProfileOpen {
                profileOverlay
                    .transition(.move(edge: .trailing))
            }

            bottomChrome
                .frame(maxWidth: .infinity)

            if isDrawerOpen {
                drawerOverlay
                    .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .ignoresSafeArea(.keyboard)
        .onAppear(perform: handleOnAppear)
        .onChange(of: selectedTab) { _, _ in
            // Switching tabs from the bar should close any drawer-spawned
            // overlay so the user lands on the chosen tab cleanly.
            if isProfileOpen {
                withAnimation(.easeInOut(duration: 0.2)) { isProfileOpen = false }
            }
        }
        .sheet(isPresented: $isSearchModalOpen) {
            SearchModalView(
                audio: audio,
                onClose: { isSearchModalOpen = false }
            )
        }
    }

    // MARK: - Tab content

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .home:
            HomeContainer(
                initialPlayerSeed: initialPlayerSeed,
                audio: audio,
                library: library,
                onAvatarTap: { withAnimation(.easeInOut(duration: 0.2)) { isDrawerOpen = true } },
                bottomInset: bottomReservedHeight
            )
        case .search:
            SearchPlaceholderView()
        case .library:
            LibraryContainer(
                audio: audio,
                library: library,
                onAvatarTap: { withAnimation(.easeInOut(duration: 0.2)) { isDrawerOpen = true } },
                bottomInset: bottomReservedHeight
            )
        case .create:
            CreatePlaceholderView()
        }
    }

    // MARK: - Mini player + tab bar

    private var bottomChrome: some View {
        VStack(spacing: 0) {
            if audio.currentSong != nil {
                MiniPlayerView(audio: audio, library: library)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.bottom, AppSpacing.xs)
            }
            MainTabBar(
                selected: $selectedTab,
                onSearchTap: { isSearchModalOpen = true }
            )
        }
    }

    // MARK: - Profile overlay

    /// Profile renders as a sibling layer above `tabContent` and below
    /// `bottomChrome` in the parent ZStack — the mini player and tab
    /// bar stay visible while Profile is on screen. Has its own
    /// `NavigationStack` so tapping a public playlist pushes
    /// `PlaylistDetailContainer` inside the overlay without affecting
    /// any other tab's navigation state.
    private var profileOverlay: some View {
        NavigationStack(path: $profilePath) {
            ProfileContainer(
                library: library,
                bottomInset: bottomReservedHeight,
                onBack: handleProfileClose,
                navigationPath: $profilePath
            )
            .navigationDestination(for: LibraryRoute.self) { route in
                switch route {
                case .playlistDetail(let kind):
                    PlaylistDetailContainer(
                        kind: kind,
                        audio: audio,
                        library: library,
                        bottomInset: bottomReservedHeight,
                        navigationPath: $profilePath
                    )
                case .artistDetail(let id):
                    ArtistDetailContainer(
                        artistId: id,
                        audio: audio,
                        library: library,
                        bottomInset: bottomReservedHeight,
                        navigationPath: $profilePath
                    )
                case .albumDetail(let id):
                    AlbumDetailContainer(
                        albumId: id,
                        audio: audio,
                        library: library,
                        bottomInset: bottomReservedHeight,
                        navigationPath: $profilePath
                    )
                case .songDetail(let id):
                    SongDetailContainer(
                        songId: id,
                        audio: audio,
                        library: library,
                        bottomInset: bottomReservedHeight,
                        navigationPath: $profilePath
                    )
                }
            }
        }
        .background(AppColors.primaryBackground.ignoresSafeArea())
    }

    // MARK: - Drawer

    private var drawerOverlay: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { closeDrawer() }

            SideDrawerView(
                userName:  MockAuthStore.shared.currentUser?.displayName,
                userEmail: MockAuthStore.shared.currentUser?.email,
                avatarUrl: MockAuthStore.shared.currentUser?.resolvedProfilePhotoUrl,
                onClose: closeDrawer,
                onProfileTap: handleProfileTap,
                onLibraryTap: handleLibraryTap,
                onSignOutTap: handleSignOut
            )
            .frame(maxWidth: 300)
            .frame(maxHeight: .infinity)
            .background(AppColors.primaryBackground)
            .ignoresSafeArea(edges: .vertical)
            .transition(.move(edge: .leading))
        }
    }

    // MARK: - Lifecycle

    private func handleOnAppear() {
        // Point the library store at the active user's namespace.
        library.switchUser(userId: MockAuthStore.shared.currentUser?.id)

        // Load the seed song just once per coordinator instance.
        guard !didLoadSeed else { return }
        didLoadSeed = true

        if let song = MockMusicCatalog.song(id: initialPlayerSeed.songId) {
            audio.load(song: song, autoplay: initialPlayerSeed.shouldPlay)
        }
    }

    // MARK: - Drawer actions

    private func closeDrawer() {
        withAnimation(.easeInOut(duration: 0.2)) { isDrawerOpen = false }
    }

    private func handleProfileTap() {
        closeDrawer()
        profilePath.removeAll()
        withAnimation(.easeInOut(duration: 0.25)) { isProfileOpen = true }
    }

    private func handleProfileClose() {
        withAnimation(.easeInOut(duration: 0.25)) { isProfileOpen = false }
    }

    private func handleLibraryTap() {
        closeDrawer()
        selectedTab = .library
    }

    private func handleSignOut() {
        audio.reset()
        MockAuthStore.shared.signOut()
        library.switchUser(userId: nil)
        closeDrawer()
        isProfileOpen = false
        isSearchModalOpen = false
        profilePath.removeAll()
        // Pop `AuthCoordinator` back to its root (LoginContainer).
        authNavigationPath.removeAll()
    }
}

// MARK: - Preview

#Preview("MainCoordinator — Live") {
    struct Wrapper: View {
        @State private var path: [AuthRoute] = []
        var body: some View {
            NavigationStack(path: $path) {
                MainCoordinator(
                    initialPlayerSeed: PlayerSeed(
                        songId: "2pac-all-eyez-on-me",
                        shouldPlay: false
                    ),
                    authNavigationPath: $path
                )
            }
        }
    }
    return Wrapper()
        .preferredColorScheme(.dark)
}
