// RegisterNameView.swift
// RubyTune — Presentation / Features / Authentication / Register / Name
//
// PRESENTATIONAL view for step 5 (final) of the register wizard.
// Renders: hero title, name input, terms-of-use copy with policy link,
// two optional preference toggles, two required acceptance checkboxes,
// and the "Crear cuenta" button.
//
// All chrome (gradient / back button / step indicator) lives in
// `RegisterScreenScaffold`, supplied by the Container.

import SwiftUI

/// Step 5 of the register wizard: capture the user's display name and the
/// terms/privacy acceptance flags.
struct RegisterNameView: View {

    @Binding var name: String
    @Binding var termsAccepted: Bool
    @Binding var privacyAccepted: Bool
    @Binding var marketingOptOut: Bool
    @Binding var dataSharingAccepted: Bool

    let onCreateTap: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                heroTitle
                    .padding(.top, AppSpacing.xl)

                PillTextField(
                    text: $name,
                    placeholder: "Nombre completo",
                    contentType: .text
                )

                Text("Este nombre será visible en tu perfil.")
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.primaryText.opacity(0.7))

                termsSection
                togglesSection
                checkboxesSection

                HStack {
                    Spacer()
                    RegisterPrimaryButton(title: "Crear cuenta", action: onCreateTap)
                    Spacer()
                }
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.lg)
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Sections

    /// "¿Cual es tu" (white) + "nombre?" (brand-red light).
    private var heroTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("¿Cual es tu")
                .foregroundStyle(AppColors.primaryText)
            Text("nombre?")
                .foregroundStyle(AppColors.brandRedLight)
        }
        .font(.system(size: 32, weight: .bold))
    }

    private var termsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Términos de uso")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)

            Text("Al seleccionar Crear cuenta, confirmas que leíste cómo procesamos tus datos personales en nuestra Política de Privacidad")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.primaryText.opacity(0.7))

            Text("Política de Privacidad")
                .font(AppTypography.footerLink)
                .foregroundStyle(AppColors.brandRedLight)
        }
    }

    private var togglesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            toggleRow(
                isOn: $marketingOptOut,
                text: "Prefiero no recibir publicidad de RedMusic"
            )
            toggleRow(
                isOn: $dataSharingAccepted,
                text: "Acepto compartir los datos de mi registro con los proveedores de contenido de RedMusic para fines publicitarios"
            )
        }
        .tint(AppColors.brandRed)
    }

    private var checkboxesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            checkboxRow(
                isOn: $termsAccepted,
                label: "Acepto los Términos y Condiciones"
            )
            checkboxRow(
                isOn: $privacyAccepted,
                label: "Acepto la Política de privacidad"
            )
        }
    }

    // MARK: - Helpers

    private func toggleRow(isOn: Binding<Bool>, text: String) -> some View {
        Toggle(isOn: isOn) {
            Text(text)
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.primaryText)
        }
    }

    private func checkboxRow(isOn: Binding<Bool>, label: String) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                Image(systemName: isOn.wrappedValue ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20))
                    .foregroundStyle(
                        isOn.wrappedValue
                            ? AppColors.brandRedLight
                            : AppColors.primaryText.opacity(0.7)
                    )
                Text(label)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.primaryText)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("RegisterNameView") {
    RegisterNameView(
        name: .constant(""),
        termsAccepted: .constant(false),
        privacyAccepted: .constant(false),
        marketingOptOut: .constant(false),
        dataSharingAccepted: .constant(false),
        onCreateTap: {}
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
