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

    // MARK: - Welcome Screen Gradient
    //
    // Three-stop vertical gradient used as the base background of the welcome
    // (a.k.a. login) screen. Stops match the Figma spec:
    //   0%  → #DA4B65   (rose)
    //   36% → #370000   (deep maroon)
    //   93% → #000000   (black)

    /// Top stop of the welcome gradient (#DA4B65).
    static let welcomeGradientTop = Color(red: 218.0 / 255.0, green: 75.0 / 255.0, blue: 101.0 / 255.0)

    /// Middle stop of the welcome gradient (#370000).
    static let welcomeGradientMid = Color(red: 55.0 / 255.0, green: 0.0, blue: 0.0)

    /// Bottom stop of the welcome gradient (#000000).
    static let welcomeGradientBottom = Color.black

    /// Opacity applied to the background image slider on top of the welcome
    /// gradient. Kept as a semantic token so designers can tune it once.
    static let welcomeBackgroundImageOpacity: Double = 0.10

    // MARK: - Welcome Screen Buttons
    //
    // The welcome screen exposes three CTAs with distinct backgrounds.
    // These tokens are explicit (not Google-branded) because the design
    // overrides the official Google white palette in favor of a dark gray.

    /// Background of the dark-style "Continuar con Google" button on the welcome screen.
    static let googleButtonDarkBackground = Color(red: 0.15, green: 0.15, blue: 0.18)

    /// Foreground (label + icon) of the dark-style Google button.
    static let googleButtonDarkText = Color.white

    /// Background of the white "Iniciar sesión" button on the welcome screen.
    static let signInButtonBackground = Color.white

    /// Foreground (label) of the white "Iniciar sesión" button.
    static let signInButtonText = Color.black

    /// Background of the red "Crear Cuenta" button (#FF1414).
    static let createAccountBackground = Color(red: 1.0, green: 20.0 / 255.0, blue: 20.0 / 255.0)

    /// Foreground (label) of the red "Crear Cuenta" button.
    static let createAccountText = Color.white

    // MARK: - Register Wizard Gradient
    //
    // Vertical four-stop gradient used as the base background of every
    // screen inside the multi-step register wizard. Stops match the Figma
    // mobile spec for the wizard:
    //   0%   → #E23C3C   (warm red)
    //   6%   → #AA000C   (deep red)
    //   75%  → #070707   (near-black)
    //   100% → #000000   (black)

    /// Top stop of the register wizard gradient (#E23C3C).
    static let registerGradientTop = Color(red: 226.0 / 255.0, green: 60.0 / 255.0, blue: 60.0 / 255.0)

    /// Upper-mid stop of the register wizard gradient (#AA000C).
    static let registerGradientUpperMid = Color(red: 170.0 / 255.0, green: 0.0, blue: 12.0 / 255.0)

    /// Lower-mid stop of the register wizard gradient (#070707).
    static let registerGradientLowerMid = Color(red: 7.0 / 255.0, green: 7.0 / 255.0, blue: 7.0 / 255.0)

    /// Bottom stop of the register wizard gradient (#000000).
    static let registerGradientBottom = Color.black

    // MARK: - Pill Inputs
    //
    // Translucent "pill" text inputs used inside the register wizard.
    // Distinct from `AppTextField` which targets the OTP-style flow.

    /// Background fill of pill-style text fields (white at low opacity).
    static let pillFieldBackground = Color.white.opacity(0.12)

    /// Subtle border for pill-style text fields when not focused.
    static let pillFieldBorder = Color.white.opacity(0.20)

    /// Foreground (typed text) color for pill-style fields.
    static let pillFieldText = Color.white

    /// Placeholder color for pill-style fields.
    static let pillFieldPlaceholder = Color.white.opacity(0.55)

    // MARK: - Step Indicator
    //
    // Used by `RegisterStepIndicator` and any other multi-step progress UI.
    // Reuses pagination semantics but exposes its own tokens so the styling
    // can diverge later (e.g. brand-red active segment) without churning
    // the carousel dots.

    /// Filled segment of a step indicator (already-completed or current step).
    static let stepIndicatorActive = Color.white

    /// Empty segment of a step indicator (pending step).
    static let stepIndicatorInactive = Color.white.opacity(0.25)

    // MARK: - Pagination

    /// Active dot in a pagination indicator (e.g. background slider on welcome).
    static let paginationDotActive = Color.white.opacity(0.95)

    /// Inactive dot in a pagination indicator.
    static let paginationDotInactive = Color.white.opacity(0.35)

    // MARK: - Utility

    /// Error state text color.
    static let errorText = Color(red: 1.0, green: 0.38, blue: 0.38)

    /// Disabled state opacity applied on top of any color.
    static let disabledOpacity: Double = 0.40
}
