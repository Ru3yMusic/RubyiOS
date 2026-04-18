// AppColors.swift
// RubyTune — Design System / Tokens
//
// Single source of truth for all colors used in the application.
// Never use raw Color literals outside this file.
//
// Since RubyTune is a dark-first app, these are defined as static
// Color values rather than asset catalog entries. If light mode
// support is added in the future, migrate to Color(named:) with
// dark/light variants in Assets.xcassets.

import SwiftUI

/// Centralized color palette for RubyTune.
///
/// All UI components must reference colors through this enum.
/// This ensures brand consistency and makes palette changes trivial.
///
/// Example:
/// ```swift
/// Text("RubyTune")
///     .foregroundStyle(AppColors.primaryText)
/// ```
enum AppColors {

    // MARK: - Backgrounds

    /// Deep dark background — the primary surface for all screens.
    static let primaryBackground = Color(red: 0.07, green: 0.07, blue: 0.09)

    /// Slightly elevated surface for cards and modals.
    static let secondaryBackground = Color(red: 0.12, green: 0.12, blue: 0.15)

    // MARK: - Text

    /// Primary text color — pure white for maximum contrast on dark backgrounds.
    static let primaryText = Color.white

    /// Secondary text — white at 70% opacity for subtitles and captions.
    static let secondaryText = Color.white.opacity(0.70)

    // MARK: - Brand

    /// RubyTune signature red — used for the logo, accents, and interactive elements.
    static let brandRed = Color(red: 0.87, green: 0.15, blue: 0.25)

    /// A slightly lighter variant of brand red for hover/pressed states.
    static let brandRedLight = Color(red: 0.95, green: 0.28, blue: 0.37)

    // MARK: - Buttons

    /// Google Sign-In button background — must be white per Google brand guidelines.
    static let googleButtonBackground = Color.white

    /// Google Sign-In button text — must be dark on white background.
    static let googleButtonText = Color(red: 0.20, green: 0.20, blue: 0.20)

    /// Border color for outlined/secondary action buttons.
    static let outlineButtonBorder = Color.white

    /// Text color for outlined/secondary action buttons.
    static let outlineButtonText = Color.white

    // MARK: - Overlay / Gradient

    /// Top end of the login background gradient — fully transparent.
    static let overlayGradientStart = Color.clear

    /// Bottom end of the login background gradient — near-black with strong opacity.
    static let overlayGradientEnd = Color.black.opacity(0.85)

    // MARK: - Utility

    /// Error state text color.
    static let errorText = Color(red: 1.0, green: 0.38, blue: 0.38)

    /// Disabled state opacity applied on top of any color.
    static let disabledOpacity: Double = 0.40
}
