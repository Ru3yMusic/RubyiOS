// LibraryView.swift
// RubyTune — Presentation / Features / Library
//
// PRESENTATIONAL view for the Library tab. Header (avatar + title +
// "+ Crear"), search, filter chips and the content sections in this
// exact order: "Tus me gusta" → "Agregar álbumes / Agregar artistas"
// pills → Playlists → Álbumes → Artistas.
//
// Reuses `HomeAlbumCard`, `HomeArtistCard` and `HomeSectionHeader` for
// album / artist cards and section titles. Modal sheets for "Explorar
// Álbumes" and "Elige tus artistas" live in this file as private
// structs to keep the feature folder slim.

import SwiftUI

/// Stateless Library feed.
struct LibraryView: View {

    // MARK: - Top bar

    let avatarUrl: String?
    let onAvatarTap: () -> Void
    let onCreateMenuTap: () -> Void

    // MARK: - Search + filter

    @Binding var searchText: String
    @Binding var activeFilter: LibraryViewModel.Filter

    // MARK: - Content

    let likedSongsCount: Int
    let playlists: [MockPlaylist]
    let savedAlbums: [MockAlbum]
    let followedArtists: [MockArtist]
    let albumArtistName: (MockAlbum) -> String

    // MARK: - State per item

    let isAlbumPlaying: (MockAlbum) -> Bool
    let isArtistPlaying: (MockArtist) -> Bool
    let isFollowed: (MockArtist) -> Bool

    // MARK: - Callbacks

    let onLikedTap: () -> Void
    let onAddAlbumsTap: () -> Void
    let onAddArtistsTap: () -> Void

    let onPlaylistTap: (MockPlaylist) -> Void
    let onAlbumTap: (MockAlbum) -> Void
    let onAlbumPlay: (MockAlbum) -> Void
    let onArtistTap: (MockArtist) -> Void
    let onArtistPlay: (MockArtist) -> Void
    let onArtistFollow: (MockArtist) -> Void

    // MARK: - Layout

    let bottomInset: CGFloat

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(spacing: 0) {
                header
                searchBar
                filterChips
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppSpacing.xl) {
                        likedSongsCard
                        addPills
                        playlistsSection
                        if activeFilter == .all {
                            savedAlbumsSection
                            followedArtistsSection
                        }
                        if isEmptyState {
                            emptyStateBlock
                        }
                    }
                    .padding(.top, AppSpacing.md)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.bottom, bottomInset)
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: AppSpacing.md) {
            avatarButton
            Text("Tu Biblioteca")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            createButton
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.sm)
        .padding(.bottom, AppSpacing.sm)
    }

    private var avatarButton: some View {
        Button(action: onAvatarTap) {
            UserAvatarView(urlString: avatarUrl, iconSize: 18)
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Abrir menú")
    }

    private var createButton: some View {
        Button(action: onCreateMenuTap) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                Text("Crear")
                    .font(AppTypography.bodySmall.weight(.semibold))
            }
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(Capsule().fill(AppColors.brandRed))
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Crear")
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.pillFieldPlaceholder)
            TextField(
                "",
                text: $searchText,
                prompt: Text("Buscar en tu biblioteca")
                    .foregroundStyle(AppColors.pillFieldPlaceholder)
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .foregroundStyle(AppColors.pillFieldText)
            .font(AppTypography.bodyDescription)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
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

    // MARK: - Filter chips

    private var filterChips: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(LibraryViewModel.Filter.allCases, id: \.self) { filter in
                chip(filter)
            }
            Spacer()
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.bottom, AppSpacing.xs)
    }

    private func chip(_ filter: LibraryViewModel.Filter) -> some View {
        let isActive = activeFilter == filter
        return Button {
            activeFilter = filter
        } label: {
            Text(filter.title)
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

    // MARK: - Tus me gusta (always visible, first)

    private var likedSongsCard: some View {
        Button(action: onLikedTap) {
            HStack(spacing: AppSpacing.md) {
                likedCover
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tus me gusta")
                        .font(AppTypography.bodyDescription.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                    Text(likedSubtitle)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                }
                Spacer()
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
        }
        .buttonStyle(.pressable)
    }

    private var likedSubtitle: String {
        let count = likedSongsCount
        let unit = count == 1 ? "canción" : "canciones"
        return "Playlist · \(count) \(unit)"
    }

    private var likedCover: some View {
        ZStack {
            LinearGradient(
                colors: [AppColors.brandRed, AppColors.registerGradientUpperMid],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "heart.fill")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }

    // MARK: - Pills "Agregar álbumes / Agregar artistas"

    private var addPills: some View {
        HStack(spacing: AppSpacing.sm) {
            pill(title: "Agregar álbumes", action: onAddAlbumsTap)
            pill(title: "Agregar artistas", action: onAddArtistsTap)
        }
    }

    private func pill(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.bodySmall.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.sm)
                .background(
                    Capsule().fill(Color.white.opacity(0.08))
                )
                .overlay(
                    Capsule().strokeBorder(AppColors.outlineButtonBorder.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.pressable)
    }

    // MARK: - Playlists

    private var playlistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Playlists", subtitle: nil)
            if playlists.isEmpty {
                inlineEmpty(text: "Aún no creaste ninguna playlist.")
            } else {
                VStack(spacing: AppSpacing.sm) {
                    ForEach(playlists) { playlist in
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
                playlistCover
                VStack(alignment: .leading, spacing: 2) {
                    Text(playlist.name)
                        .font(AppTypography.bodyDescription.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text("Playlist · \(playlist.songIds.count) \(playlist.songIds.count == 1 ? "canción" : "canciones")")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
        }
        .buttonStyle(.pressable)
    }

    private var playlistCover: some View {
        ZStack {
            Color.white.opacity(0.06)
            Image(systemName: "music.note.list")
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.7))
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }

    // MARK: - Álbumes guardados

    private var savedAlbumsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Álbumes", subtitle: nil)
            if savedAlbums.isEmpty {
                inlineEmpty(text: "Todavía no agregaste álbumes a tu biblioteca.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: AppSpacing.md) {
                        ForEach(savedAlbums) { album in
                            HomeAlbumCard(
                                album: album,
                                artistName: albumArtistName(album),
                                isPlaying: isAlbumPlaying(album),
                                onCardTap: { onAlbumTap(album) },
                                onPlayTap: { onAlbumPlay(album) }
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.xs)
                }
            }
        }
    }

    // MARK: - Artistas seguidos

    private var followedArtistsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HomeSectionHeader(title: "Artistas", subtitle: nil)
            if followedArtists.isEmpty {
                inlineEmpty(text: "Todavía no sigues a ningún artista.")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: AppSpacing.md) {
                        ForEach(followedArtists) { artist in
                            HomeArtistCard(
                                artist: artist,
                                isPlaying: isArtistPlaying(artist),
                                isFollowed: isFollowed(artist),
                                onCardTap:   { onArtistTap(artist) },
                                onPlayTap:   { onArtistPlay(artist) },
                                onFollowTap: { onArtistFollow(artist) }
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.xs)
                }
            }
        }
    }

    // MARK: - Empty state

    /// Whether the whole library is empty (no playlists, no saved
    /// albums, no followed artists, no likes) and there is no active
    /// search term.
    private var isEmptyState: Bool {
        searchText.isEmpty
            && playlists.isEmpty
            && savedAlbums.isEmpty
            && followedArtists.isEmpty
            && likedSongsCount == 0
    }

    private var emptyStateBlock: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("¡ Comienza tu viaje musical !")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
            Text("Crea tus playlists y agrega tus primeros álbumes y artistas favoritos.")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            Image(systemName: "music.note")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.5))
                .padding(.top, AppSpacing.md)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppSpacing.xxl)
    }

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

// MARK: - Modal: Explorar Álbumes

/// Bottom sheet that lets the user multi-select albums to add to their
/// library. Owns its own search and selection state so the parent only
/// needs to inject the catalog and a confirmation handler.
struct LibraryAddAlbumsSheet: View {

    let allAlbums: [MockAlbum]
    let initialSelection: Set<String>
    let artistName: (MockAlbum) -> String
    let onConfirm: (Set<String>) -> Void
    let onCancel: () -> Void

    @State private var search: String = ""
    @State private var selected: Set<String>

    init(
        allAlbums: [MockAlbum],
        initialSelection: Set<String>,
        artistName: @escaping (MockAlbum) -> String,
        onConfirm: @escaping (Set<String>) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.allAlbums = allAlbums
        self.initialSelection = initialSelection
        self.artistName = artistName
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        _selected = State(initialValue: initialSelection)
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetHeader(title: "Explorar Álbumes", onCancel: onCancel) {
                onConfirm(selected)
            }

            sheetSearch(text: $search, placeholder: "Buscar álbumes")

            ScrollView {
                LazyVStack(spacing: AppSpacing.sm) {
                    ForEach(filtered) { album in
                        albumRow(album)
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

    private var filtered: [MockAlbum] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !term.isEmpty else { return allAlbums }
        return allAlbums.filter {
            "\($0.title) \(artistName($0))".lowercased().contains(term)
        }
    }

    private func albumRow(_ album: MockAlbum) -> some View {
        let isSelected = selected.contains(album.id)
        return Button {
            if isSelected { selected.remove(album.id) }
            else          { selected.insert(album.id) }
        } label: {
            HStack(spacing: AppSpacing.md) {
                AsyncImage(url: URL(string: album.coverUrl)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "square.stack")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(AppColors.primaryText.opacity(0.35))
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(album.title)
                        .font(AppTypography.bodyDescription)
                        .foregroundStyle(AppColors.primaryText)
                        .lineLimit(1)
                    Text(artistName(album))
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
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
}

// MARK: - Modal: Elige tus artistas

/// Bottom sheet that lets the user multi-select artists to follow. Owns
/// its own search and selection state.
struct LibraryAddArtistsSheet: View {

    let allArtists: [MockArtist]
    let initialSelection: Set<String>
    let onConfirm: (Set<String>) -> Void
    let onCancel: () -> Void

    @State private var search: String = ""
    @State private var selected: Set<String>

    init(
        allArtists: [MockArtist],
        initialSelection: Set<String>,
        onConfirm: @escaping (Set<String>) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.allArtists = allArtists
        self.initialSelection = initialSelection
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        _selected = State(initialValue: initialSelection)
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetHeader(title: "Elige tus artistas", onCancel: onCancel) {
                onConfirm(selected)
            }

            sheetSearch(text: $search, placeholder: "Buscar artistas")

            ScrollView {
                LazyVStack(spacing: AppSpacing.sm) {
                    ForEach(filtered) { artist in
                        artistRow(artist)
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

    private var filtered: [MockArtist] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !term.isEmpty else { return allArtists }
        return allArtists.filter { $0.name.lowercased().contains(term) }
    }

    private func artistRow(_ artist: MockArtist) -> some View {
        let isSelected = selected.contains(artist.id)
        return Button {
            if isSelected { selected.remove(artist.id) }
            else          { selected.insert(artist.id) }
        } label: {
            HStack(spacing: AppSpacing.md) {
                AsyncImage(url: URL(string: artist.photoUrl)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "person.fill")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(AppColors.primaryText.opacity(0.35))
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(Circle())

                Text(artist.name)
                    .font(AppTypography.bodyDescription)
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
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
}

// MARK: - Sheet shared chrome

/// Header used by both library add-sheets: leading "Cancelar", title,
/// trailing "Listo" CTA.
private func sheetHeader(
    title: String,
    onCancel: @escaping () -> Void,
    onConfirm: @escaping () -> Void
) -> some View {
    HStack {
        Button("Cancelar", action: onCancel)
            .font(AppTypography.bodyDescription)
            .foregroundStyle(AppColors.secondaryText)
        Spacer()
        Text(title)
            .font(AppTypography.bodyDescription.weight(.semibold))
            .foregroundStyle(AppColors.primaryText)
        Spacer()
        Button("Listo", action: onConfirm)
            .font(AppTypography.bodyDescription.weight(.semibold))
            .foregroundStyle(AppColors.brandRedLight)
    }
    .padding(.horizontal, AppSpacing.md)
    .padding(.top, AppSpacing.lg)
    .padding(.bottom, AppSpacing.md)
}

/// Search pill shared by both library add-sheets.
private func sheetSearch(
    text: Binding<String>,
    placeholder: String
) -> some View {
    HStack(spacing: AppSpacing.sm) {
        Image(systemName: "magnifyingglass")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.pillFieldPlaceholder)
        TextField(
            "",
            text: text,
            prompt: Text(placeholder).foregroundStyle(AppColors.pillFieldPlaceholder)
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
