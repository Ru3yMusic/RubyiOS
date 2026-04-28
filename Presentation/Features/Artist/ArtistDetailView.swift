// ArtistDetailView.swift
// RubyTune — Presentation / Features / Artist
//
// PRESENTATIONAL Artist Detail screen — replicates the web's
// `artist-detail` flow on iOS. Four blocks: hero (photo + name +
// listeners label + Follow / Play), Popular (top tracks list),
// Discografía (album carousel), "A los fans también les gusta"
// (artist carousel).
//
// `ArtistSongRow` is private to this file — keeps the feature folder
// slim, matching the pattern in `PlaylistDetailView`. Album / artist
// cards are reused from `Home/Components/` so styling stays in sync.

import SwiftUI

/// Stateless Artist Detail surface.
struct ArtistDetailView: View {

    // MARK: - Hero

    let artistName: String
    let artistPhotoUrl: String
    let listenersLabel: String
    let isFollowed: Bool
    let isArtistPlaying: Bool
    let hasSongs: Bool

    // MARK: - Popular

    let songs: [MockSong]
    let songArtistName: (MockSong) -> String
    let durationLabel: (MockSong) -> String
    let isCurrentSong: (MockSong) -> Bool
    let isPlayingSong: (MockSong) -> Bool
    let isLikedSong: (MockSong) -> Bool

    // MARK: - Albums

    let albums: [MockAlbum]
    let albumArtistName: (MockAlbum) -> String
    let isAlbumPlaying: (MockAlbum) -> Bool

    // MARK: - Otros artistas

    let similarArtists: [MockArtist]
    let isSimilarArtistPlaying: (MockArtist) -> Bool
    let isSimilarArtistFollowed: (MockArtist) -> Bool

    // MARK: - Callbacks

    let onBack: () -> Void
    let onPlayArtist: () -> Void
    let onToggleFollow: () -> Void

    let onPlaySong: (MockSong) -> Void
    let onToggleLikeSong: (MockSong) -> Void
    let onSongMenu: (MockSong) -> Void
    let onSongTitleTap: (MockSong) -> Void

    let onAlbumTap: (MockAlbum) -> Void
    let onAlbumPlay: (MockAlbum) -> Void

    let onSimilarArtistTap: (MockArtist) -> Void
    let onSimilarArtistPlay: (MockArtist) -> Void
    let onSimilarArtistFollow: (MockArtist) -> Void

    // MARK: - Layout

    let bottomInset: CGFloat

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    hero
                    if hasSongs {
                        popularSection
                    }
                    if !albums.isEmpty {
                        albumsSection
                    }
                    if !similarArtists.isEmpty {
                        similarArtistsSection
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, bottomInset)
            }
            topBar
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Top bar

    private var topBar: some View {
        VStack {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.black.opacity(0.35)))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Volver")
                Spacer()
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.sm)
            Spacer()
        }
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: AppSpacing.md) {
            artistPhoto
                .padding(.top, AppSpacing.xxl)
            Text(artistName)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(listenersLabel)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
            heroControls
        }
        .frame(maxWidth: .infinity)
    }

    private var artistPhoto: some View {
        AsyncImage(url: URL(string: artistPhotoUrl)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: "person.fill")
                    .font(.system(size: 60, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.35))
            }
        }
        .frame(width: 200, height: 200)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color.white.opacity(0.15), lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 14, y: 6)
    }

    private var heroControls: some View {
        HStack(spacing: AppSpacing.md) {
            followPill
            Spacer()
            if hasSongs {
                playButton
            }
        }
        .padding(.top, AppSpacing.sm)
    }

    private var followPill: some View {
        Button(action: onToggleFollow) {
            Text(isFollowed ? "Siguiendo" : "Seguir")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.sm)
                .background(
                    Capsule().fill(
                        isFollowed ? AppColors.brandRed.opacity(0.4) : Color.clear
                    )
                )
                .overlay(
                    Capsule().strokeBorder(
                        isFollowed ? AppColors.brandRedLight : AppColors.outlineButtonBorder.opacity(0.6),
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isFollowed ? "Dejar de seguir" : "Seguir artista")
    }

    private var playButton: some View {
        Button(action: onPlayArtist) {
            Image(systemName: isArtistPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 56, height: 56)
                .background(AppColors.brandRed)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isArtistPlaying ? "Pausar artista" : "Reproducir artista")
    }

    // MARK: - Popular

    private var popularSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Popular",
                subtitle: "Las canciones más escuchadas de \(artistName)."
            )
            LazyVStack(spacing: AppSpacing.sm) {
                ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                    ArtistSongRow(
                        index: index + 1,
                        song: song,
                        durationLabel: durationLabel(song),
                        isCurrent: isCurrentSong(song),
                        isPlayingSong: isPlayingSong(song),
                        isLiked: isLikedSong(song),
                        onPlayTap: { onPlaySong(song) },
                        onLikeTap: { onToggleLikeSong(song) },
                        onMenuTap: { onSongMenu(song) },
                        onTitleTap: { onSongTitleTap(song) }
                    )
                }
            }
        }
    }

    // MARK: - Albums

    private var albumsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Discografía", subtitle: "Álbumes de \(artistName).")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(albums) { album in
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

    // MARK: - Similar artists

    private var similarArtistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "A los fans también les gusta",
                subtitle: "Otros artistas para descubrir."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.md) {
                    ForEach(similarArtists) { other in
                        HomeArtistCard(
                            artist: other,
                            isPlaying: isSimilarArtistPlaying(other),
                            isFollowed: isSimilarArtistFollowed(other),
                            onCardTap:   { onSimilarArtistTap(other) },
                            onPlayTap:   { onSimilarArtistPlay(other) },
                            onFollowTap: { onSimilarArtistFollow(other) }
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

// MARK: - Artist song row

/// Specific row for songs inside the "Popular" section. Mirrors the
/// shape of `PlaylistSongRow` (numeric index that becomes a play
/// indicator when active, cover, title, duration, heart, 3-dots) but
/// stays private to this file so the artist surface owns its layout.
private struct ArtistSongRow: View {

    let index: Int
    let song: MockSong
    let durationLabel: String
    let isCurrent: Bool
    let isPlayingSong: Bool
    let isLiked: Bool

    let onPlayTap: () -> Void
    let onLikeTap: () -> Void
    let onMenuTap: () -> Void
    let onTitleTap: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            indexButton
            cover
            Button(action: onTitleTap) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(isCurrent ? AppColors.brandRedLight : AppColors.primaryText)
                        .lineLimit(1)
                    Text(durationLabel)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Ver canción \(song.title)")
            Spacer(minLength: AppSpacing.xs)

            likeButton
            menuButton
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .fill(isCurrent ? AppColors.brandRed.opacity(0.18) : Color.white.opacity(0.04))
        )
    }

    private var indexButton: some View {
        Button(action: onPlayTap) {
            ZStack {
                if isCurrent && isPlayingSong {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColors.brandRedLight)
                } else if isCurrent {
                    Image(systemName: "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColors.brandRedLight)
                } else {
                    Text("\(index)")
                        .font(AppTypography.bodySmall.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)
                }
            }
            .frame(width: 28, height: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Reproducir")
    }

    private var cover: some View {
        AsyncImage(url: URL(string: song.coverUrl)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: "music.note")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.35))
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }

    private var likeButton: some View {
        Button(action: onLikeTap) {
            Image(systemName: isLiked ? "heart.fill" : "heart")
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(isLiked ? AppColors.brandRedLight : AppColors.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isLiked ? "Quitar de Tus me gusta" : "Guardar en Tus me gusta")
    }

    private var menuButton: some View {
        Button(action: onMenuTap) {
            Image(systemName: "ellipsis")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Más opciones")
    }
}
