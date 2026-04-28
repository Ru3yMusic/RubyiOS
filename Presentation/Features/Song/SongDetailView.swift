// SongDetailView.swift
// RubyTune — Presentation / Features / Song
//
// PRESENTATIONAL Song Detail screen — replicates the web's `song-detail`
// flow on iOS. Five blocks: hero (cover + label "Canción" + title +
// artist/album/year/duration/playCount meta-row), actions (big red
// play / like / 3-dots), lyrics with show-more/less, artist card, and
// the album section with a short song list when `albumId` is present.
//
// `SongAlbumRow` is private to this file — keeps the Song feature
// folder slim, matching the pattern in `AlbumSongRow` / `ArtistSongRow`
// / `PlaylistSongRow`.

import SwiftUI

/// Stateless Song Detail surface.
struct SongDetailView: View {

    // MARK: - Hero

    let songTitle: String
    let songCoverUrl: String
    let artistName: String
    let artistPhotoUrl: String?
    let albumTitle: String?
    let releaseYearLabel: String?
    let durationLabelHero: String
    let playCountLabel: String?

    // MARK: - Actions

    let isCurrentSongPlaying: Bool
    let isCurrentSongLiked: Bool

    // MARK: - Lyrics

    let hasLyrics: Bool
    let hasLongLyrics: Bool
    let showFullLyrics: Bool
    let visibleLyricsLines: [String]

    // MARK: - Artist card

    let isArtistFollowed: Bool

    // MARK: - Album section

    let hasAlbumSection: Bool
    let albumCoverUrl: String?
    let albumSongs: [MockSong]
    let albumSongDurationLabel: (MockSong) -> String
    let isAlbumSongCurrent: (MockSong) -> Bool
    let isAlbumSongPlaying: (MockSong) -> Bool

    // MARK: - Callbacks

    let onBack: () -> Void
    let onPlayCurrent: () -> Void
    let onToggleLikeCurrent: () -> Void
    let onMenuCurrent: () -> Void

    let onToggleLyrics: () -> Void

    let onArtistTap: () -> Void
    let onToggleFollowArtist: () -> Void

    let onAlbumHeaderTap: () -> Void
    let onAlbumSongTap: (MockSong) -> Void

    // MARK: - Layout

    let bottomInset: CGFloat

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    hero
                    actions
                    lyricsSection
                    artistCard
                    if hasAlbumSection {
                        albumSection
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
                        .frame(width: 44, height: 44)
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
            songCover
                .padding(.top, AppSpacing.xxl)
            Text("Canción")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText)
                .textCase(.uppercase)
            Text(songTitle)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            metaRow
        }
        .frame(maxWidth: .infinity)
    }

    private var songCover: some View {
        AsyncImage(url: URL(string: songCoverUrl)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: "music.note")
                    .font(.system(size: 60, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.35))
            }
        }
        .frame(width: 220, height: 220)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 14, y: 6)
    }

    private var metaRow: some View {
        // Up to 5 chips (artist • album • year • duration • playCount).
        // On narrow screens (iPhone SE) the row would overflow the safe
        // area; wrap in a horizontal ScrollView so the user can pan
        // instead of losing content. When everything fits the scroll
        // is invisible and the row reads as a normal centered line.
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.xs) {
                UserAvatarView(urlString: artistPhotoUrl, iconSize: 12)
                    .frame(width: 22, height: 22)
                    .clipShape(Circle())

                Button(action: onArtistTap) {
                    Text(artistName)
                        .font(AppTypography.bodySmall.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Ir al artista")

                if let album = albumTitle, !album.isEmpty {
                    dot
                    Text(album)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                if let year = releaseYearLabel {
                    dot
                    Text(year)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                }
                dot
                Text(durationLabelHero)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                if let plays = playCountLabel {
                    dot
                    Text(plays)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    private var dot: some View {
        Text("·")
            .font(AppTypography.bodySmall)
            .foregroundStyle(AppColors.secondaryText)
    }

    // MARK: - Actions row

    private var actions: some View {
        HStack(spacing: AppSpacing.lg) {
            playButton
            likeButton
            menuButton
            Spacer()
        }
        .padding(.horizontal, AppSpacing.sm)
    }

    private var playButton: some View {
        Button(action: onPlayCurrent) {
            Image(systemName: isCurrentSongPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 56, height: 56)
                .background(AppColors.brandRed)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isCurrentSongPlaying ? "Pausar canción" : "Reproducir canción")
    }

    private var likeButton: some View {
        Button(action: onToggleLikeCurrent) {
            Image(systemName: isCurrentSongLiked ? "heart.fill" : "heart")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(isCurrentSongLiked ? AppColors.brandRedLight : AppColors.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isCurrentSongLiked ? "Quitar de Tus me gusta" : "Guardar en Tus me gusta")
    }

    private var menuButton: some View {
        Button(action: onMenuCurrent) {
            Image(systemName: "ellipsis")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Más opciones")
    }

    // MARK: - Lyrics

    @ViewBuilder
    private var lyricsSection: some View {
        if hasLyrics {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HomeSectionHeader(title: "Letras", subtitle: nil)
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    ForEach(Array(visibleLyricsLines.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(AppTypography.bodyDescription)
                            .foregroundStyle(AppColors.primaryText.opacity(0.92))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if hasLongLyrics {
                    Button(action: onToggleLyrics) {
                        Text(showFullLyrics ? "Mostrar menos" : "Mostrar más")
                            .font(AppTypography.bodySmall.weight(.semibold))
                            .foregroundStyle(AppColors.primaryText)
                            .padding(.horizontal, AppSpacing.lg)
                            .padding(.vertical, AppSpacing.sm)
                            .background(Capsule().fill(Color.white.opacity(0.10)))
                            .overlay(
                                Capsule().strokeBorder(
                                    AppColors.outlineButtonBorder.opacity(0.4),
                                    lineWidth: 1
                                )
                            )
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.pressable)
                }
            }
        } else {
            emptyLyrics
        }
    }

    private var emptyLyrics: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Letras", subtitle: nil)
            VStack(spacing: AppSpacing.sm) {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.6))
                Text("Letra no disponible por ahora")
                    .font(AppTypography.bodyDescription.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                Text("La estamos buscando. Vuelve más tarde.")
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
        }
    }

    // MARK: - Artist card

    private var artistCard: some View {
        Button(action: onArtistTap) {
            HStack(spacing: AppSpacing.md) {
                UserAvatarView(urlString: artistPhotoUrl, iconSize: 22)
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("ARTISTA")
                        .font(AppTypography.caption.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)
                    Text(artistName)
                        .font(AppTypography.titleMedium)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer()
                followButton
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Ir al artista \(artistName)")
    }

    private var followButton: some View {
        Button(action: onToggleFollowArtist) {
            Text(isArtistFollowed ? "Siguiendo" : "Seguir")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.sm)
                .background(
                    Capsule().fill(
                        isArtistFollowed ? AppColors.brandRed.opacity(0.4) : Color.clear
                    )
                )
                .overlay(
                    Capsule().strokeBorder(
                        isArtistFollowed ? AppColors.brandRedLight : AppColors.outlineButtonBorder.opacity(0.6),
                        lineWidth: 1
                    )
                )
                .frame(minHeight: 36)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isArtistFollowed ? "Dejar de seguir" : "Seguir artista")
    }

    // MARK: - Album section

    private var albumSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            albumHeader
            LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
                ForEach(Array(albumSongs.enumerated()), id: \.element.id) { index, song in
                    SongAlbumRow(
                        index: index + 1,
                        song: song,
                        durationLabel: albumSongDurationLabel(song),
                        isCurrent: isAlbumSongCurrent(song),
                        isPlayingSong: isAlbumSongPlaying(song),
                        onTap: { onAlbumSongTap(song) }
                    )
                }
            }
        }
    }

    private var albumHeader: some View {
        Button(action: onAlbumHeaderTap) {
            HStack(spacing: AppSpacing.md) {
                AsyncImage(url: URL(string: albumCoverUrl ?? songCoverUrl)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "square.stack")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(AppColors.primaryText.opacity(0.35))
                    }
                }
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("DEL ÁLBUM")
                        .font(AppTypography.caption.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)
                    Text(albumTitle ?? "Álbum")
                        .font(AppTypography.titleMedium)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Ir al álbum")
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

// MARK: - Song album row

/// Compact row used inside the Song Detail's album section. The whole
/// row is tappable and triggers `onTap` (which the Container wires to
/// load/toggle the song in the audio player). Index becomes a play
/// indicator when active.
private struct SongAlbumRow: View {

    let index: Int
    let song: MockSong
    let durationLabel: String
    let isCurrent: Bool
    let isPlayingSong: Bool

    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: AppSpacing.md) {
                indexCell
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(isCurrent ? AppColors.brandRedLight : AppColors.primaryText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer(minLength: AppSpacing.xs)
                Text(durationLabel)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.secondaryText)
            }
            .padding(.horizontal, AppSpacing.sm)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(isCurrent ? AppColors.brandRed.opacity(0.18) : Color.white.opacity(0.04))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isPlayingSong ? "Pausar \(song.title)" : "Reproducir \(song.title)")
    }

    private var indexCell: some View {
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
    }
}
