// MockSong.swift
// RubyTune — Core / Data / Mocks
//
// Mock representation of a Song. Field names mirror the web/backend
// schema (`id`, `title`, `artistId`, `albumId`, `genreId`, `coverUrl`,
// `audioUrl`, `durationSeconds`, `lyrics`, `playCount`).

/// Mock song surfaced by `MockMusicCatalog` and used by the Home placeholder.
struct MockSong: Identifiable, Hashable {
    let id: String
    let title: String
    let artistId: String
    let albumId: String
    let genreId: String
    let coverUrl: String
    let audioUrl: String
    let durationSeconds: Int

    /// Optional plain-text lyrics. Lines are separated by `\n`. `nil`
    /// means "no lyrics available" — Song Detail shows a fallback.
    let lyrics: String?

    /// Optional play count. `nil` means the field hasn't been seeded;
    /// Song Detail simply hides it from the meta row when missing.
    let playCount: Int?

    /// Memberwise initializer with `lyrics` and `playCount` defaulted to `nil`,
    /// so existing call sites that don't set them keep working unchanged.
    init(
        id: String,
        title: String,
        artistId: String,
        albumId: String,
        genreId: String,
        coverUrl: String,
        audioUrl: String,
        durationSeconds: Int,
        lyrics: String? = nil,
        playCount: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.artistId = artistId
        self.albumId = albumId
        self.genreId = genreId
        self.coverUrl = coverUrl
        self.audioUrl = audioUrl
        self.durationSeconds = durationSeconds
        self.lyrics = lyrics
        self.playCount = playCount
    }
}
