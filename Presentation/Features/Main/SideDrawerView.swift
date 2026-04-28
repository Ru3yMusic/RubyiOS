// SideDrawerView.swift
// RubyTune — Presentation / Features / Main
//
// Side drawer presented when the user taps the avatar on Home. Three
// items today: Perfil, Biblioteca, Cerrar sesión. Asset names are
// preferred but each row falls back to an SF Symbol so the drawer
// renders before the assets are bundled.

import SwiftUI

/// Lateral drawer with profile / library shortcuts and a sign-out CTA.
struct SideDrawerView: View {

    let userName: String?
    let userEmail: String?
    let avatarUrl: String?

    let onClose: () -> Void
    let onProfileTap: () -> Void
    let onLibraryTap: () -> Void
    let onSignOutTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider().background(Color.white.opacity(0.08))

            VStack(alignment: .leading, spacing: 0) {
                drawerRow(
                    asset: "drawer-profile",
                    sfSymbol: "person.crop.circle",
                    title: "Perfil",
                    action: onProfileTap
                )
                drawerRow(
                    asset: "drawer-library",
                    sfSymbol: "square.stack.fill",
                    title: "Biblioteca",
                    action: onLibraryTap
                )
            }
            .padding(.top, AppSpacing.sm)

            Spacer()

            Divider().background(Color.white.opacity(0.08))
            drawerRow(
                asset: "drawer-logout",
                sfSymbol: "rectangle.portrait.and.arrow.right",
                title: "Cerrar sesión",
                tint: AppColors.brandRedLight,
                action: onSignOutTap
            )
            .padding(.bottom, AppSpacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppColors.primaryBackground)
    }

    // MARK: - Subviews

    private var header: some View {
        HStack(spacing: AppSpacing.md) {
            avatar
            VStack(alignment: .leading, spacing: 2) {
                Text(userName ?? "RubyTune")
                    .font(AppTypography.bodyDescription.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                if let userEmail {
                    Text(userEmail)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Cerrar menú")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.xl)
        .padding(.bottom, AppSpacing.md)
    }

    private var avatar: some View {
        UserAvatarView(urlString: avatarUrl, iconSize: 22)
            .frame(width: 44, height: 44)
            .clipShape(Circle())
    }

    private func drawerRow(
        asset: String,
        sfSymbol: String,
        title: String,
        tint: Color = AppColors.primaryText,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                drawerIcon(asset: asset, sfSymbol: sfSymbol, tint: tint)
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

    @ViewBuilder
    private func drawerIcon(asset: String, sfSymbol: String, tint: Color) -> some View {
        if UIImage(named: asset) != nil {
            Image(asset)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundStyle(tint)
        } else {
            Image(systemName: sfSymbol)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(tint)
                .frame(width: 22, height: 22)
        }
    }
}

#Preview {
    SideDrawerView(
        userName: "Usuario Demo",
        userEmail: "demo@rubytune.com",
        avatarUrl: nil,
        onClose: {},
        onProfileTap: {},
        onLibraryTap: {},
        onSignOutTap: {}
    )
    .frame(width: 280)
    .preferredColorScheme(.dark)
}
