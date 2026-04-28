// AppLogo.swift
// RubyTune — Design System / Atoms
//
// Renders the RubyTune logo with a graceful fallback to an SF Symbol
// when the real image asset is not yet available in Assets.xcassets.
//
// Also hosts `UserAvatarView`, the centralized round avatar atom used
// by the drawer, Home, Library, Profile and PlaylistDetail. Both atoms
// live here so the avatar component ships in a file already in the
// Xcode target — no need to add a new file to the project on the Mac.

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

// MARK: - UserAvatarView

/// Round user avatar that loads `urlString` via `AsyncImage` and falls
/// back to a circle filled with `Color.white.opacity(0.08)` + a
/// `person.fill` SF Symbol when the URL is missing or invalid.
///
/// Pair with `MockAuthUser.resolvedProfilePhotoUrl` so empty / whitespace
/// strings collapse to `nil` before they reach the `AsyncImage`. Parents
/// supply `.frame(...)` and `.clipShape(Circle())` to size the result.
struct UserAvatarView: View {

    let urlString: String?
    let iconSize: CGFloat

    init(urlString: String?, iconSize: CGFloat = 28) {
        self.urlString = urlString
        self.iconSize = iconSize
    }

    var body: some View {
        if let urlString, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                fallback
            }
        } else {
            fallback
        }
    }

    private var fallback: some View {
        ZStack {
            Color.white.opacity(0.08)
            Image(systemName: "person.fill")
                .font(.system(size: iconSize, weight: .regular))
                .foregroundStyle(AppColors.primaryText.opacity(0.4))
        }
    }
}

#Preview("UserAvatarView — variants") {
    HStack(spacing: 24) {
        UserAvatarView(urlString: nil, iconSize: 18)
            .frame(width: 36, height: 36)
            .clipShape(Circle())
        UserAvatarView(urlString: "   ", iconSize: 28)
            .frame(width: 56, height: 56)
            .clipShape(Circle())
        UserAvatarView(urlString: nil, iconSize: 60)
            .frame(width: 120, height: 120)
            .clipShape(Circle())
    }
    .padding()
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}

// MARK: - PressableButtonStyle

/// Plain button style with subtle press feedback (slight scale + opacity)
/// shared across the app so taps feel responsive without breaking the
/// existing visual layouts. Hosted in AppLogo.swift to keep target
/// membership trivial — same approach used for `UserAvatarView`.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    /// Replacement for `.plain` that adds a tap scale + opacity feedback.
    /// Use everywhere the existing code already uses `.buttonStyle(.plain)`.
    static var pressable: PressableButtonStyle { PressableButtonStyle() }
}
