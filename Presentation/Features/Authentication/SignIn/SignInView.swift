// SignInView.swift
// RubyTune — Presentation / Features / Authentication / SignIn
//
// PRESENTATIONAL component for the email + password sign-in screen.
//
// Visual style mirrors the register wizard (red→black gradient, pill
// inputs, red CTA) so the auth surface reads as a coherent set. The
// chrome (gradient + back button) is owned here directly because this
// screen sits outside the wizard's 5-step indicator.
//
// All state and side effects live in the Container — this view is
// pure props-in / callbacks-out.

import SwiftUI

/// Presentational view for the "Inicia Sesión" screen.
struct SignInView: View {

    // MARK: - Props

    @Binding var email: String
    @Binding var password: String

    let onBackTap: () -> Void
    let onForgotPasswordTap: () -> Void
    let onSubmitTap: () -> Void
    let onCreateAccountTap: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: 0) {
                AuthBackButton(action: onBackTap)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.md)

                ScrollView {
                    VStack(spacing: AppSpacing.lg) {
                        brandHeader
                            .padding(.top, AppSpacing.lg)

                        heroTitle
                            .padding(.top, AppSpacing.lg)

                        inputs
                            .padding(.top, AppSpacing.md)

                        forgotPasswordLink
                            .frame(maxWidth: .infinity, alignment: .trailing)

                        RegisterPrimaryButton(title: "Ingresar", action: onSubmitTap)
                            .padding(.top, AppSpacing.md)
                    }
                    .padding(.horizontal, AppSpacing.screenHorizontal)
                    .padding(.bottom, AppSpacing.xl)
                }

                createAccountFooter
                    .padding(.bottom, AppSpacing.footerBottom)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Subviews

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

    private var brandHeader: some View {
        VStack(spacing: AppSpacing.sm) {
            AppLogo(size: 56)

            Text("RubyTune")
                .font(AppTypography.titleMedium)
                .foregroundStyle(AppColors.primaryText)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("RubyTune")
        .accessibilityAddTraits(.isHeader)
    }

    /// "Inicia" (white) + "Sesión" (brand-red light) — matches the register
    /// wizard's two-tone hero style.
    private var heroTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Inicia")
                .foregroundStyle(AppColors.primaryText)
            Text("Sesión")
                .foregroundStyle(AppColors.brandRedLight)
        }
        .font(.system(size: 32, weight: .bold))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inputs: some View {
        VStack(spacing: AppSpacing.md) {
            PillTextField(
                text: $email,
                placeholder: "Ingresa tu correo",
                contentType: .email
            )

            AppPasswordField(
                text: $password,
                placeholder: "Ingresa tu contraseña"
            )
        }
    }

    private var forgotPasswordLink: some View {
        // Disabled on purpose — recovery flow is not implemented yet.
        Button(action: onForgotPasswordTap) {
            Text("¿Olvidaste tu contraseña?")
                .font(AppTypography.footerLink)
                .foregroundStyle(AppColors.primaryText.opacity(0.85))
        }
        .buttonStyle(.plain)
        .disabled(true)
        .accessibilityHint("Próximamente")
    }

    private var createAccountFooter: some View {
        HStack(spacing: AppSpacing.xs) {
            Text("¿No tienes cuenta?")
                .font(AppTypography.footerLink)
                .foregroundStyle(AppColors.secondaryText)

            SecondaryActionButton(
                title: "Crear cuenta",
                accessibilityHint: "Ir a la pantalla de registro",
                action: onCreateAccountTap
            )
        }
    }
}

// MARK: - Previews

#Preview("SignInView — Empty") {
    SignInView(
        email: .constant(""),
        password: .constant(""),
        onBackTap: {},
        onForgotPasswordTap: {},
        onSubmitTap: {},
        onCreateAccountTap: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("SignInView — Filled") {
    SignInView(
        email: .constant("usuario.demo@rubytune.com"),
        password: .constant("Secret123"),
        onBackTap: {},
        onForgotPasswordTap: {},
        onSubmitTap: {},
        onCreateAccountTap: {}
    )
    .preferredColorScheme(.dark)
}
