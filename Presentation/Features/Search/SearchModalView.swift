// SearchModalView.swift
// RubyTune — Presentation / Features / Search
//
// Bottom sheet presented from the tab bar's "Buscar" button (intercepted
// by `MainTabBar.onSearchTap`). Mirrors the web's top-header search:
// one input + three result sections (Canciones, Álbumes, Artistas)
// filtered live by a case-insensitive trimmed substring match.
//
// Self-contained: holds its own `@State` for the query, reads from
// `MockMusicCatalog` directly, and forwards a tap on a song row to
// `AudioPlayerService.load(song:autoplay:)` before closing the sheet.
// Album / artist taps are placeholders pending the detail screens.

import SwiftUI

/// Modal search sheet. Pure presentation — no Container/VM needed
/// because the only piece of state (`query`) lives entirely with the
/// presented sheet's lifetime.
struct SearchModalView: View {

    // MARK: - Inputs

    let audio: AudioPlayerService
    let onClose: () -> Void

    // MARK: - State

    @State private var query: String = ""

    // MARK: - Body

    var body: some View {
        ZStack {
            AppColors.primaryBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                searchBar
                ScrollView(showsIndicators: false) {
                    if hasAnyResult {
                        VStack(alignment: .leading, spacing: AppSpacing.lg) {
                            if !songResults.isEmpty {
                                section(title: "Canciones") {
                                    ForEach(songResults) { song in
                                        songRow(song)
                                    }
                                }
                            }
                            if !albumResults.isEmpty {
                                section(title: "Álbumes") {
                                    ForEach(albumResults) { album in
                                        albumRow(album)
                                    }
                                }
                            }
                            if !artistResults.isEmpty {
                                section(title: "Artistas") {
                                    ForEach(artistResults) { artist in
                                        artistRow(artist)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.md)
                    } else if !trimmedQuery.isEmpty {
                        emptyState
                            .padding(.top, AppSpacing.xxl)
                    } else {
                        idleHint
                            .padding(.top, AppSpacing.xxl)
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppColors.primaryBackground)
    }

    // MARK: - Header / search bar

    private var header: some View {
        HStack {
            Text("Buscar")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            Button("Cerrar", action: onClose)
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.brandRedLight)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.lg)
        .padding(.bottom, AppSpacing.md)
    }

    private var searchBar: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.pillFieldPlaceholder)
            TextField(
                "",
                text: $query,
                prompt: Text("Canciones, álbumes o artistas")
                    .foregroundStyle(AppColors.pillFieldPlaceholder)
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .foregroundStyle(AppColors.pillFieldText)
            .font(AppTypography.bodyDescription)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.pillFieldPlaceholder)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Borrar búsqueda")
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.pillFieldBackground)
        .clipShape(Capsule())
        .padding(.horizontal, AppSpacing.md)
        .padding(.bottom, AppSpacing.sm)
    }

    // MARK: - Sections

    @ViewBuilder
    private func section<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(title)
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            LazyVStack(spacing: AppSpacing.sm) {
                content()
            }
        }
    }

    private func songRow(_ song: MockSong) -> some View {
        Button {
            handleSongTap(song)
        } label: {
            HStack(spacing: AppSpacing.md) {
                cover(url: song.coverUrl, icon: "music.note", radius: AppRadius.sm)
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text(artistName(forArtistId: song.artistId))
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "play.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 32, height: 32)
                    .background(AppColors.brandRed)
                    .clipShape(Circle())
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    private func albumRow(_ album: MockAlbum) -> some View {
        Button(action: onClose) {
            HStack(spacing: AppSpacing.md) {
                cover(url: album.coverUrl, icon: "square.stack", radius: AppRadius.sm)
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(album.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text("Álbum · \(artistName(forArtistId: album.artistId))")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText.opacity(0.6))
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    private func artistRow(_ artist: MockArtist) -> some View {
        Button(action: onClose) {
            HStack(spacing: AppSpacing.md) {
                cover(url: artist.photoUrl, icon: "person.fill", radius: 100)
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(artist.name)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text("Artista")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText.opacity(0.6))
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    // MARK: - Empty / idle states

    private var idleHint: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.5))
            Text("Empieza a escribir")
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            Text("Encuentra canciones, álbumes y artistas.")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.lg)
    }

    private var emptyState: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("Sin resultados")
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            Text("Prueba con otro nombre")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Cover helper

    private func cover(url: String, icon: String, radius: CGFloat) -> some View {
        AsyncImage(url: URL(string: url)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.35))
            }
        }
    }

    // MARK: - Filtering

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var hasAnyResult: Bool {
        !songResults.isEmpty || !albumResults.isEmpty || !artistResults.isEmpty
    }

    private var songResults: [MockSong] {
        guard !trimmedQuery.isEmpty else { return [] }
        return MockMusicCatalog.songs.filter {
            "\($0.title) \(artistName(forArtistId: $0.artistId))"
                .lowercased()
                .contains(trimmedQuery)
        }
    }

    private var albumResults: [MockAlbum] {
        guard !trimmedQuery.isEmpty else { return [] }
        return MockMusicCatalog.albums.filter {
            "\($0.title) \(artistName(forArtistId: $0.artistId))"
                .lowercased()
                .contains(trimmedQuery)
        }
    }

    private var artistResults: [MockArtist] {
        guard !trimmedQuery.isEmpty else { return [] }
        return MockMusicCatalog.artists.filter {
            $0.name.lowercased().contains(trimmedQuery)
        }
    }

    private func artistName(forArtistId id: String) -> String {
        MockMusicCatalog.artist(id: id)?.name ?? "—"
    }

    // MARK: - Actions

    private func handleSongTap(_ song: MockSong) {
        audio.load(song: song, autoplay: true)
        onClose()
    }
}

// MARK: - Preview

#Preview("SearchModalView — Live") {
    SearchModalView(
        audio: AudioPlayerService.shared,
        onClose: {}
    )
    .preferredColorScheme(.dark)
}
