// RegisterDraft.swift
// RubyTune — Presentation / Features / Authentication / Register
//
// Shared draft model that accumulates the fields filled across the 5-step
// register wizard. Field names mirror the web's `RegisterDraft` so the
// future backend mapping (web → iOS → backend `RegisterPayload`) stays
// straightforward.
//
// All fields default to empty/false so each step can fill in just the
// piece it owns and pass the partially-filled draft forward.

/// Accumulator for the user inputs of the multi-step register wizard.
///
/// Field semantics (1:1 with the Angular web `RegisterDraft`):
/// - `email`            — email address from step 1.
/// - `password`         — chosen password from step 2.
/// - `confirmPassword`  — confirmation typed in step 2.
/// - `birthDate`        — ISO `YYYY-MM-DD` string from step 3.
/// - `gender`           — `GenderOption` raw value from step 4.
/// - `name`             — full display name from step 5 (mapped to
///                         `displayName` in the future `RegisterPayload`).
/// - `termsAccepted`    — terms checkbox from step 5.
/// - `privacyAccepted`  — privacy policy checkbox from step 5.
struct RegisterDraft: Hashable {
    var email: String = ""
    var password: String = ""
    var confirmPassword: String = ""
    var birthDate: String = ""
    var gender: String = ""
    var name: String = ""
    var termsAccepted: Bool = false
    var privacyAccepted: Bool = false
}
