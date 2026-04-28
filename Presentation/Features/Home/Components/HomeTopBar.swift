// HomeTopBar.swift
// RubyTune — Presentation / Features / Home / Components
//
// Top bar of the Home tab: round avatar (opens drawer) on the left, then
// horizontally segmented "Todas" / "Música" tabs. Rendering goes through
// `UserAvatarView`, which loads `avatarUrl` via `AsyncImage` and falls
// back to a `person.fill` icon when the URL is missing or invalid.

import SwiftUI

/// Top bar for the Home screen with avatar + Todas/Música tabs.
struct HomeTopBar: View {

    let avatarUrl: String?
    @Binding var selectedTab: HomeTopTab
    let onAvatarTap: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            avatarButton
            tabsRow
            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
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

    private var tabsRow: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(HomeTopTab.allCases, id: \.self) { tab in
                tabPill(tab)
            }
        }
    }

    private func tabPill(_ tab: HomeTopTab) -> some View {
        let isActive = selectedTab == tab
        return Button {
            selectedTab = tab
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
}

/// The two upper tabs Home exposes today. "Estación" lives on web only.
enum HomeTopTab: String, CaseIterable, Hashable {
    case all
    case music

    var title: String {
        switch self {
        case .all:   return "Todas"
        case .music: return "Música"
        }
    }
}

#Preview {
    struct Wrapper: View {
        @State private var selected: HomeTopTab = .all
        var body: some View {
            HomeTopBar(
                avatarUrl: nil,
                selectedTab: $selected,
                onAvatarTap: {}
            )
            .background(AppColors.primaryBackground)
        }
    }
    return Wrapper().preferredColorScheme(.dark)
}
