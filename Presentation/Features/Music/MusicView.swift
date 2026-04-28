// MusicView.swift
// RubyTune — Presentation / Features / Music
//
// PRESENTATIONAL view for the Music tab. Lives inside Home's existing
// ScrollView when `selectedTopTab == .music`, so this view intentionally
// has NO ScrollView and NO background — it inherits Home's gradient and
// is wrapped by Home's bottom padding. That keeps the visual continuity
// when switching between Todas / Música.
//
// Pure props-in / callbacks-out. Reuses `HomeListenNowRow`,
// `HomeAlbumCard`, `HomeArtistCard` and `HomeSectionHeader` so there's
// no duplicate styling between Home and Music.

import SwiftUI

/// Stateless Music feed surface, designed to be embedded inside Home.
struct MusicView: View {

    // MARK: - Sections

    let popularSongs: [MockSong]
    let featuredAlbums: [MockAlbum]
    let artists: [MockArtist]
    let recommendedSongs: [MockSong]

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

    // MARK: - Body

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            popularSongsSection
            featuredAlbumsSection
            artistsSection
            recommendedSection
        }
        .padding(.top, AppSpacing.md)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Sections

    private var popularSongsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Canciones populares",
                subtitle: "Lo más escuchado en RubyTune."
            )
            VStack(spacing: AppSpacing.sm) {
                ForEach(popularSongs) { song in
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

    private var featuredAlbumsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Álbumes destacados",
                subtitle: "Selección curada para tu vibra."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(featuredAlbums) { album in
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
                title: "Artistas",
                subtitle: "Voces que están sonando."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(artists) { artist in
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

    private var recommendedSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Recomendado para ti",
                subtitle: "Una mezcla pensada según tu actividad."
            )
            VStack(spacing: AppSpacing.sm) {
                ForEach(recommendedSongs) { song in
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
}
