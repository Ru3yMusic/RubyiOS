// PlaylistDetailView.swift
// RubyTune — Presentation / Features / Playlist
//
// PRESENTATIONAL Playlist Detail screen. Renders both flavors of
// playlist (custom + "Tus me gusta") from the same surface — the
// Container decides which set of toggles / actions to wire by passing
// the right callbacks and the `isLikedSongs` flag.
//
// Subviews `PlaylistSongRow`, `PlaylistMoreSheet`, `PlaylistEditSheet`
// and `PlaylistAddSongsSheet` are private to this file to keep the
// feature folder slim, matching the pattern used by `LibraryView`.

import SwiftUI

/// Stateless Playlist Detail surface.
struct PlaylistDetailView: View {

    // MARK: - Identity

    let isLikedSongs: Bool

    // MARK: - Hero

    let title: String
    let descriptionText: String?
    let coverUrl: String?
    let ownerName: String
    let ownerAvatarUrl: String?
    let songsCount: Int
    let totalDurationLabel: String
    let visibilityLabel: String
    let isPlaylistPlaying: Bool

    // MARK: - Songs

    let songs: [MockSong]
    let artistName: (MockSong) -> String
    let albumTitle: (MockSong) -> String
    let durationLabel: (MockSong) -> String
    let isCurrentSong: (MockSong) -> Bool
    let isPlayingSong: (MockSong) -> Bool
    let isLiked: (MockSong) -> Bool

    // MARK: - Recommendations

    let recommendedSongs: [MockSong]

    // MARK: - Callbacks

    let onBack: () -> Void
    let onMoreTap: () -> Void
    let onPlayPlaylist: () -> Void
    let onAddSongsTap: () -> Void
    let onPlaySong: (MockSong) -> Void
    let onToggleSongAction: (MockSong) -> Void
    let onSongMenu: (MockSong) -> Void
    let onSongTitleTap: (MockSong) -> Void
    let onCoverTap: () -> Void
    let onPlayRecommended: (MockSong) -> Void
    let onAddRecommended: (MockSong) -> Void
    let onReloadRecommendations: () -> Void

    // MARK: - Layout

    let bottomInset: CGFloat

    // MARK: - Local animation state

    /// Vinyl spin replicates the web's
    /// `animation: playlist-vinyl-spin 18s linear infinite` plus
    /// `animation-play-state: paused | running`. On pause the angle
    /// freezes; on resume it continues from where it stopped.
    ///
    /// `anchorAngle` is the angle held at the last pause (or 0 on first
    /// appear). `anchorDate` is the moment the current spinning streak
    /// started — used to compute the live angle as
    /// `anchorAngle + elapsed / revolutionDuration * 360`.
    @State private var anchorAngle: Double = 0
    @State private var anchorDate: Date = .distantPast

    /// Seconds per full revolution. Mirrors the web SCSS (`18s`).
    private let revolutionDuration: Double = 18

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    hero
                    if hasSongs {
                        songsSection
                    } else if !isLikedSongs {
                        emptyAddBlock
                    } else {
                        emptyLikedBlock
                    }
                    recommendationsSection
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

                if !isLikedSongs {
                    Button(action: onMoreTap) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(AppColors.primaryText)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.black.opacity(0.35)))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Más opciones")
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.sm)
            Spacer()
        }
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: AppSpacing.md) {
            TimelineView(.animation(paused: !isPlaylistPlaying)) { context in
                cover
                    .rotationEffect(.degrees(currentAngle(at: context.date)))
            }
            .padding(.top, AppSpacing.xxl)
            .onAppear {
                if isPlaylistPlaying { anchorDate = Date() }
            }
            .onChange(of: isPlaylistPlaying) { _, isSpinning in
                if isSpinning {
                    // Resume: start counting from "now"; angle continues
                    // from the previously frozen `anchorAngle`.
                    anchorDate = Date()
                } else {
                    // Pause: freeze the angle reached up to this moment
                    // so the next resume picks up from here, mirroring
                    // CSS `animation-play-state: paused`.
                    anchorAngle = liveAngle(now: Date())
                }
            }

            heroInfo
        }
        .frame(maxWidth: .infinity)
    }

    /// Angle to render at `date`. While playing, advances linearly;
    /// while paused, returns the frozen `anchorAngle` so the
    /// `TimelineView`'s last pre-pause frame stays put.
    private func currentAngle(at date: Date) -> Double {
        isPlaylistPlaying ? liveAngle(now: date) : anchorAngle
    }

    /// Pure-time angle assuming a spin streak that started at
    /// `anchorDate`. Used both inside the `TimelineView` body and at
    /// pause-time to capture the freeze angle.
    private func liveAngle(now: Date) -> Double {
        let elapsed = now.timeIntervalSince(anchorDate)
        return anchorAngle + (elapsed / revolutionDuration) * 360
    }

    @ViewBuilder
    private var cover: some View {
        if isLikedSongs {
            likedCover
        } else {
            customCover
        }
    }

    /// Liked songs hero: the gradient + heart card. No vinyl, no edit
    /// affordance (the user can't rename "Tus me gusta").
    private var likedCover: some View {
        ZStack {
            Color.black.opacity(0.25)
            LinearGradient(
                colors: [AppColors.brandRed, AppColors.registerGradientUpperMid],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "heart.fill")
                .font(.system(size: 60, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
        }
        .frame(width: 220, height: 220)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        .shadow(color: .black.opacity(0.4), radius: 12, y: 6)
    }

    /// Custom playlist hero: vinyl disc as background + circular cover
    /// (or placeholder) centered on top. Mirrors the web's
    /// `playlist-cover-wrapper` + `playlist-cover-center` layering — the
    /// vinyl always renders, the cover is just the circular "label" in
    /// the middle. Tap opens the edit sheet.
    private var customCover: some View {
        Button(action: onCoverTap) {
            ZStack {
                vinylBackground
                centeredCover
            }
            .frame(width: 220, height: 220)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    /// The full-size vinyl behind the centered cover. Tries to use the
    /// `playlistVinyl` asset when bundled; falls back to a SwiftUI
    /// drawing so the screen looks right before the asset lands.
    @ViewBuilder
    private var vinylBackground: some View {
        if UIImage(named: "playlistVinyl") != nil {
            Image("playlistVinyl")
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 220)
                .shadow(color: .black.opacity(0.55), radius: 14, y: 8)
        } else {
            VinylDisc()
                .frame(width: 220, height: 220)
                .shadow(color: .black.opacity(0.55), radius: 14, y: 8)
        }
    }

    /// Circular "label" of the vinyl: shows the resolved cover, or a
    /// neutral placeholder when none is available.
    @ViewBuilder
    private var centeredCover: some View {
        Group {
            if let urlString = coverUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    coverPlaceholder
                }
            } else {
                coverPlaceholder
            }
        }
        .frame(width: 110, height: 110)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color.black.opacity(0.55), lineWidth: 2))
        .shadow(color: .black.opacity(0.45), radius: 8, y: 3)
    }

    private var coverPlaceholder: some View {
        ZStack {
            Color.white.opacity(0.08)
            Image(systemName: "music.note.list")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.7))
        }
    }

    private var heroInfo: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(title)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            if let descriptionText, !descriptionText.isEmpty {
                Text(descriptionText)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }

            ownerRow
            heroControls
        }
    }

    private var ownerRow: some View {
        HStack(spacing: AppSpacing.sm) {
            UserAvatarView(urlString: ownerAvatarUrl, iconSize: 12)
                .frame(width: 24, height: 24)
                .clipShape(Circle())
            Text(ownerName)
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .truncationMode(.tail)
            Text("·")
                .foregroundStyle(AppColors.secondaryText)
            Text(metaText)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .padding(.horizontal, AppSpacing.sm)
    }

    private var metaText: String {
        let count = songsCount
        let unit = count == 1 ? "canción" : "canciones"
        if hasSongs {
            return "\(count) \(unit), \(totalDurationLabel)"
        }
        return "\(count) \(unit)"
    }

    private var heroControls: some View {
        HStack(spacing: AppSpacing.md) {
            if !isLikedSongs && hasSongs {
                Text(visibilityLabel)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
            }
            Spacer()
            if hasSongs {
                Button(action: onPlayPlaylist) {
                    Image(systemName: isPlaylistPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                        .frame(width: 56, height: 56)
                        .background(AppColors.brandRed)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.4), radius: 6, y: 2)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(isPlaylistPlaying ? "Pausar playlist" : "Reproducir playlist")
            }
        }
        .padding(.top, AppSpacing.sm)
    }

    private var hasSongs: Bool { !songs.isEmpty }

    // MARK: - Songs

    private var songsSection: some View {
        LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
            ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                PlaylistSongRow(
                    index: index + 1,
                    song: song,
                    artistName: artistName(song),
                    albumTitle: albumTitle(song),
                    durationLabel: durationLabel(song),
                    isCurrent: isCurrentSong(song),
                    isPlayingSong: isPlayingSong(song),
                    isLikedSongs: isLikedSongs,
                    isLiked: isLiked(song),
                    onPlayTap: { onPlaySong(song) },
                    onActionTap: { onToggleSongAction(song) },
                    onMenuTap: { onSongMenu(song) },
                    onTitleTap: { onSongTitleTap(song) }
                )
            }

            if !isLikedSongs {
                HStack {
                    Spacer()
                    addPill
                    Spacer()
                }
                .padding(.top, AppSpacing.sm)
            }
        }
    }

    private var addPill: some View {
        Button(action: onAddSongsTap) {
            Text("Agregar")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.sm)
                .background(Capsule().fill(Color.white.opacity(0.10)))
                .overlay(Capsule().strokeBorder(AppColors.outlineButtonBorder.opacity(0.4), lineWidth: 1))
        }
        .buttonStyle(.pressable)
    }

    // MARK: - Empty states

    private var emptyAddBlock: some View {
        VStack(spacing: AppSpacing.md) {
            Button(action: onAddSongsTap) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("Agregar a esta playlist")
                        .font(AppTypography.bodyDescription.weight(.semibold))
                }
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .background(Capsule().fill(AppColors.brandRed))
            }
            .buttonStyle(.pressable)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
    }

    private var emptyLikedBlock: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: "heart")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.6))
            Text("Tus me gusta está vacío")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
            Text("Empieza a poner ❤️ a las canciones que te encantan.")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
    }

    // MARK: - Recommendations

    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(
                title: hasSongs ? "Te recomendamos…" : "Empieza con estas canciones",
                subtitle: hasSongs
                    ? "Más canciones que podrían encajar en tu playlist."
                    : "Prueba agregando alguna de estas canciones."
            )
            VStack(spacing: AppSpacing.sm) {
                ForEach(recommendedSongs) { song in
                    recommendationRow(song)
                }
            }
            if hasSongs {
                Button(action: onReloadRecommendations) {
                    Text("Volver a cargar")
                        .font(AppTypography.bodySmall.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                        .background(Capsule().fill(Color.white.opacity(0.08)))
                        .overlay(Capsule().strokeBorder(AppColors.outlineButtonBorder.opacity(0.4), lineWidth: 1))
                }
                .buttonStyle(.pressable)
                .padding(.top, AppSpacing.xs)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func recommendationRow(_ song: MockSong) -> some View {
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
                Text(artistName(song))
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                onPlayRecommended(song)
            } label: {
                Image(systemName: isPlayingSong(song) ? "pause.fill" : "play.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 36, height: 36)
                    .background(AppColors.brandRed)
                    .clipShape(Circle())
            }
            .buttonStyle(.pressable)

            Button {
                onAddRecommended(song)
            } label: {
                Image(systemName: isLikedSongs
                      ? (isLiked(song) ? "heart.fill" : "heart")
                      : "plus.circle")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(isLikedSongs && isLiked(song) ? AppColors.brandRedLight : AppColors.primaryText)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(isLikedSongs ? "Tus me gusta" : "Agregar a la playlist")
        }
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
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

// MARK: - Playlist song row

/// Specific row for songs inside a playlist: leading numeric index
/// (which becomes a play indicator when active), cover, title +
/// artist, contextual action button, trailing 3-dots.
private struct PlaylistSongRow: View {

    let index: Int
    let song: MockSong
    let artistName: String
    let albumTitle: String
    let durationLabel: String
    let isCurrent: Bool
    let isPlayingSong: Bool
    let isLikedSongs: Bool
    let isLiked: Bool

    let onPlayTap: () -> Void
    let onActionTap: () -> Void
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
                    Text(artistName)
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

            Text(durationLabel)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)

            actionButton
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

    private var actionButton: some View {
        Button(action: onActionTap) {
            Image(systemName: actionIcon)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(actionTint)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(actionLabel)
    }

    private var actionIcon: String {
        if isLikedSongs { return "heart.fill" }
        return isLiked ? "heart.fill" : "heart"
    }

    private var actionTint: Color {
        (isLikedSongs || isLiked) ? AppColors.brandRedLight : AppColors.primaryText
    }

    private var actionLabel: String {
        if isLikedSongs { return "Quitar de Tus me gusta" }
        return isLiked ? "Quitar de Tus me gusta" : "Guardar en Tus me gusta"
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

// MARK: - Sheet: More options (3-dots playlist)

/// Bottom sheet shown by the hero's 3-dots button. Hidden entirely for
/// the Liked Songs flavor — the parent doesn't render the trigger.
struct PlaylistMoreSheet: View {

    let visibility: MockPlaylistVisibility
    let onAddSongs: () -> Void
    let onEditCover: () -> Void
    let onTogglePrivacy: () -> Void
    let onDelete: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Opciones")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.md)

            Divider().background(Color.white.opacity(0.08))

            VStack(spacing: 0) {
                row(icon: "plus.circle", title: "Agregar a esta playlist", action: onAddSongs)
                row(icon: "pencil", title: "Editar portada", action: onEditCover)
                row(
                    icon: visibility == .public ? "lock" : "lock.open",
                    title: visibility == .public ? "Hacer privada" : "Hacer pública",
                    action: onTogglePrivacy
                )
                row(
                    icon: "trash",
                    title: "Eliminar playlist",
                    tint: AppColors.errorText,
                    action: onDelete
                )
            }
            .padding(.vertical, AppSpacing.sm)
        }
        .background(AppColors.primaryBackground)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppColors.primaryBackground)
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
                    .foregroundStyle(tint)
                Spacer()
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - Sheet: Editar portada (name + description)

/// Bottom sheet for editing the playlist's name and description. Cover
/// upload is intentionally out of scope this round — the structure
/// already supports `coverUrl` whenever a PhotoPicker lands.
struct PlaylistEditSheet: View {

    @Binding var name: String
    @Binding var description: String
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancelar", action: onCancel)
                    .font(AppTypography.bodyDescription)
                    .foregroundStyle(AppColors.secondaryText)
                Spacer()
                Text("Editar portada")
                    .font(AppTypography.bodyDescription.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                Button("Guardar", action: onSave)
                    .font(AppTypography.bodyDescription.weight(.semibold))
                    .foregroundStyle(AppColors.brandRedLight)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.md)

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    fieldLabel("Nombre")
                    TextField(
                        "",
                        text: $name,
                        prompt: Text("Nombre de playlist").foregroundStyle(AppColors.pillFieldPlaceholder)
                    )
                    .textInputAutocapitalization(.sentences)
                    .foregroundStyle(AppColors.pillFieldText)
                    .font(AppTypography.bodyDescription)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
                    .background(AppColors.pillFieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

                    fieldLabel("Descripción")
                    TextEditor(text: $description)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(AppColors.pillFieldText)
                        .font(AppTypography.bodyDescription)
                        .frame(minHeight: 100)
                        .padding(AppSpacing.sm)
                        .background(AppColors.pillFieldBackground)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.md)
            }
        }
        .background(AppColors.primaryBackground)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppColors.primaryBackground)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(AppTypography.bodySmall.weight(.semibold))
            .foregroundStyle(AppColors.secondaryText)
    }
}

// MARK: - Sheet: Agregar a playlist

/// Bottom sheet that lets the user select songs to add to the playlist.
/// Tabs Sugerencias / Tus me gusta. Multi-select with check icons.
/// Stateless — owns its own selection through bindings provided by VM.
struct PlaylistAddSongsSheet: View {

    let allSongs: [MockSong]
    let likedSongs: [MockSong]
    let alreadyInPlaylist: Set<String>

    @Binding var search: String
    @Binding var activeTab: PlaylistDetailViewModel.AddSongsTab
    @Binding var selected: Set<String>

    let artistName: (MockSong) -> String

    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            searchBar
            tabsRow
            ScrollView {
                LazyVStack(spacing: AppSpacing.sm) {
                    ForEach(filtered) { song in
                        row(song)
                    }
                    if filtered.isEmpty {
                        emptyState
                            .padding(.top, AppSpacing.xl)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
            }
        }
        .background(AppColors.primaryBackground)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppColors.primaryBackground)
    }

    // MARK: - Subviews

    private var header: some View {
        HStack {
            Button("Cancelar", action: onCancel)
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.secondaryText)
            Spacer()
            Text("Agregar a playlist")
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            Button("Actualizar", action: onConfirm)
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
                text: $search,
                prompt: Text("Buscar").foregroundStyle(AppColors.pillFieldPlaceholder)
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .foregroundStyle(AppColors.pillFieldText)
            .font(AppTypography.bodyDescription)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.pillFieldBackground)
        .clipShape(Capsule())
        .padding(.horizontal, AppSpacing.md)
        .padding(.bottom, AppSpacing.sm)
    }

    private var tabsRow: some View {
        HStack(spacing: AppSpacing.xs) {
            tabButton(.suggestions)
            tabButton(.liked)
            Spacer()
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.bottom, AppSpacing.xs)
    }

    private func tabButton(_ tab: PlaylistDetailViewModel.AddSongsTab) -> some View {
        let isActive = activeTab == tab
        return Button {
            activeTab = tab
        } label: {
            Text(tab.title)
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.xs)
                .background(
                    Capsule().fill(isActive ? AppColors.brandRed : Color.white.opacity(0.1))
                )
        }
        .buttonStyle(.pressable)
    }

    private var sourceList: [MockSong] {
        switch activeTab {
        case .suggestions:
            return allSongs.filter { !alreadyInPlaylist.contains($0.id) }
        case .liked:
            return likedSongs.filter { !alreadyInPlaylist.contains($0.id) }
        }
    }

    private var filtered: [MockSong] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !term.isEmpty else { return sourceList }
        return sourceList.filter {
            "\($0.title) \(artistName($0))".lowercased().contains(term)
        }
    }

    private func row(_ song: MockSong) -> some View {
        let isSelected = selected.contains(song.id)
        return Button {
            if isSelected { selected.remove(song.id) }
            else          { selected.insert(song.id) }
        } label: {
            HStack(spacing: AppSpacing.md) {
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

                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text("Canción · \(artistName(song))")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "plus.circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? AppColors.brandRedLight : AppColors.pillFieldPlaceholder)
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

    private var emptyState: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("No se encontraron canciones")
                .font(AppTypography.bodyDescription.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
            Text("Prueba con otro nombre")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Vinyl disc fallback

/// SwiftUI-drawn vinyl disc used when the `playlistVinyl` asset is not
/// bundled yet. Same dimensions / shape as the eventual PNG asset so
/// the cover layering doesn't shift once the asset lands.
private struct VinylDisc: View {
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // Disc body.
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(white: 0.13),
                                Color(white: 0.06),
                                Color.black
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size / 2
                        )
                    )
                // Concentric grooves.
                ForEach(1..<6, id: \.self) { step in
                    Circle()
                        .strokeBorder(Color.white.opacity(0.04), lineWidth: 1)
                        .padding(CGFloat(step) * (size * 0.05))
                }
                // Subtle highlight.
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.08), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
            }
            .frame(width: size, height: size)
        }
    }
}
