// RegisterScreenScaffold.swift
// RubyTune — Design System / Molecules
//
// Shared chrome for every screen of the multi-step register wizard.
// Provides: vertical red→black gradient background, top-leading back
// button, content slot in the middle, and a 5-segment step indicator
// at the bottom. The default NavigationBar is hidden so the design
// stays consistent across all wizard steps.

import SwiftUI

/// Container that wraps each register-wizard screen with the shared layout
/// (gradient + back button + step indicator) and delegates the middle slot
/// to its `content` closure.
///
/// Usage:
/// ```swift
/// RegisterScreenScaffold(currentStep: 1, onBack: { dismiss() }) {
///     VStack { ... step UI ... }
/// }
/// ```
struct RegisterScreenScaffold<Content: View>: View {

    /// 1-based index of the active step inside the wizard (1...5).
    let currentStep: Int

    /// Action invoked when the user taps the back button.
    let onBack: () -> Void

    /// The screen-specific content rendered between the back button and
    /// the step indicator.
    let content: () -> Content

    init(
        currentStep: Int,
        onBack: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.currentStep = currentStep
        self.onBack = onBack
        self.content = content
    }

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: 0) {
                AuthBackButton(action: onBack)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.md)

                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.horizontal, AppSpacing.screenHorizontal)

                RegisterStepIndicator(totalSteps: 5, currentStep: currentStep)
                    .frame(maxWidth: 200)
                    .padding(.bottom, AppSpacing.xxl)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var backgroundGradient: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: AppColors.registerGradientTop,      location: 0.00),
                Gradient.Stop(color: AppColors.registerGradientUpperMid, location: 0.06),
                Gradient.Stop(color: AppColors.registerGradientLowerMid, location: 0.75),
                Gradient.Stop(color: AppColors.registerGradientBottom,   location: 1.00)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

#Preview("RegisterScreenScaffold — Step 1") {
    RegisterScreenScaffold(currentStep: 1, onBack: {}) {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Ingresa tu correo\nelectrónico")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)

            Text("Usaremos este correo para crear tu cuenta en RubyTune.")
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(.top, AppSpacing.xl)
    }
    .preferredColorScheme(.dark)
}
