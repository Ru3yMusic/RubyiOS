// HomeAlbumCard.swift
// RubyTune — Presentation / Features / Home / Components
//
// Album card used by the "Álbumes para Ti" carousel. Square cover with
// a play/pause overlay, title and artist name underneath. Stateless.

import SwiftUI

/// Card-style tile for an album in the Home carousel.
struct HomeAlbumCard: View {

    let album: MockAlbum
    let artistName: String
    let isPlaying: Bool

    let onCardTap: () -> Void
    let onPlayTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            cover
            Text(album.title)
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
            Text(artistName)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)
        }
        .frame(width: 150)
        .contentShape(Rectangle())
        .onTapGesture(perform: onCardTap)
    }

    private var cover: some View {
        ZStack(alignment: .bottomTrailing) {
            AsyncImage(url: URL(string: album.coverUrl)) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                ZStack {
                    Color.white.opacity(0.08)
                    Image(systemName: "square.stack")
                        .font(.system(size: 36, weight: .regular))
                        .foregroundStyle(AppColors.primaryText.opacity(0.35))
                }
            }
            .frame(width: 150, height: 150)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))

            Button(action: onPlayTap) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 40, height: 40)
                    .background(AppColors.brandRed)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
            }
            .buttonStyle(.pressable)
            .padding(AppSpacing.sm)
            .accessibilityLabel(isPlaying ? "Pausar álbum" : "Reproducir álbum")
        }
    }
}

#Preview {
    HomeAlbumCard(
        album: MockMusicCatalog.albums.first!,
        artistName: "2pac",
        isPlaying: false,
        onCardTap: {},
        onPlayTap: {}
    )
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
