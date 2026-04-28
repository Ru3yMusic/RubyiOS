// RegisterEmailView.swift
// RubyTune — Presentation / Features / Authentication / Register / Email
//
// PRESENTATIONAL view for step 1 of the register wizard.
// Receives the email binding and a single "continue" callback.
// All chrome (gradient / back button / step indicator) lives in
// `RegisterScreenScaffold`, supplied by the Container.

import SwiftUI

/// Step 1 of the register wizard: ask the user for an email address.
///
/// Layout (top to bottom):
/// 1. Two-tone hero title ("Ingresa tu correo" / "electrónico").
/// 2. Short description.
/// 3. Pill-style email input.
/// 4. Centered red "Continuar" pill button at the bottom.
struct RegisterEmailView: View {

    @Binding var email: String
    let onContinueTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            heroTitle
                .padding(.top, AppSpacing.xl)

            Text("Usaremos este correo para crear tu cuenta en RubyTune.")
                .font(AppTypography.bodyDescription)
                .foregroundStyle(AppColors.primaryText.opacity(0.85))

            PillTextField(
                text: $email,
                placeholder: "tucorreo@ejemplo.com",
                contentType: .email
            )
            .padding(.top, AppSpacing.md)

            Spacer()

            HStack {
                Spacer()
                RegisterPrimaryButton(title: "Continuar", action: onContinueTap)
                Spacer()
            }
        }
    }

    /// "Ingresa tu correo" (white) + "electrónico" (brand-red light) —
    /// two stacked Text views to allow per-line color per the Figma spec.
    private var heroTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Ingresa tu correo")
                .foregroundStyle(AppColors.primaryText)
            Text("electrónico")
                .foregroundStyle(AppColors.brandRedLight)
        }
        .font(.system(size: 32, weight: .bold))
    }
}

#Preview("RegisterEmailView") {
    RegisterEmailView(email: .constant(""), onContinueTap: {})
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
