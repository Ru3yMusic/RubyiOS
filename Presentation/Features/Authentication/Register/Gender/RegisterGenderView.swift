// RegisterGenderView.swift
// RubyTune — Presentation / Features / Authentication / Register / Gender
//
// PRESENTATIONAL view for step 4 of the register wizard.
// Renders a hero title, a vertical stack of pill options (one per
// `GenderOption`), and the standard "Continuar" button. The active pill
// uses a brand-red fill / border to communicate selection.

import SwiftUI

/// Step 4 of the register wizard: ask the user to pick how they identify.
struct RegisterGenderView: View {

    let options: [GenderOption]
    @Binding var selected: GenderOption?
    let onContinueTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            heroTitle
                .padding(.top, AppSpacing.xl)

            VStack(spacing: AppSpacing.sm) {
                ForEach(options) { option in
                    optionPill(option)
                }
            }
            .padding(.top, AppSpacing.md)

            Spacer()

            HStack {
                Spacer()
                RegisterPrimaryButton(title: "Continuar", action: onContinueTap)
                Spacer()
            }
        }
    }

    private var heroTitle: some View {
        Text("¿Cómo te identificas?")
            .font(.system(size: 32, weight: .bold))
            .foregroundStyle(AppColors.primaryText)
    }

    private func optionPill(_ option: GenderOption) -> some View {
        let isSelected = selected == option

        return Button {
            selected = option
        } label: {
            Text(option.displayName)
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.md)
                .background(
                    isSelected
                        ? AppColors.brandRed.opacity(0.6)
                        : Color.white.opacity(0.08)
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? AppColors.brandRedLight : Color.white.opacity(0.18),
                        lineWidth: isSelected ? 1.5 : 1.0
                    )
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.displayName)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview("RegisterGenderView") {
    RegisterGenderView(
        options: GenderOption.allCases,
        selected: .constant(nil),
        onContinueTap: {}
    )
    .padding(AppSpacing.lg)
    .background(
        LinearGradient(
            colors: [
                AppColors.registerGradientTop,
                AppColors.registerGradientUpperMid,
                AppColors.registerGradientLowerMid,
                AppColors.registerGradientBottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    )
    .preferredColorScheme(.dark)
}
