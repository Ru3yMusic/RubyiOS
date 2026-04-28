// OnboardingCompleteView.swift
// RubyTune — Presentation / Features / Onboarding
//
// Purely presentational confirmation screen shown right after the user
// finishes picking their favourite artists. Two terminal CTAs:
//   - "Escuchar ahora" → start playback immediately on Home
//   - "Ahora no"       → land on Home with playback paused
//
// Container handles the actual navigation; this view just exposes the
// two callbacks and the visual layout.

import SwiftUI

/// Stateless confirmation screen at the end of onboarding.
struct OnboardingCompleteView: View {

    // MARK: - Inputs

    let onListenNow: () -> Void
    let onLater: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            background

            VStack(spacing: 28) {
                Spacer()

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72, weight: .regular))
                    .foregroundStyle(AppColors.primaryText)

                heading

                Spacer()

                actions
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Sections

    private var background: some View {
        LinearGradient(
            stops: [
                .init(color: AppColors.registerGradientTop, location: 0.00),
                .init(color: AppColors.registerGradientUpperMid, location: 0.06),
                .init(color: AppColors.registerGradientLowerMid, location: 0.75),
                .init(color: AppColors.registerGradientBottom, location: 1.00)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var heading: some View {
        VStack(spacing: 12) {
            Text("¡Listo para escuchar!")
                .font(.title.weight(.bold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)

            Text("Hemos preparado música a tu gusto.")
                .font(.body)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
    }

    private var actions: some View {
        VStack(spacing: 16) {
            RegisterPrimaryButton(title: "Escuchar ahora", action: onListenNow)

            Button("Ahora no", action: onLater)
                .buttonStyle(.plain)
                .font(.body.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText)
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingCompleteView(
        onListenNow: {},
        onLater: {}
    )
    .preferredColorScheme(.dark)
}
