// AppRadius.swift
// RubyTune — Design System / Tokens
//
// Corner radius scale for all rounded UI surfaces.
// Consistent radius values create visual cohesion across the design.

import SwiftUI

/// Corner radius scale for RubyTune UI components.
///
/// All `cornerRadius` and `clipShape(RoundedRectangle(...))` calls
/// must reference values from this enum.
///
/// Example:
/// ```swift
/// RoundedRectangle(cornerRadius: AppRadius.button)
/// ```
enum AppRadius {

    // MARK: - Scale

    /// Extra small radius — 4pt. For subtle rounding on tags and badges.
    static let xs: CGFloat = 4

    /// Small radius — 8pt. For input fields and small surfaces.
    static let sm: CGFloat = 8

    /// Card radius — 16pt. For bottom sheets, modal cards, and content tiles.
    static let card: CGFloat = 16

    /// Button radius — 28pt. Produces the pill/capsule shape for action buttons.
    /// At a button height of 56pt, a radius of 28pt gives a perfect half-circle on the ends.
    static let button: CGFloat = 28

    /// Circle — use `.clipShape(Circle())` directly instead of this value.
    /// Provided as a semantic reference for avatar and icon frames.
    static let circle: CGFloat = 999
}
