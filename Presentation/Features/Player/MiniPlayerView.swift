// MiniPlayerView.swift
// RubyTune — Presentation / Features / Player
//
// Compact mini-player floating above the bottom tab bar. Reads its
// state directly from `AudioPlayerService` and `MockLibraryStore`
// (singletons) so it always reflects the truth no matter who triggered
// the change.
//
// Per spec: cover, title, artist, like, play/pause. No next/prev,
// shuffle, repeat, volume or scrub bar.

import SwiftUI

/// Floating mini player. Renders nothing when `audio.currentSong` is nil
/// — its parent should also gate visibility for layout reasons.
struct MiniPlayerView: View {

    let audio: AudioPlayerService
    let library: MockLibraryStore

    var body: some View {
        if let song = audio.currentSong {
            content(for: song)
        }
    }

    private func content(for song: MockSong) -> some View {
        let artistName = MockMusicCatalog.artist(id: song.artistId)?.name ?? "—"
        let isLiked = library.isLiked(songId: song.id)

        return HStack(spacing: AppSpacing.md) {
            cover(coverUrl: song.coverUrl)

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(AppTypography.bodyDescription.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                Text(artistName)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: AppSpacing.sm)

            likeButton(isLiked: isLiked, songId: song.id)
            playPauseButton
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .fill(Color(red: 0.18, green: 0.04, blue: 0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .strokeBorder(AppColors.brandRed.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 12, y: 4)
    }

    private func cover(coverUrl: String) -> some View {
        AsyncImage(url: URL(string: coverUrl)) { image in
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

    private func likeButton(isLiked: Bool, songId: String) -> some View {
        Button {
            library.toggleLike(songId: songId)
        } label: {
            Image(systemName: isLiked ? "heart.fill" : "heart")
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(isLiked ? AppColors.brandRedLight : AppColors.primaryText)
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(isLiked ? "Quitar de Tus me gusta" : "Guardar en Tus me gusta")
    }

    private var playPauseButton: some View {
        Button(action: audio.toggle) {
            Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 40, height: 40)
                .background(AppColors.brandRed)
                .clipShape(Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(audio.isPlaying ? "Pausar" : "Reproducir")
    }
}
