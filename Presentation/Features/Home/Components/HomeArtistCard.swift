// HomeArtistCard.swift
// RubyTune — Presentation / Features / Home / Components
//
// Artist card used by the "Artistas recomendados" carousel. Circular
// photo with a play/pause overlay, name underneath, and a small Seguir /
// Siguiendo pill below the name. Stateless.

import SwiftUI

/// Card-style tile for an artist in the Home recommendations carousel.
struct HomeArtistCard: View {

    let artist: MockArtist
    let isPlaying: Bool
    let isFollowed: Bool

    let onCardTap: () -> Void
    let onPlayTap: () -> Void
    let onFollowTap: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            photo
            Text(artist.name)
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .onTapGesture(perform: onCardTap)
            followPill
        }
        .frame(width: 130)
    }

    private var photo: some View {
        ZStack(alignment: .bottomTrailing) {
            AsyncImage(url: URL(string: artist.photoUrl)) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                ZStack {
                    Color.white.opacity(0.08)
                    Image(systemName: "person.fill")
                        .font(.system(size: 44, weight: .regular))
                        .foregroundStyle(AppColors.primaryText.opacity(0.35))
                }
            }
            .frame(width: 120, height: 120)
            .clipShape(Circle())
            .contentShape(Circle())
            .onTapGesture(perform: onCardTap)

            Button(action: onPlayTap) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 36, height: 36)
                    .background(AppColors.brandRed)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(isPlaying ? "Pausar artista" : "Reproducir artista")
        }
    }

    private var followPill: some View {
        Button(action: onFollowTap) {
            Text(isFollowed ? "Siguiendo" : "Seguir")
                .font(AppTypography.footerLink)
                .foregroundStyle(isFollowed ? AppColors.primaryText : AppColors.primaryText)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.xs)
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
    }
}

#Preview {
    HStack(spacing: 16) {
        HomeArtistCard(
            artist: MockMusicCatalog.artists[0],
            isPlaying: false,
            isFollowed: false,
            onCardTap: {},
            onPlayTap: {},
            onFollowTap: {}
        )
        HomeArtistCard(
            artist: MockMusicCatalog.artists[1],
            isPlaying: true,
            isFollowed: true,
            onCardTap: {},
            onPlayTap: {},
            onFollowTap: {}
        )
    }
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
