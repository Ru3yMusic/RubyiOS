// RegisterStepIndicator.swift
// RubyTune — Design System / Atoms
//
// A horizontal row of equal-width segments that visualises progress through
// a multi-step flow (e.g. the 5-step register wizard). Stateless — the
// parent passes the active step.

import SwiftUI

/// A horizontal row of equal-width segment bars used to indicate progress
/// inside a multi-step flow.
///
/// Stateless atom. The parent owns `currentStep` (1-based) and re-renders
/// when it changes. Filled segments use `AppColors.stepIndicatorActive`;
/// pending segments use `AppColors.stepIndicatorInactive`.
///
/// Usage:
/// ```swift
/// RegisterStepIndicator(totalSteps: 5, currentStep: 1)
/// ```
struct RegisterStepIndicator: View {

    // MARK: - Properties

    /// Total number of segments to render. Values < 1 render nothing.
    let totalSteps: Int

    /// Index of the currently active step, **1-based**. Out-of-range values
    /// are clamped — they don't crash.
    let currentStep: Int

    /// Height of each segment.
    let segmentHeight: CGFloat

    /// Spacing between segments.
    let spacing: CGFloat

    // MARK: - Initializer

    init(
        totalSteps: Int,
        currentStep: Int,
        segmentHeight: CGFloat = 4,
        spacing: CGFloat = AppSpacing.xs
    ) {
        self.totalSteps = totalSteps
        self.currentStep = currentStep
        self.segmentHeight = segmentHeight
        self.spacing = spacing
    }

    // MARK: - Body

    var body: some View {
        // Clamp the active count once so each segment can compare against it
        // inline without re-evaluating the bounds in every iteration.
        let activeCount = min(max(currentStep, 0), totalSteps)

        return HStack(spacing: spacing) {
            ForEach(0..<max(totalSteps, 0), id: \.self) { index in
                Capsule()
                    .fill(index < activeCount
                          ? AppColors.stepIndicatorActive
                          : AppColors.stepIndicatorInactive)
                    .frame(height: segmentHeight)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    // MARK: - Helpers

    /// VoiceOver string read for the indicator as a whole.
    private var accessibilityDescription: String {
        guard totalSteps > 0 else { return "" }
        let humanStep = min(max(currentStep, 1), totalSteps)
        return "Paso \(humanStep) de \(totalSteps)"
    }
}

// MARK: - Preview

#Preview("RegisterStepIndicator — Variants") {
    VStack(spacing: AppSpacing.lg) {
        RegisterStepIndicator(totalSteps: 5, currentStep: 1)
        RegisterStepIndicator(totalSteps: 5, currentStep: 2)
        RegisterStepIndicator(totalSteps: 5, currentStep: 3)
        RegisterStepIndicator(totalSteps: 5, currentStep: 5)
    }
    .padding(AppSpacing.xl)
    .background(AppColors.primaryBackground)
    .preferredColorScheme(.dark)
}
