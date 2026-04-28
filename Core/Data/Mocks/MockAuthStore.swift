// MockAuthStore.swift
// RubyTune — Core / Data / Mocks
//
// `UserDefaults`-backed store for the local email + password mock auth flow.
// Holds the list of registered `MockAuthUser`, the current session payload
// (user + access/refresh tokens) and exposes the operations needed by the
// register and sign-in containers.
//
// Now an `@Observable` class singleton (mirroring `MockLibraryStore` and
// `AudioPlayerService`) so SwiftUI views can read `currentUser` and
// re-render automatically when Profile edits land — drawer header, Home
// avatar, Library avatar all stay in sync without manual reloads.
//
// Storage keys mirror the web (`ruby_access_token`, `ruby_refresh_token`,
// `ruby_current_user`) so the future migration to the real
// `POST /api/v1/auth/login` response is a direct swap.
//
// TODO: Replace with a real `AuthRepository` implementation once the
//       backend is wired. Until then everything lives on-device.

import Foundation
import Observation

/// Errors produced by `MockAuthStore`. Each case maps 1:1 to a user-facing
/// alert in the SignIn / Register containers.
enum MockAuthError: Error, Equatable {
    /// `register` was called with an email that already exists in storage.
    case duplicateEmail
    /// `signIn` was called with an email that has no matching user.
    case emailNotFound
    /// `signIn` was called with a wrong password for the matched user.
    case wrongPassword
    /// `signIn` matched a user whose status is `BLOCKED`.
    case userBlocked
    /// `signIn` matched a user whose status is `INACTIVE`.
    case userInactive
}

/// `UserDefaults`-backed mock auth store. Singleton + `@Observable` so
/// SwiftUI views observe `currentUser` directly and re-render the moment
/// a profile edit / sign-in / sign-out lands.
///
/// Registered users live under `ruby_mock_auth_users`, and the active
/// session lives under `ruby_current_user` + `ruby_access_token` +
/// `ruby_refresh_token`. UserDefaults stays the source of persistence;
/// the in-memory `currentUser` mirror is what makes the UI reactive.
///
/// Usage:
/// ```swift
/// let store = MockAuthStore.shared
/// let user = try store.register(...)
/// let session = try store.signIn(email: email, password: password)
/// ```
@Observable
final class MockAuthStore {

    /// Shared singleton consumed everywhere — same access pattern as
    /// `MockLibraryStore.shared` and `AudioPlayerService.shared`.
    static let shared = MockAuthStore()

    // MARK: - Observable state

    /// The currently signed-in user, mirrored from `ruby_current_user`.
    /// SwiftUI views read this property directly; mutations land via the
    /// store's write methods (`signIn`, `register`, `signOut`,
    /// `markOnboardingCompleted`, `updateProfile`, …) which keep both
    /// memory and `UserDefaults` in sync.
    private(set) var currentUser: MockAuthUser? = nil

    // MARK: - Keys

    private enum Key {
        static let users        = "ruby_mock_auth_users"
        static let currentUser  = "ruby_current_user"
        static let accessToken  = "ruby_access_token"
        static let refreshToken = "ruby_refresh_token"
    }

    // MARK: - Dependencies

    private let defaults: UserDefaults

    // MARK: - Init

    /// Private to enforce singleton access via `.shared`. Seeds
    /// `currentUser` from `UserDefaults` so the first read after launch
    /// already reflects the persisted session.
    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Key.currentUser),
           let decoded = try? JSONDecoder().decode(MockAuthUser.self, from: data) {
            self.currentUser = decoded
        }
    }

    // MARK: - Reads

    /// All registered users currently stored. Empty array when no one has
    /// signed up yet (or when the data on disk can't be decoded).
    /// Not reactive — only the sign-in / register collision checks read
    /// it, and those fire single mutations after which `currentUser`
    /// updates on its own.
    var users: [MockAuthUser] {
        guard let data = defaults.data(forKey: Key.users) else { return [] }
        return (try? JSONDecoder().decode([MockAuthUser].self, from: data)) ?? []
    }

    /// Returns the registered user matching `email` (case- and
    /// whitespace-insensitive). Returns `nil` when no match is found.
    func findUser(byEmail email: String) -> MockAuthUser? {
        let needle = normalize(email)
        return users.first { $0.email == needle }
    }

    // MARK: - Writes

    /// Registers a new user, persists it, and installs the session.
    ///
    /// - Throws: `MockAuthError.duplicateEmail` when `email` already exists.
    /// - Returns: The persisted user (with id and normalized email applied).
    @discardableResult
    func register(
        email: String,
        password: String,
        displayName: String,
        profilePhotoUrl: String? = nil,
        role: MockAuthRole = .user,
        status: MockAuthStatus = .active,
        authProvider: MockAuthProvider = .email,
        isEmailVerified: Bool = true,
        onboardingCompleted: Bool = false,
        favoriteArtistIds: [String] = []
    ) throws -> MockAuthUser {
        let normalizedEmail = normalize(email)
        var allUsers = users

        if allUsers.contains(where: { $0.email == normalizedEmail }) {
            throw MockAuthError.duplicateEmail
        }

        let newUser = MockAuthUser(
            id: UUID().uuidString,
            email: normalizedEmail,
            password: password,
            displayName: displayName,
            profilePhotoUrl: profilePhotoUrl,
            role: role,
            status: status,
            authProvider: authProvider,
            isEmailVerified: isEmailVerified,
            onboardingCompleted: onboardingCompleted,
            favoriteArtistIds: favoriteArtistIds
        )

        allUsers.append(newUser)
        save(users: allUsers)
        setCurrentSession(user: newUser)
        return newUser
    }

    /// Validates `email` + `password` against stored users. On success,
    /// installs the session and returns the user.
    @discardableResult
    func signIn(email: String, password: String) throws -> MockAuthUser {
        guard let user = findUser(byEmail: email) else {
            throw MockAuthError.emailNotFound
        }
        switch user.status {
        case .blocked:  throw MockAuthError.userBlocked
        case .inactive: throw MockAuthError.userInactive
        case .active:   break
        }
        guard user.password == password else {
            throw MockAuthError.wrongPassword
        }
        setCurrentSession(user: user)
        return user
    }

    /// Sets `user` as the current session and writes mock access/refresh
    /// tokens. Updates `currentUser` so observers re-render.
    func setCurrentSession(user: MockAuthUser) {
        saveCurrent(user)
        defaults.set("mock-access-token-\(user.id)",  forKey: Key.accessToken)
        defaults.set("mock-refresh-token-\(user.id)", forKey: Key.refreshToken)
    }

    /// Clears the active session (`ruby_current_user`, `ruby_access_token`,
    /// `ruby_refresh_token`). Also clears the in-memory `currentUser`
    /// mirror so observing views re-render to their signed-out state.
    /// Does NOT delete the registered users list, onboarding selection,
    /// library data or any other persisted data — those survive sign-out
    /// and the next sign-in.
    func signOut() {
        defaults.removeObject(forKey: Key.currentUser)
        defaults.removeObject(forKey: Key.accessToken)
        defaults.removeObject(forKey: Key.refreshToken)
        currentUser = nil
    }

    /// Marks the current user's onboarding as completed and stores the
    /// chosen artist ids on the user record AND in the global current
    /// session payload. No-op when there is no current session.
    func markOnboardingCompleted(favoriteArtistIds: [String]) {
        guard var current = currentUser else { return }
        current.onboardingCompleted = true
        current.favoriteArtistIds = favoriteArtistIds
        updateUserInList(current)
        saveCurrent(current)
    }

    /// Updates the current user's `displayName` and `profilePhotoUrl`
    /// in both the registered users list and the active session payload.
    /// Pass `nil` for `profilePhotoUrl` to clear the photo.
    /// No-op when there is no current session.
    func updateProfile(displayName: String, profilePhotoUrl: String?) {
        guard var current = currentUser else { return }
        current.displayName = displayName
        current.profilePhotoUrl = profilePhotoUrl
        updateUserInList(current)
        saveCurrent(current)
    }

    // MARK: - Private helpers

    /// Persists `user` as the active session and updates the in-memory
    /// mirror. The single funnel for every `currentUser` mutation —
    /// keep it that way so SwiftUI tracking stays consistent.
    private func saveCurrent(_ user: MockAuthUser) {
        guard let data = try? JSONEncoder().encode(user) else { return }
        defaults.set(data, forKey: Key.currentUser)
        currentUser = user
    }

    private func updateUserInList(_ user: MockAuthUser) {
        var allUsers = users
        if let index = allUsers.firstIndex(where: { $0.id == user.id }) {
            allUsers[index] = user
            save(users: allUsers)
        }
    }

    private func save(users: [MockAuthUser]) {
        guard let data = try? JSONEncoder().encode(users) else { return }
        defaults.set(data, forKey: Key.users)
    }

    private func normalize(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
