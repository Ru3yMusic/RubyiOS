// RegisterEmailViewModel.swift
// RubyTune — Presentation / Features / Authentication / Register / Email
//
// ViewModel for the first step of the register wizard. Owns the email
// text and the validation state. Validation is synchronous and surfaces
// errors as alert title + message — the Container shows the native
// `.alert(...)` modifier when those values are non-nil.

import SwiftUI

/// ViewModel for `RegisterEmailView`.
///
/// Validation rules (mirror the spec, simpler than the web's reactive form):
/// - email cannot be blank → "Ingresa tu correo electrónico."
/// - email must contain `@` and `.` → "Escribe un correo electrónico válido."
@Observable
final class RegisterEmailViewModel {

    /// Two-way bound to the email input.
    var email: String = ""

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    /// Validates `email`. On success, returns the trimmed value. On failure,
    /// sets `alertTitle` / `alertMessage` and returns `nil`.
    func validate() -> String? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = "Correo inválido"

        if trimmed.isEmpty {
            setAlert(title: title, message: "Ingresa tu correo electrónico.")
            return nil
        }
        if !trimmed.contains("@") || !trimmed.contains(".") {
            setAlert(title: title, message: "Escribe un correo electrónico válido.")
            return nil
        }
        return trimmed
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
