// LibraryCreateChooserSheet.swift
// RubyTune — Presentation / Features / Library
//
// Bottom sheet shown when the user taps the header "+ Crear" button.
// Mirrors the web's `library-create-menu` (just two items: "Crear
// playlist" and "Ir a Tus me gusta") but rendered as an iOS-native
// detented sheet.
//
// Stateless — the parent supplies callbacks. The container handles
// dismissal by toggling its sheet binding.

import SwiftUI

/// Compact picker shown when the user taps the header "+ Crear".
struct LibraryCreateChooserSheet: View {

    let onCreatePlaylist: () -> Void
    let onOpenLikedSongs: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            handle
            title
            Divider().background(Color.white.opacity(0.08))

            VStack(spacing: 0) {
                row(
                    icon: "music.note.list",
                    title: "Playlist",
                    subtitle: "Crea una playlist nueva con tus canciones.",
                    action: onCreatePlaylist
                )
                row(
                    icon: "heart.fill",
                    title: "Tus me gusta",
                    subtitle: "Abre tu colección de canciones favoritas.",
                    iconTint: AppColors.brandRedLight,
                    action: onOpenLikedSongs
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

    private var handle: some View {
        Color.clear.frame(height: 0)
    }

    private var title: some View {
        Text("Crear")
            .font(AppTypography.titleMedium)
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.md)
    }

    private func row(
        icon: String,
        title: String,
        subtitle: String,
        iconTint: Color = AppColors.primaryText,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Color.white.opacity(0.06)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(iconTint)
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppTypography.bodyDescription.weight(.semibold))
                        .foregroundStyle(AppColors.primaryText)
                    Text(subtitle)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText.opacity(0.7))
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }
}

#Preview {
    LibraryCreateChooserSheet(
        onCreatePlaylist: {},
        onOpenLikedSongs: {}
    )
    .preferredColorScheme(.dark)
}
