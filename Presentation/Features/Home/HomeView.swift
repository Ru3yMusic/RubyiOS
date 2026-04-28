// HomeView.swift
// RubyTune — Presentation / Features / Home
//
// PRESENTATIONAL Home screen. Renders the top bar (avatar + Todas /
// Música tabs) and either the three feed sections ("Escuchar ahora",
// "Álbumes para Ti", "Artistas recomendados") or a "Próximamente"
// placeholder when the Música tab is active.
//
// Pure props-in / callbacks-out. The Container resolves all dynamic
// state (currently-playing song, like / follow flags) and passes the
// minimum each row needs.

import SwiftUI

/// Stateless Home feed surface. Generic over the view rendered when
/// the upper tab is "Música" so the parent container can plug in any
/// concrete view (today: `MusicContainer`) without coupling Home to it.
struct HomeView<MusicContent: View>: View {

    // MARK: - Top bar

    let avatarUrl: String?
    @Binding var selectedTopTab: HomeTopTab
    let onAvatarTap: () -> Void

    // MARK: - Sections

    let listenNowSongs: [MockSong]
    let albumsForYou: [MockAlbum]
    let recommendedArtists: [MockArtist]

    // MARK: - Lookups

    let artistName: (MockSong) -> String
    let albumArtistName: (MockAlbum) -> String

    // MARK: - State per item

    let isCurrentSong: (MockSong) -> Bool
    let isPlaying: Bool
    let isLikedInline: (MockSong) -> Bool
    let isAlbumPlaying: (MockAlbum) -> Bool
    let isArtistPlaying: (MockArtist) -> Bool
    let isFollowed: (MockArtist) -> Bool

    // MARK: - Callbacks

    let onSongPlay: (MockSong) -> Void
    let onSongTitleTap: (MockSong) -> Void
    let onSongMenu: (MockSong) -> Void
    let onAlbumTap: (MockAlbum) -> Void
    let onAlbumPlay: (MockAlbum) -> Void
    let onArtistTap: (MockArtist) -> Void
    let onArtistPlay: (MockArtist) -> Void
    let onArtistFollow: (MockArtist) -> Void

    // MARK: - Layout knobs

    /// Bottom padding reserved for the floating mini player + tab bar.
    /// Provided by the Container so HomeView stays decoupled from the
    /// chrome that surrounds it.
    let bottomInset: CGFloat

    /// View rendered inside the existing ScrollView when the upper tab
    /// is "Música". Wrapped by the same `bottomInset` padding so the
    /// last item never sits behind the mini player.
    let musicContent: () -> MusicContent

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(spacing: 0) {
                HomeTopBar(
                    avatarUrl: avatarUrl,
                    selectedTab: $selectedTopTab,
                    onAvatarTap: onAvatarTap
                )

                ScrollView(showsIndicators: false) {
                    Group {
                        switch selectedTopTab {
                        case .all:   feedContent
                        case .music: musicContent()
                        }
                    }
                    .padding(.bottom, bottomInset)
                }
            }
        }
    }

    // MARK: - Feed sections

    private var feedContent: some View {
        VStack(spacing: AppSpacing.xl) {
            listenNowSection
            albumsSection
            artistsSection
        }
        .padding(.top, AppSpacing.md)
        .padding(.horizontal, AppSpacing.md)
    }

    private var listenNowSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Escuchar ahora",
                subtitle: "Explora canciones basadas en tu vibra del momento."
            )
            VStack(spacing: AppSpacing.sm) {
                ForEach(listenNowSongs) { song in
                    HomeListenNowRow(
                        song: song,
                        artistName: artistName(song),
                        isCurrent: isCurrentSong(song),
                        isPlaying: isPlaying,
                        isLikedInline: isLikedInline(song),
                        onPlayTap: { onSongPlay(song) },
                        onTitleTap: { onSongTitleTap(song) },
                        onMenuTap:  { onSongMenu(song) }
                    )
                }
            }
        }
    }

    private var albumsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Álbumes para Ti",
                subtitle: "Descubre álbumes que encajan con tu estilo."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(albumsForYou) { album in
                        HomeAlbumCard(
                            album: album,
                            artistName: albumArtistName(album),
                            isPlaying: isAlbumPlaying(album),
                            onCardTap: { onAlbumTap(album) },
                            onPlayTap: { onAlbumPlay(album) }
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.xs)
            }
        }
    }

    private var artistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Artistas recomendados",
                subtitle: "Sigue nuevos talentos según tus gustos actuales."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(recommendedArtists) { artist in
                        HomeArtistCard(
                            artist: artist,
                            isPlaying: isArtistPlaying(artist),
                            isFollowed: isFollowed(artist),
                            onCardTap:   { onArtistTap(artist) },
                            onPlayTap:   { onArtistPlay(artist) },
                            onFollowTap: { onArtistFollow(artist) }
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.xs)
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: AppColors.registerGradientTop,      location: 0.00),
                Gradient.Stop(color: AppColors.registerGradientUpperMid, location: 0.06),
                Gradient.Stop(color: AppColors.registerGradientLowerMid, location: 0.75),
                Gradient.Stop(color: AppColors.registerGradientBottom,   location: 1.00)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
