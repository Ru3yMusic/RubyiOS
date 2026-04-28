// RegisterNameViewModel.swift
// RubyTune — Presentation / Features / Authentication / Register / Name
//
// ViewModel for step 5 (final) of the register wizard. Owns the user's
// display name, the two required acceptance flags (terms + privacy) and
// two optional preference toggles. Validates the whole form in order and
// surfaces errors as alert state.
//
// Optional toggles (marketing opt-out / data sharing) live here as UI
// state but are NOT included in `RegisterDraft` because the web's draft
// model doesn't carry them. They can be wired into the future
// `RegisterPayload` if/when the backend exposes the fields.

import SwiftUI

/// ViewModel for `RegisterNameView`.
///
/// Validation order (first failure wins):
/// 1. name is not blank
/// 2. name is at most 100 characters
/// 3. name is composed of letters / spaces / common name punctuation
/// 4. termsAccepted is true
/// 5. privacyAccepted is true
@Observable
final class RegisterNameViewModel {

    // MARK: - Mutable state

    /// Display name typed by the user.
    var name: String = ""

    /// Required: user accepts the terms and conditions.
    var termsAccepted: Bool = false

    /// Required: user accepts the privacy policy.
    var privacyAccepted: Bool = false

    /// Optional UI preference — NOT part of `RegisterDraft`.
    var marketingOptOut: Bool = false

    /// Optional UI preference — NOT part of `RegisterDraft`.
    var dataSharingAccepted: Bool = false

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    // MARK: - Validation

    /// Validates the whole form. Returns the trimmed name on success;
    /// on failure sets the alert state and returns `nil`.
    func validate() -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let nameTitle = "Nombre inválido"

        let rules: [(failed: Bool, title: String, message: String)] = [
            (trimmed.isEmpty,
             nameTitle, "Ingresa tu nombre para continuar."),
            (trimmed.count > 100,
             nameTitle, "El nombre no debe superar los 100 caracteres."),
            (!trimmed.isEmpty && !isValidNameCharacters(trimmed),
             nameTitle, "Ingresa un nombre válido."),
            (!termsAccepted,
             "Términos pendientes", "Debes aceptar los Términos y Condiciones."),
            (!privacyAccepted,
             "Privacidad pendiente", "Debes aceptar la Política de privacidad.")
        ]

        for rule in rules where rule.failed {
            setAlert(title: rule.title, message: rule.message)
            return nil
        }
        return trimmed
    }

    // MARK: - Alert helpers

    func clearAlert() {
        alertTitle = nil
        alertMessage = nil
    }

    private func setAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
    }

    // MARK: - Character whitelist

    /// Allows any Unicode letter (covers accents, ñ, etc.), plus space,
    /// apostrophe and hyphen — common in real-world names.
    private func isValidNameCharacters(_ value: String) -> Bool {
        for ch in value where !(ch.isLetter || ch == " " || ch == "'" || ch == "-") {
            return false
        }
        return true
    }
}
