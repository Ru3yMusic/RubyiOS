// PaginationDots.swift
// RubyTune — Design System / Atoms
//
// A row of small circular dots that indicate the current position
// inside a paginated set (e.g. an image carousel or onboarding slides).
// Stateless and purely presentational — receives the active index.

import SwiftUI

/// A horizontal row of pagination dots.
///
/// Stateless atom: the parent owns `currentIndex` and re-renders when it
/// changes. The active dot uses `AppColors.paginationDotActive`; the rest
/// use `AppColors.paginationDotInactive`.
///
/// Optionally interactive: when `onDotTap` is provided, each dot becomes
/// tappable and calls the closure with its own index. When `nil`, dots are
/// purely decorative.
///
/// Usage:
/// ```swift
/// PaginationDots(count: 3, currentIndex: 1)
/// PaginationDots(count: 3, currentIndex: 1) { index in
///     currentSlideIndex = index
/// }
/// ```
struct PaginationDots: View {

    // MARK: - Properties

    /// Total number of dots to render. Values < 1 render nothing.
    let count: Int

    /// Index of the currently active dot. Out-of-range values render no
    /// active dot — they don't crash.
    let currentIndex: Int

    /// Diameter of each dot, in points.
    let dotSize: CGFloat

    /// Spacing between dots.
    let spacing: CGFloat

    /// Optional handler called with the tapped dot's index. When `nil`, the
    /// dots are non-interactive (decorative only).
    let onDotTap: ((Int) -> Void)?

    // MARK: - Initializer

    init(
        count: Int,
        currentIndex: Int,
        dotSize: CGFloat = 8,
        spacing: CGFloat = AppSpacing.xs,
        onDotTap: ((Int) -> Void)? = nil
    ) {
        self.count = count
        self.currentIndex = currentIndex
        self.dotSize = dotSize
        self.spacing = spacing
        self.onDotTap = onDotTap
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<max(count, 0), id: \.self) { index in
                dot(at: index)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    // MARK: - Private Subviews

    @ViewBuilder
    private func dot(at index: Int) -> some View {
        let circle = Circle()
            .fill(index == currentIndex
                  ? AppColors.paginationDotActive
                  : AppColors.paginationDotInactive)
            .frame(width: dotSize, height: dotSize)

        if let onDotTap {
            Button {
                onDotTap(index)
            } label: {
                circle
                    // Expand the hit-test area so the dot is comfortably
                    // tappable without enlarging its visual size.
                    .padding(spacing / 2)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            circle
        }
    }

    // MARK: - Helpers

    private var accessibilityDescription: String {
        guard count > 0 else { return "" }
        let humanIndex = min(max(currentIndex, 0), count - 1) + 1
        return "Imagen \(humanIndex) de \(count)"
    }
}

// MARK: - Previews

#Preview("PaginationDots — Variants") {
    VStack(spacing: AppSpacing.lg) {
        PaginationDots(count: 3, currentIndex: 0)
        PaginationDots(count: 3, currentIndex: 1)
        PaginationDots(count: 3, currentIndex: 2)
        PaginationDots(count: 5, currentIndex: 3)
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
