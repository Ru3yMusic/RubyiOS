// BackgroundSlider.swift
// RubyTune — Design System / Atoms
//
// Renders the currently selected background image of a multi-slide carousel,
// applying a configurable opacity. Falls back to a transparent layer when
// the asset doesn't exist (so the screen never crashes during development
// while real images aren't yet added to Assets.xcassets).
//
// This atom is intentionally stateless — the parent owns the index and the
// timer. It only knows how to render "the image at currentIndex" with a
// smooth crossfade between changes.

import SwiftUI

/// Stateless background image atom for a slide carousel.
///
/// Designed to live behind UI content (z-index lowest), with a low opacity
/// so the gradient/text on top remain dominant. The crossfade between
/// slides is driven by SwiftUI's implicit animation when `currentIndex`
/// changes.
///
/// Usage:
/// ```swift
/// BackgroundSlider(
///     assetNames: ["authBackground1", "authBackground2", "authBackground3"],
///     currentIndex: 0,
///     opacity: AppColors.welcomeBackgroundImageOpacity
/// )
/// ```
struct BackgroundSlider: View {

    // MARK: - Properties

    /// Asset catalog names of the images that compose the slider.
    /// If an entry is missing in `Assets.xcassets`, that slide renders as
    /// transparent — never crashes.
    let assetNames: [String]

    /// Index of the slide currently being shown. Wrapped via modulo, so
    /// values out of range still resolve to a valid slide.
    let currentIndex: Int

    /// Opacity applied to the rendered image (0.0 ... 1.0).
    let opacity: Double

    /// Duration of the crossfade animation between slides.
    let crossfadeDuration: Double

    // MARK: - Initializer

    init(
        assetNames: [String],
        currentIndex: Int,
        opacity: Double = AppColors.welcomeBackgroundImageOpacity,
        crossfadeDuration: Double = 0.6
    ) {
        self.assetNames = assetNames
        self.currentIndex = currentIndex
        self.opacity = opacity
        self.crossfadeDuration = crossfadeDuration
    }

    // MARK: - Body

    var body: some View {
        Group {
            if let name = currentAssetName, UIImage(named: name) != nil {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .opacity(opacity)
                    // .id(name) ensures SwiftUI treats each slide as a
                    // distinct view, enabling the implicit crossfade.
                    .id(name)
                    .transition(.opacity)
            } else {
                // Safe fallback: transparent layer so the gradient below
                // remains visible while real assets are not yet in the
                // catalog. Uses the asset name (or "no-asset") as identity
                // so the crossfade still triggers when changing slides
                // even with all assets missing.
                Color.clear
                    .id(currentAssetName ?? "no-asset-\(currentIndex)")
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: crossfadeDuration), value: currentIndex)
        .accessibilityHidden(true) // Decorative — described by the dots indicator.
    }

    // MARK: - Helpers

    /// Returns the asset name for the current index, wrapping out-of-range
    /// values via modulo. Returns `nil` only when `assetNames` is empty.
    private var currentAssetName: String? {
        guard !assetNames.isEmpty else { return nil }
        let count = assetNames.count
        let safeIndex = ((currentIndex % count) + count) % count
        return assetNames[safeIndex]
    }
}

// MARK: - Previews

#Preview("BackgroundSlider — Fallback (no assets)") {
    ZStack {
        LinearGradient(
            colors: [AppColors.welcomeGradientTop, AppColors.welcomeGradientBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        BackgroundSlider(
            assetNames: ["authBackground1", "authBackground2", "authBackground3"],
            currentIndex: 0
        )
    }
    .preferredColorScheme(.dark)
}
