// AppLogo.swift
// RubyTune — Design System / Atoms
//
// Renders the RubyTune logo with a graceful fallback to an SF Symbol
// when the real image asset is not yet available in Assets.xcassets.

import SwiftUI

/// The RubyTune logo atom.
///
/// Attempts to load `Image("rubyTuneLogo")` from Assets.xcassets.
/// If the asset is missing (e.g. during development), falls back to
/// the SF Symbol `music.note.house.fill` tinted with `AppColors.brandRed`.
///
/// Usage:
/// ```swift
/// AppLogo(size: 80)
/// ```
struct AppLogo: View {

    // MARK: - Properties

    /// The width and height of the logo in points.
    let size: CGFloat

    /// Optional tint override. Only applies to the SF Symbol fallback.
    let tintColor: Color

    // MARK: - Initializer

    init(size: CGFloat = 80, tintColor: Color = AppColors.brandRed) {
        self.size = size
        self.tintColor = tintColor
    }

    // MARK: - Body

    var body: some View {
        Group {
            if UIImage(named: "rubyTuneLogo") != nil {
                Image("rubyTuneLogo")
                    .resizable()
                    .scaledToFit()
            } else {
                // Fallback: SF Symbol placeholder while assets are not yet added.
                Image(systemName: "music.note.house.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(tintColor)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Logo de RubyTune")
        .accessibilityHidden(false)
    }
}

// MARK: - Preview

#Preview("AppLogo — Fallback SF Symbol") {
    VStack(spacing: AppSpacing.lg) {
        AppLogo(size: 80)
        AppLogo(size: 48)
        AppLogo(size: 32)
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
