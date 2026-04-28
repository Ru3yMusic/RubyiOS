// RegisterPasswordView.swift
// RubyTune — Presentation / Features / Authentication / Register / Password
//
// PRESENTATIONAL view for step 2 of the register wizard.
// Receives bindings for password + confirmPassword and a single
// "continue" callback. All chrome (gradient / back button / step
// indicator) lives in `RegisterScreenScaffold`, supplied by the
// Container.

import SwiftUI

/// Step 2 of the register wizard: ask the user to create a password.
///
/// Layout (top to bottom):
/// 1. Two-tone hero title ("Crea una" / "contraseña").
/// 2. Pill-style password input (with eye toggle).
/// 3. Pill-style confirmation input (with eye toggle).
/// 4. Centered red "Continuar" pill button at the bottom.
struct RegisterPasswordView: View {

    @Binding var password: String
    @Binding var confirmPassword: String
    let onContinueTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            heroTitle
                .padding(.top, AppSpacing.xl)

            AppPasswordField(text: $password, placeholder: "Contraseña")
                .padding(.top, AppSpacing.md)

            AppPasswordField(text: $confirmPassword, placeholder: "Confirmar contraseña")

            Spacer()

            HStack {
                Spacer()
                RegisterPrimaryButton(title: "Continuar", action: onContinueTap)
                Spacer()
            }
        }
    }

    /// "Crea una" (white) + "contraseña" (brand-red light) — two stacked
    /// Text views to allow per-line color per the Figma spec.
    private var heroTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Crea una")
                .foregroundStyle(AppColors.primaryText)
            Text("contraseña")
                .foregroundStyle(AppColors.brandRedLight)
        }
        .font(.system(size: 32, weight: .bold))
    }
}

#Preview("RegisterPasswordView") {
    RegisterPasswordView(
        password: .constant(""),
        confirmPassword: .constant(""),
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
