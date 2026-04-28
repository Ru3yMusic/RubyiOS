// RegisterGenderViewModel.swift
// RubyTune — Presentation / Features / Authentication / Register / Gender
//
// ViewModel for step 4 of the register wizard. Owns the selected gender
// option (or none) and the alert state. Validation only checks that an
// option was picked; the raw value of the selected option is what gets
// stored in `RegisterDraft.gender`.
//
// The raw values match the web's `GenderOption` (Spanish keys). The
// mapping to the backend's English `Gender` enum (FEMALE / MALE / NON_BINARY
// / OTHER / PREFER_NOT_TO_SAY) belongs to the future API layer — NOT here.
// This deliberately avoids the web's mapping bug.

import SwiftUI

/// The five mutually-exclusive options shown on step 4. Raw values mirror
/// the web's `GenderOption` keys so the future backend mapping is direct.
enum GenderOption: String, CaseIterable, Identifiable, Hashable {
    case femenino        = "FEMENINO"
    case masculino       = "MASCULINO"
    case noBinario       = "NO_BINARIO"
    case otro            = "OTRO"
    case prefieroNoDecir = "PREFIERO_NO_DECIR"

    var id: String { rawValue }

    /// Human-readable Spanish label rendered inside the pill.
    var displayName: String {
        switch self {
        case .femenino:        return "Femenino"
        case .masculino:       return "Masculino"
        case .noBinario:       return "No binario"
        case .otro:            return "Otro"
        case .prefieroNoDecir: return "Prefiero no compartirlo"
        }
    }
}

/// ViewModel for `RegisterGenderView`.
///
/// Validation rule:
/// - `selected` must be non-nil; the raw value is returned for the draft.
@Observable
final class RegisterGenderViewModel {

    /// Currently selected option, or `nil` while the user has yet to pick.
    var selected: GenderOption? = nil

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    /// Returns the selected option's raw value (e.g. `"FEMENINO"`) when
    /// valid, or `nil` after setting the alert state.
    func validate() -> String? {
        guard let selected else {
            setAlert(title: "Selecciona una opción",
                     message: "Elige una opción para continuar.")
            return nil
        }
        return selected.rawValue
    }

    func clearAlert() {
        alertTitle = nil
        alertMessage = nil
    }

    private func setAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
    }
}
