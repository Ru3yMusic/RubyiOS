// HomeListenNowRow.swift
// RubyTune — Presentation / Features / Home / Components
//
// One row inside the "Escuchar ahora" list. Mirrors the web's
// `listen-now-row`: leading play/pause, cover, title + artist, trailing
// 3-dot menu. Stateless — props in, callbacks out.

import SwiftUI

/// Compact horizontal row for a song in the "Escuchar ahora" list.
struct HomeListenNowRow: View {

    let song: MockSong
    let artistName: String
    let isCurrent: Bool
    let isPlaying: Bool
    let isLikedInline: Bool

    let onPlayTap: () -> Void
    let onTitleTap: () -> Void
    let onMenuTap: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            playButton
            cover
            VStack(alignment: .leading, spacing: 2) {
                titleRow
                Text(artistName)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: AppSpacing.sm)
            Button(action: onMenuTap) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Más opciones")
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .fill(isCurrent ? AppColors.brandRed.opacity(0.18) : Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .strokeBorder(
                    isCurrent ? AppColors.brandRedLight.opacity(0.6) : Color.clear,
                    lineWidth: 1
                )
        )
    }

    private var playButton: some View {
        Button(action: onPlayTap) {
            Image(systemName: (isCurrent && isPlaying) ? "pause.fill" : "play.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 36, height: 36)
                .background(AppColors.brandRed)
                .clipShape(Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel((isCurrent && isPlaying) ? "Pausar" : "Reproducir")
    }

    private var cover: some View {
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
    }

    private var titleRow: some View {
        HStack(spacing: AppSpacing.xs) {
            Button(action: onTitleTap) {
                Text(song.title)
                    .font(AppTypography.bodyDescription)
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
            }
            .buttonStyle(.pressable)

            if isLikedInline {
                Image(systemName: "heart.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColors.brandRedLight)
                    .accessibilityLabel("En Tus me gusta")
            }
        }
    }
}

#Preview {
    let song = MockMusicCatalog.songs.first!
    return VStack(spacing: 12) {
        HomeListenNowRow(
            song: song,
            artistName: "2pac",
            isCurrent: false,
            isPlaying: false,
            isLikedInline: false,
            onPlayTap: {},
            onTitleTap: {},
            onMenuTap: {}
        )
        HomeListenNowRow(
            song: song,
            artistName: "2pac",
            isCurrent: true,
            isPlaying: true,
            isLikedInline: true,
            onPlayTap: {},
            onTitleTap: {},
            onMenuTap: {}
        )
    }
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
