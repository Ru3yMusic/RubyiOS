// ProfileView.swift
// RubyTune — Presentation / Features / Profile
//
// PRESENTATIONAL Profile screen reached from the side drawer. Three
// blocks: hero (avatar + name + counter), "Playlists públicas" section,
// "Siguiendo" section. Stateless — props in, callbacks out.
//
// `EditProfileSheet` lives in this file as a file-scope struct so the
// Profile feature folder stays slim, matching the pattern used by
// `LibraryView` and `PlaylistDetailView`.

import SwiftUI

/// Stateless Profile surface.
struct ProfileView: View {

    // MARK: - Hero

    let displayName: String
    let avatarUrl: String?
    let publicPlaylistsCount: Int

    // MARK: - Sections

    let publicPlaylists: [MockPlaylist]
    let followedArtists: [MockArtist]
    let ownerName: String

    // MARK: - Callbacks

    let onBack: () -> Void
    let onAvatarTap: () -> Void
    let onPlaylistTap: (MockPlaylist) -> Void
    let onArtistTap: (MockArtist) -> Void

    // MARK: - Layout

    let bottomInset: CGFloat

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    hero
                    publicPlaylistsSection
                    followedArtistsSection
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
            avatar
                .padding(.top, AppSpacing.xxl)
            Text(displayName)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(publicPlaylistsLabel)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private var avatar: some View {
        Button(action: onAvatarTap) {
            UserAvatarView(urlString: avatarUrl, iconSize: 60)
                .frame(width: 140, height: 140)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.15), lineWidth: 1))
                .shadow(color: .black.opacity(0.4), radius: 12, y: 6)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Editar perfil")
    }

    private var publicPlaylistsLabel: String {
        let count = publicPlaylistsCount
        let unit = count == 1 ? "playlist pública" : "playlists públicas"
        return "\(count) \(unit)"
    }

    // MARK: - Public playlists

    private var publicPlaylistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Playlists públicas", subtitle: nil)
            if publicPlaylists.isEmpty {
                inlineEmpty(text: "Aún no tienes playlists públicas.")
            } else {
                LazyVStack(spacing: AppSpacing.sm) {
                    ForEach(publicPlaylists) { playlist in
                        playlistRow(playlist)
                    }
                }
            }
        }
    }

    private func playlistRow(_ playlist: MockPlaylist) -> some View {
        Button {
            onPlaylistTap(playlist)
        } label: {
            HStack(spacing: AppSpacing.md) {
                playlistCover(coverUrl: playlist.coverUrl)
                VStack(alignment: .leading, spacing: 2) {
                    Text(playlist.name)
                        .font(AppTypography.bodyDescription.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text("Por \(ownerName)")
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
        }
        .buttonStyle(.pressable)
    }

    @ViewBuilder
    private func playlistCover(coverUrl: String?) -> some View {
        if let urlString = coverUrl, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                playlistCoverFallback
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        } else {
            playlistCoverFallback
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        }
    }

    private var playlistCoverFallback: some View {
        ZStack {
            Color.white.opacity(0.08)
            Image(systemName: "music.note.list")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.35))
        }
    }

    // MARK: - Followed artists

    private var followedArtistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Siguiendo", subtitle: nil)
            if followedArtists.isEmpty {
                inlineEmpty(text: "Aún no sigues a ningún artista.")
            } else {
                LazyVStack(spacing: AppSpacing.sm) {
                    ForEach(followedArtists) { artist in
                        artistRow(artist)
                    }
                }
            }
        }
    }

    private func artistRow(_ artist: MockArtist) -> some View {
        Button {
            onArtistTap(artist)
        } label: {
            HStack(spacing: AppSpacing.md) {
                artistPhoto(photoUrl: artist.photoUrl)
                VStack(alignment: .leading, spacing: 2) {
                    Text(artist.name)
                        .font(AppTypography.bodyDescription.weight(.semibold))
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
        }
        .buttonStyle(.pressable)
    }

    private func artistPhoto(photoUrl: String) -> some View {
        AsyncImage(url: URL(string: photoUrl)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Color.white.opacity(0.08)
                Image(systemName: "person.fill")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(AppColors.primaryText.opacity(0.35))
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(Circle())
    }

    // MARK: - Helpers

    private func inlineEmpty(text: String) -> some View {
        Text(text)
            .font(AppTypography.bodySmall)
            .foregroundStyle(AppColors.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, AppSpacing.sm)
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

// MARK: - Sheet: Detalles del perfil

/// Bottom sheet for editing the current user's display name and photo.
/// Photo upload is intentionally out of scope this round — "Elegir foto"
/// is a no-op placeholder; "Eliminar foto" clears the form's URL and is
/// applied on save.
struct EditProfileSheet: View {

    let avatarUrl: String?

    @Binding var name: String
    @Binding var photoUrl: String?

    let onPickPhoto: () -> Void
    let onClearPhoto: () -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    avatar
                    nameField
                    photoActions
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

    // MARK: - Subviews

    private var header: some View {
        HStack {
            Button("Cancelar", action: onCancel)
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.secondaryText)
            Spacer()
            Text("Detalles del perfil")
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
    }

    @ViewBuilder
    private var avatar: some View {
        Group {
            if let urlString = photoUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    avatarFallback
                }
            } else {
                avatarFallback
            }
        }
        .frame(width: 120, height: 120)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color.white.opacity(0.15), lineWidth: 1))
    }

    private var avatarFallback: some View {
        ZStack {
            Color.white.opacity(0.08)
            Image(systemName: "person.fill")
                .font(.system(size: 50, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.35))
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Nombre")
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText)
            TextField(
                "",
                text: $name,
                prompt: Text("Tu nombre").foregroundStyle(AppColors.pillFieldPlaceholder)
            )
            .textInputAutocapitalization(.words)
            .foregroundStyle(AppColors.pillFieldText)
            .font(AppTypography.bodyDescription)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .background(AppColors.pillFieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        }
    }

    private var photoActions: some View {
        HStack(spacing: AppSpacing.sm) {
            actionPill(title: "Elegir foto", action: onPickPhoto)
            actionPill(title: "Eliminar foto", tint: AppColors.brandRedLight, action: onClearPhoto)
        }
    }

    private func actionPill(
        title: String,
        tint: Color = AppColors.primaryText,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(tint)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.sm)
                .background(Capsule().fill(Color.white.opacity(0.08)))
                .overlay(Capsule().strokeBorder(AppColors.outlineButtonBorder.opacity(0.4), lineWidth: 1))
        }
        .buttonStyle(.pressable)
    }
}
