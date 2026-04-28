// MockArtist.swift
// RubyTune — Core / Data / Mocks
//
// Mock representation of an Artist. Field names mirror the web/backend
// schema (`id`, `name`, `photoUrl`, `genreId`, `bio`, `followersCount`,
// `monthlyListeners`) so the future migration to real DTOs is direct.

/// Mock artist used by the onboarding flow and Home placeholder.
struct MockArtist: Identifiable, Hashable {
    let id: String
    let name: String
    let photoUrl: String
    let genreId: String?
    let bio: String?
    let followersCount: String?
    let monthlyListeners: String?

    init(
        id: String,
        name: String,
        photoUrl: String,
        genreId: String? = nil,
        bio: String? = nil,
        followersCount: String? = nil,
        monthlyListeners: String? = nil
    ) {
        self.id = id
        self.name = name
        self.photoUrl = photoUrl
        self.genreId = genreId
        self.bio = bio
        self.followersCount = followersCount
        self.monthlyListeners = monthlyListeners
    }
}
