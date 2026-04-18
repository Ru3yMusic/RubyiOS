// AppSpacing.swift
// RubyTune — Design System / Tokens
//
// Spacing scale for margins, paddings, and gaps.
// All layout values must reference this enum — never use raw CGFloat literals.
//
// Scale follows a base-4 system (4, 8, 16, 24, 32, 48, 64)
// which aligns with iOS HIG recommendations and produces
// visually harmonious layouts.

import SwiftUI

/// Spacing scale for RubyTune layouts.
///
/// Use these constants for all `padding`, `spacing`, and frame values.
/// This ensures the layout responds consistently to design changes.
///
/// Example:
/// ```swift
/// VStack(spacing: AppSpacing.md) { ... }
///     .padding(.horizontal, AppSpacing.xl)
/// ```
enum AppSpacing {

    // MARK: - Scale

    /// Extra small — 4pt. For tight internal padding (icon insets, badge padding).
    static let xs: CGFloat = 4

    /// Small — 8pt. For compact spacing between related elements.
    static let sm: CGFloat = 8

    /// Medium — 16pt. The default spacing unit. Used for section padding and gaps.
    static let md: CGFloat = 16

    /// Large — 24pt. For separation between distinct content groups.
    static let lg: CGFloat = 24

    /// Extra large — 32pt. For major layout sections or generous padding.
    static let xl: CGFloat = 32

    /// Double extra large — 48pt. For dramatic spacing in hero/splash areas.
    static let xxl: CGFloat = 48

    /// Triple extra large — 64pt. For full-screen vertical breathing room.
    static let xxxl: CGFloat = 64

    // MARK: - Semantic Aliases

    /// Standard horizontal screen padding applied to the content insets.
    static let screenHorizontal: CGFloat = xl       // 32pt

    /// Horizontal padding for action buttons on the login screen.
    static let buttonHorizontal: CGFloat = xxl      // 48pt — narrower than screen edge

    /// Bottom safe area padding above the footer links.
    static let footerBottom: CGFloat = xl           // 40pt ≈ 32pt + safe area
}
