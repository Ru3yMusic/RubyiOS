// SignInViewModel.swift
// RubyTune — Presentation / Features / Authentication / SignIn
//
// ViewModel for the email + password sign-in screen.
//
// Validates the inputs locally first (empty / format), then delegates the
// credential check to `MockAuthStore.signIn`. Maps every `MockAuthError`
// case to a friendly Spanish title + message so the Container can render
// a native `.alert(...)`.
//
// Navigation lives entirely in `SignInContainer` — this VM only reports
// success via `signedInUser` and exposes alert state.

import SwiftUI

/// ViewModel for `SignInView`.
///
/// Validation order (first failure wins):
/// 1. email not empty
/// 2. email has a valid format (`@` + `.`)
/// 3. password not empty
/// 4. credential check via `MockAuthStore.signIn`
@Observable
final class SignInViewModel {

    // MARK: - Inputs

    /// Two-way bound to the email field.
    var email: String = ""

    /// Two-way bound to the password field.
    var password: String = ""

    // MARK: - Output

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    /// Set on a successful sign-in. The Container observes this and pushes
    /// `.home(playerSeed:)`. After consuming, it calls `consumeSignInSuccess()`.
    private(set) var signedInUser: MockAuthUser? = nil

    // MARK: - Dependencies

    private let store: MockAuthStore

    init(store: MockAuthStore = MockAuthStore.shared) {
        self.store = store
    }

    // MARK: - Actions

    /// Runs all validations and attempts to sign the user in.
    /// Sets `signedInUser` on success or `alertTitle` / `alertMessage` on failure.
    func submit() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let pwd = password

        if trimmedEmail.isEmpty {
            setAlert(title: "Correo requerido",
                     message: "Ingresa tu correo electrónico.")
            return
        }
        if !trimmedEmail.contains("@") || !trimmedEmail.contains(".") {
            setAlert(title: "Correo inválido",
                     message: "Escribe un correo electrónico válido.")
            return
        }
        if pwd.isEmpty {
            setAlert(title: "Contraseña requerida",
                     message: "Ingresa tu contraseña.")
            return
        }

        do {
            let user = try store.signIn(email: trimmedEmail, password: pwd)
            signedInUser = user
        } catch let error as MockAuthError {
            switch error {
            case .emailNotFound:
                setAlert(title: "Cuenta no encontrada",
                         message: "No existe una cuenta registrada con este correo.")
            case .wrongPassword:
                setAlert(title: "Contraseña incorrecta",
                         message: "La contraseña ingresada no es correcta.")
            case .userBlocked:
                setAlert(title: "Cuenta bloqueada",
                         message: "Tu cuenta ha sido bloqueada. Contacta con soporte.")
            case .userInactive:
                setAlert(title: "Cuenta inactiva",
                         message: "Tu cuenta no está activa.")
            case .duplicateEmail:
                // Not produced by signIn; mapped defensively.
                setAlert(title: "Ups, algo salió mal",
                         message: "Inténtalo de nuevo en un momento.")
            }
        } catch {
            setAlert(title: "Ups, algo salió mal",
                     message: "Inténtalo de nuevo en un momento.")
        }
    }

    // MARK: - Helpers

    /// Resets the success flag after the Container has consumed it by navigating.
    func consumeSignInSuccess() {
        signedInUser = nil
    }

    /// Clears the alert state. Called when the user dismisses the alert.
    func clearAlert() {
        alertTitle = nil
        alertMessage = nil
    }

    private func setAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
    }
}
