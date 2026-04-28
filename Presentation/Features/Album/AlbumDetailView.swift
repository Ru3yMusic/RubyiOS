// AlbumDetailView.swift
// RubyTune — Presentation / Features / Album
//
// PRESENTATIONAL Album Detail screen — replicates the web's
// `album-detail` flow on iOS. Three blocks: hero (cover + label "Álbum"
// + title + artist row + Play / Save), the album song list, and a
// "Más de [artista]" carousel that pushes a fresh AlbumDetail.
//
// `AlbumSongRow` is private to this file — keeps the Album feature
// folder slim, matching the pattern in `ArtistDetailView` and
// `PlaylistDetailView`.

import SwiftUI

/// Stateless Album Detail surface.
struct AlbumDetailView: View {

    // MARK: - Hero

    let albumTitle: String
    let albumCoverUrl: String
    let artistName: String
    let artistPhotoUrl: String?
    let metaLabel: String
    let isAlbumPlaying: Bool
    let isAlbumSaved: Bool
    let hasSongs: Bool

    // MARK: - Songs

    let songs: [MockSong]
    let songArtistName: (MockSong) -> String
    let durationLabel: (MockSong) -> String
    let isCurrentSong: (MockSong) -> Bool
    let isPlayingSong: (MockSong) -> Bool
    let isLikedSong: (MockSong) -> Bool

    // MARK: - Related albums

    let relatedAlbums: [MockAlbum]
    let relatedAlbumArtistName: (MockAlbum) -> String
    let isRelatedAlbumPlaying: (MockAlbum) -> Bool

    // MARK: - Callbacks

    let onBack: () -> Void
    let onPlayAlbum: () -> Void
    let onToggleSave: () -> Void
    let onArtistTap: () -> Void

    let onPlaySong: (MockSong) -> Void
    let onToggleLikeSong: (MockSong) -> Void
    let onSongMenu: (MockSong) -> Void
    let onSongTitleTap: (MockSong) -> Void

    let onRelatedAlbumTap: (MockAlbum) -> Void
    let onRelatedAlbumPlay: (MockAlbum) -> Void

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
                        songsSection
                    } else {
                        emptyBlock
                    }
                    if !relatedAlbums.isEmpty {
                        relatedAlbumsSection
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
            albumCover
                .padding(.top, AppSpacing.xxl)
            Text("Álbum")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText)
                .textCase(.uppercase)
            Text(albumTitle)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            artistRow
            heroControls
        }
        .frame(maxWidth: .infinity)
    }

    private var albumCover: some View {
        AsyncImage(url: URL(string: albumCoverUrl)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: "square.stack")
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

    private var artistRow: some View {
        HStack(spacing: AppSpacing.sm) {
            UserAvatarView(urlString: artistPhotoUrl, iconSize: 14)
                .frame(width: 28, height: 28)
                .clipShape(Circle())
            Button(action: onArtistTap) {
                Text(artistName)
                    .font(AppTypography.bodySmall.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Ir al artista")
            Text("·")
                .foregroundStyle(AppColors.secondaryText)
            Text(metaLabel)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .padding(.horizontal, AppSpacing.sm)
    }

    private var heroControls: some View {
        HStack(spacing: AppSpacing.md) {
            savePill
            Spacer()
            if hasSongs {
                playButton
            }
        }
        .padding(.top, AppSpacing.sm)
    }

    private var savePill: some View {
        Button(action: onToggleSave) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: isAlbumSaved ? "checkmark.circle.fill" : "plus.circle")
                    .font(.system(size: 16, weight: .regular))
                Text(isAlbumSaved ? "Guardado" : "Guardar")
                    .font(AppTypography.bodySmall.weight(.semibold))
            }
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .background(
                Capsule().fill(
                    isAlbumSaved ? AppColors.brandRed.opacity(0.4) : Color.clear
                )
            )
            .overlay(
                Capsule().strokeBorder(
                    isAlbumSaved ? AppColors.brandRedLight : AppColors.outlineButtonBorder.opacity(0.6),
                    lineWidth: 1
                )
            )
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isAlbumSaved ? "Quitar de tu biblioteca" : "Guardar álbum")
    }

    private var playButton: some View {
        Button(action: onPlayAlbum) {
            Image(systemName: isAlbumPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 56, height: 56)
                .background(AppColors.brandRed)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isAlbumPlaying ? "Pausar álbum" : "Reproducir álbum")
    }

    // MARK: - Songs

    private var songsSection: some View {
        LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
            ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                AlbumSongRow(
                    index: index + 1,
                    song: song,
                    artistName: songArtistName(song),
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

    // MARK: - Empty state (album with no tracks loaded)

    private var emptyBlock: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: "music.note")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.6))
            Text("Aún no hay canciones en este álbum")
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            Text("Cuando se publiquen aparecerán aquí.")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
    }

    // MARK: - Related albums ("Más de [artista]")

    private var relatedAlbumsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: "Más de \(artistName)",
                subtitle: "Otros álbumes del mismo artista."
            )
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppSpacing.md) {
                    ForEach(relatedAlbums) { album in
                        HomeAlbumCard(
                            album: album,
                            artistName: relatedAlbumArtistName(album),
                            isPlaying: isRelatedAlbumPlaying(album),
                            onCardTap: { onRelatedAlbumTap(album) },
                            onPlayTap: { onRelatedAlbumPlay(album) }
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

// MARK: - Album song row

/// Row used inside the album track list. Mirrors `ArtistSongRow` /
/// `PlaylistSongRow` (numeric index that becomes a play indicator when
/// active, cover, title, duration, heart, 3-dots) but stays private so
/// the Album surface owns its layout.
private struct AlbumSongRow: View {

    let index: Int
    let song: MockSong
    let artistName: String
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
                        .truncationMode(.tail)
                    Text(artistName)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Ver canción \(song.title)")
            Spacer(minLength: AppSpacing.xs)

            Text(durationLabel)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)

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
