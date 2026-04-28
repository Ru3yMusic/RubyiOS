// MainTabBar.swift
// RubyTune — Presentation / Features / Main
//
// Custom bottom tab bar with 4 items. Lives below the floating mini
// player. Uses `MainTab.assetName` first and falls back to
// `MainTab.sfSymbol` when the asset is not bundled, so the app
// compiles and runs even before the design assets land.

import SwiftUI

/// Custom bottom tab bar for `MainCoordinator`.
struct MainTabBar: View {

    @Binding var selected: MainTab

    /// Optional override for the `.search` tap. When set, tapping the
    /// search tab calls this closure instead of switching `selected` —
    /// MainCoordinator uses it to open a modal sheet without altering
    /// the active tab. All other tabs keep the default behavior.
    var onSearchTap: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                tabButton(tab)
            }
        }
        .padding(.vertical, AppSpacing.sm)
        .background(.ultraThinMaterial)
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 0.5),
            alignment: .top
        )
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isActive = selected == tab
        return Button {
            if tab == .search, let onSearchTap {
                onSearchTap()
            } else {
                selected = tab
            }
        } label: {
            VStack(spacing: 2) {
                icon(for: tab)
                    .font(.system(size: 22, weight: .regular))
                    .frame(width: 26, height: 26)
                Text(tab.title)
                    .font(AppTypography.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isActive ? AppColors.brandRedLight : AppColors.secondaryText)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(tab.title)
    }

    @ViewBuilder
    private func icon(for tab: MainTab) -> some View {
        if UIImage(named: tab.assetName) != nil {
            Image(tab.assetName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: tab.sfSymbol)
        }
    }
}

#Preview {
    struct Wrapper: View {
        @State private var selected: MainTab = .home
        var body: some View {
            VStack {
                Spacer()
                MainTabBar(selected: $selected)
            }
            .background(AppColors.primaryBackground)
        }
    }
    return Wrapper().preferredColorScheme(.dark)
}
