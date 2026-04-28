// ProfileViewModel.swift
// RubyTune — Presentation / Features / Profile
//
// State for the Profile screen reached from the side drawer. Holds a
// snapshot of the current user (refreshed on appear and after edits),
// the edit-sheet flags, and the form fields used by `EditProfileSheet`.
// The Container resolves library data (public playlists, followed
// artists) on demand — this VM stays focused on profile / form state.

import SwiftUI

/// State + form helpers for the Profile screen.
@Observable
final class ProfileViewModel {

    // MARK: - Snapshot

    /// Local cache of the current `MockAuthUser`. Refreshed by the
    /// Container via `loadUser()` on appear and after a successful save.
    var currentUser: MockAuthUser? = nil

    // MARK: - Edit sheet

    /// `true` when the "Detalles del perfil" sheet is presented.
    var isEditOpen: Bool = false

    /// Editable copy of `displayName` while the sheet is open.
    var editName: String = ""

    /// Editable copy of `profilePhotoUrl` while the sheet is open.
    /// Nil means "the user wants no photo" (rendered with the SF symbol
    /// fallback). The web allows uploading a new image; iOS surfaces a
    /// "Próximamente" placeholder for now and leaves the URL untouched.
    var editPhotoUrl: String? = nil

    // MARK: - Loading

    init() {
        // Seed the snapshot eagerly so the first render of `ProfileView`
        // already shows the active user — avoids a one-frame flash with
        // a placeholder name before `.onAppear` fires.
        loadUser()
    }

    /// Pulls the active user from `MockAuthStore` into `currentUser`.
    /// Called by the Container on appear and after `applyEdit()`.
    func loadUser() {
        currentUser = MockAuthStore.shared.currentUser
    }

    // MARK: - Edit sheet lifecycle

    /// Seeds the form with the current snapshot and opens the sheet.
    func openEditSheet() {
        editName = currentUser?.displayName ?? ""
        editPhotoUrl = currentUser?.profilePhotoUrl
        isEditOpen = true
    }

    func closeEditSheet() {
        isEditOpen = false
    }

    /// Clears the photo URL inside the form. The mutation only lands on
    /// the user record after the user taps "Guardar".
    func clearEditPhoto() {
        editPhotoUrl = nil
    }

    /// Persists the form back to `MockAuthStore` and refreshes the
    /// snapshot. Empty / whitespace-only names fall back to the
    /// existing `displayName` so the profile never ends up unnamed.
    func applyEdit() {
        let trimmed = editName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? (currentUser?.displayName ?? "RubyTune") : trimmed
        MockAuthStore.shared.updateProfile(
            displayName: finalName,
            profilePhotoUrl: editPhotoUrl
        )
        loadUser()
        closeEditSheet()
    }
}
