// MockOnboardingStore.swift
// RubyTune — Core / Data / Mocks
//
// Tiny `UserDefaults`-backed wrapper that records onboarding completion
// while the backend isn't wired. Mirrors the storage idea of the web's
// `ruby_onboarding_map`, but flat (no userId) until a real Session exists.
//
// TODO: When a real Session is available, switch to a userId-keyed map
//       (`ruby_onboarding_map[userId] = { completed, artistIds }`) so the
//       flag survives a logout/login cycle as it does on the web.

import Foundation

/// `UserDefaults`-backed mock store for the onboarding outcome.
struct MockOnboardingStore {

    // MARK: - Keys

    private enum Key {
        static let selectedArtists = "ruby_selected_artists"
        static let onboardingCompleted = "ruby_onboarding_completed"
    }

    // MARK: - Dependencies

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - API

    /// Persists the chosen artists and flips the completion flag.
    func markCompleted(artistIds: [String]) {
        defaults.set(artistIds, forKey: Key.selectedArtists)
        defaults.set(true, forKey: Key.onboardingCompleted)
    }

    /// Whether onboarding has been completed in this device.
    var isOnboardingCompleted: Bool {
        defaults.bool(forKey: Key.onboardingCompleted)
    }

    /// Last-known list of artist ids the user picked.
    var selectedArtistIds: [String] {
        defaults.stringArray(forKey: Key.selectedArtists) ?? []
    }
}
