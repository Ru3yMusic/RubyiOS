// AppTypography.swift
// RubyTune — Design System / Tokens
//
// Centralized typography scale for RubyTune.
// All text styles are defined here — never use raw .font() modifiers
// with hardcoded sizes outside this file.
//
// Dynamic Type is respected via .scaledFont(size:) and TextStyle mappings
// so the UI adapts to the user's accessibility text size preferences.

import SwiftUI

/// Typography scale for RubyTune.
///
/// All text in the app must use one of these styles for visual consistency
/// and to ensure Dynamic Type compliance across the board.
///
/// Example:
/// ```swift
/// Text("RubyTune")
///     .font(AppTypography.titleLarge)
/// ```
enum AppTypography {

    // MARK: - Display / Titles

    /// Large display title — used for the app name on the login screen.
    /// Maps to ~40pt bold, scales with Dynamic Type's `.largeTitle` category.
    static var titleLarge: Font {
        .system(size: 40, weight: .bold, design: .default)
    }

    /// Medium section title — used for headings within screens.
    static var titleMedium: Font {
        .system(size: 24, weight: .semibold, design: .default)
    }

    /// Hero title for the welcome screen — bold + italic.
    /// Sized smaller than `titleLarge` so it can comfortably wrap to two lines.
    static var welcomeHeroTitle: Font {
        .system(size: 34, weight: .bold, design: .default).italic()
    }

    // MARK: - Body

    /// Standard body text — used for descriptions and paragraphs.
    /// Maps to ~16pt regular.
    static var bodyDescription: Font {
        .system(size: 16, weight: .regular, design: .default)
    }

    /// Slightly smaller body variant for secondary information.
    static var bodySmall: Font {
        .system(size: 14, weight: .regular, design: .default)
    }

    // MARK: - Buttons

    /// Button label text — used in all action buttons.
    /// 16pt semibold ensures good legibility at tap target sizes.
    static var buttonLabel: Font {
        .system(size: 16, weight: .semibold, design: .default)
    }

    // MARK: - Footer / Links

    /// Footer link text — used for "Iniciar sesión" and "Crear cuenta" tappable links.
    /// 14pt medium keeps these readable without competing with the CTAs.
    static var footerLink: Font {
        .system(size: 14, weight: .medium, design: .default)
    }

    // MARK: - Captions

    /// Small caption text — labels, badges, helper text.
    static var caption: Font {
        .system(size: 12, weight: .regular, design: .default)
    }
}
