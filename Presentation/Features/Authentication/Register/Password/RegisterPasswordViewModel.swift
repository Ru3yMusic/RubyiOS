// RegisterPasswordViewModel.swift
// RubyTune — Presentation / Features / Authentication / Register / Password
//
// ViewModel for step 2 of the register wizard.
// Validates password + confirmation per the spec and surfaces errors
// through alert state (title + message). The Container shows the
// native `.alert(...)` when those values are non-nil.

import SwiftUI

/// ViewModel for `RegisterPasswordView`.
///
/// Validation rules (evaluated in order, first failure wins):
/// - password must be at least 8 characters
/// - password must contain at least one uppercase letter
/// - password must contain at least one number
/// - password and confirmPassword must match (also catches empty confirm)
@Observable
final class RegisterPasswordViewModel {

    /// Two-way bound to the password input.
    var password: String = ""

    /// Two-way bound to the confirmation input.
    var confirmPassword: String = ""

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    /// Validates `password` / `confirmPassword`. Returns `true` when the pair
    /// is valid; on failure sets the alert state and returns `false`.
    func validate() -> Bool {
        let title = "Contraseña inválida"
        let rules: [(failed: Bool, message: String)] = [
            (password.count < 8,
             "La contraseña debe tener al menos 8 caracteres."),
            (!password.contains(where: { $0.isUppercase }),
             "La contraseña debe incluir al menos una letra mayúscula."),
            (!password.contains(where: { $0.isNumber }),
             "La contraseña debe incluir al menos un número."),
            (password != confirmPassword,
             "Las contraseñas no coinciden.")
        ]

        for rule in rules where rule.failed {
            setAlert(title: title, message: rule.message)
            return false
        }
        return true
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
