// SongOptionsSheet.swift
// RubyTune — Presentation / Features / Home / Components
//
// Bottom sheet shown when the user taps the 3-dot menu on a song row.
// Mirrors the four options surfaced by the web `listen-now-row` menu:
//   1. Tus me gusta — toggle (filled / outline)
//   2. Agregar a playlist — placeholder until Playlists exist
//   3. Ir al artista — placeholder until Artist detail exists
//   4. Ir al álbum — placeholder until Album detail exists
//
// Stateless. Parent handles dismissal by toggling the sheet binding.

import SwiftUI

/// Compact options sheet for a single song.
struct SongOptionsSheet: View {

    let song: MockSong
    let artistName: String
    let isLiked: Bool

    let onToggleLike: () -> Void
    let onAddToPlaylist: () -> Void
    let onGoToArtist: () -> Void
    let onGoToAlbum: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.md)

            Divider().background(Color.white.opacity(0.08))

            VStack(spacing: 0) {
                row(
                    icon: isLiked ? "heart.fill" : "heart",
                    title: isLiked ? "Quitar de Tus me gusta" : "Guardar en Tus me gusta",
                    tint: isLiked ? AppColors.brandRedLight : AppColors.primaryText,
                    action: onToggleLike
                )
                row(
                    icon: "text.badge.plus",
                    title: "Agregar a playlist",
                    action: onAddToPlaylist
                )
                row(
                    icon: "music.mic",
                    title: "Ir al artista",
                    action: onGoToArtist
                )
                row(
                    icon: "square.stack",
                    title: "Ir al álbum",
                    action: onGoToAlbum
                )
            }
            .padding(.vertical, AppSpacing.sm)
        }
        .background(AppColors.primaryBackground)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppColors.primaryBackground)
    }

    // MARK: - Subviews

    private var header: some View {
        HStack(spacing: AppSpacing.md) {
            AsyncImage(url: URL(string: song.coverUrl)) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                ZStack {
                    Color.white.opacity(0.08)
                    Image(systemName: "music.note")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(AppColors.primaryText.opacity(0.35))
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(AppTypography.bodyDescription)
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                Text(artistName)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineLimit(1)
            }
            Spacer()
        }
    }

    private func row(
        icon: String,
        title: String,
        tint: Color = AppColors.primaryText,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(tint)
                    .frame(width: 28)
                Text(title)
                    .font(AppTypography.bodyDescription)
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }
}

#Preview {
    SongOptionsSheet(
        song: MockMusicCatalog.songs.first!,
        artistName: "2pac",
        isLiked: false,
        onToggleLike: {},
        onAddToPlaylist: {},
        onGoToArtist: {},
        onGoToAlbum: {}
    )
    .preferredColorScheme(.dark)
}
