// MockAlbum.swift
// RubyTune — Core / Data / Mocks
//
// Mock representation of an Album. Field names mirror the web/backend
// schema (`id`, `title`, `artistId`, `coverUrl`, `releaseYear`).

/// Mock album referenced by `MockSong` and surfaced by `MockMusicCatalog`.
struct MockAlbum: Identifiable, Hashable {
    let id: String
    let title: String
    let artistId: String
    let coverUrl: String

    /// Optional release year. `nil` means the field hasn't been seeded;
    /// Song Detail hides it from the meta row when missing.
    let releaseYear: Int?

    /// Memberwise initializer with `releaseYear` defaulted to `nil` so existing
    /// call sites that don't set it keep working unchanged.
    init(
        id: String,
        title: String,
        artistId: String,
        coverUrl: String,
        releaseYear: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.artistId = artistId
        self.coverUrl = coverUrl
        self.releaseYear = releaseYear
    }
}
