// RegisterBirthdateViewModel.swift
// RubyTune — Presentation / Features / Authentication / Register / Birthdate
//
// ViewModel for step 3 of the register wizard. Owns the day/month/year
// wheel selection, validates the resulting date is real and that the user
// is at least 13 years old, and surfaces errors as alert state for the
// container to render via `.alert(...)`.

import SwiftUI

/// ViewModel for `RegisterBirthdateView`.
///
/// Validation rules:
/// - the day/month/year combination must form a real calendar date
/// - the user must be at least 13 years old
@Observable
final class RegisterBirthdateViewModel {

    // MARK: - Mutable state

    /// 1-based day-of-month picked by the wheel.
    var selectedDay: Int = 1

    /// 0-based month index (0 = January / "Ene").
    var selectedMonthIndex: Int = 0

    /// 4-digit year picked by the wheel.
    var selectedYear: Int

    /// Title of the active alert. Non-nil drives the alert presentation.
    var alertTitle: String? = nil

    /// Body text of the active alert.
    var alertMessage: String? = nil

    // MARK: - Static data

    /// Short Spanish month names — index 0 = Ene.
    let monthShortNames: [String] = [
        "Ene", "Feb", "Mar", "Abr", "May", "Jun",
        "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"
    ]

    /// Inclusive day range used by the day wheel.
    let dayRange: ClosedRange<Int> = 1...31

    /// Inclusive year range used by the year wheel —
    /// (currentYear − 100) … (currentYear − 13).
    let yearRange: ClosedRange<Int>

    // MARK: - Init

    init() {
        let currentYear = Calendar.current.component(.year, from: Date())
        self.yearRange = (currentYear - 100)...(currentYear - 13)
        self.selectedYear = currentYear - 18
    }

    // MARK: - Validation

    /// Returns the chosen date as ISO `YYYY-MM-DD` when valid, or `nil` after
    /// setting the alert state.
    func validate() -> String? {
        let title = "Fecha inválida"
        let calendar = Calendar(identifier: .gregorian)
        var components = DateComponents()
        components.day = selectedDay
        components.month = selectedMonthIndex + 1
        components.year = selectedYear

        guard
            let date = calendar.date(from: components),
            calendar.component(.day, from: date) == selectedDay,
            calendar.component(.month, from: date) == selectedMonthIndex + 1
        else {
            setAlert(title: title, message: "Selecciona una fecha de nacimiento válida.")
            return nil
        }

        let age = calendar.dateComponents([.year], from: date, to: Date()).year ?? 0
        guard age >= 13 else {
            setAlert(title: title, message: "Debes tener al menos 13 años para crear una cuenta.")
            return nil
        }

        return String(format: "%04d-%02d-%02d",
                      selectedYear, selectedMonthIndex + 1, selectedDay)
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
}
