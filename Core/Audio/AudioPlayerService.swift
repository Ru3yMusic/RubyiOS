// AudioPlayerService.swift
// RubyTune — Core / Audio
//
// Minimal AVFoundation-backed audio player. Holds the currently loaded
// `MockSong`, exposes play / pause / toggle and a single `isPlaying`
// flag. No queue, no shuffle, no repeat, no volume — those land on a
// future, fuller player layer.
//
// Singleton (`shared`) so the mini player and Home rows observe the
// same state without prop-drilling. Marked `@Observable` so SwiftUI
// re-renders when `currentSong` or `isPlaying` change.

import AVFoundation
import Foundation
import Observation

/// App-wide audio player. Streams the song's `audioUrl` directly with
/// `AVPlayer` — no caching, no preloading.
///
/// All callers come from SwiftUI view bodies (and the notification
/// observer below explicitly delivers on `.main`), so the type stays
/// thread-safe without an explicit `@MainActor` annotation.
@Observable
final class AudioPlayerService {

    /// Shared singleton consumed by Home, MiniPlayer and any future surface.
    static let shared = AudioPlayerService()

    // MARK: - Observable state

    /// The song currently loaded into the player. `nil` means "nothing
    /// has been played yet this session".
    private(set) var currentSong: MockSong?

    /// `true` when the user (or autoplay) most recently invoked `play()`
    /// on the active item. Reflects intended state; AVPlayer's actual
    /// playback can lag behind while the item buffers.
    private(set) var isPlaying: Bool = false

    // MARK: - Private

    private let player = AVPlayer()
    private var endObserver: NSObjectProtocol?

    // MARK: - Init / Deinit

    private init() {
        configureAudioSession()
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handlePlaybackEnded()
        }
    }

    deinit {
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    }

    // MARK: - Public API

    /// Loads `song` into the player, optionally starting playback.
    /// If the same song is already loaded, behaves as a play/pause toggle
    /// driven by `autoplay` (so re-tapping the same row never reloads).
    func load(song: MockSong, autoplay: Bool) {
        if currentSong?.id == song.id {
            if autoplay && !isPlaying { play() }
            else if !autoplay && isPlaying { pause() }
            return
        }
        currentSong = song
        guard let url = URL(string: song.audioUrl) else {
            isPlaying = false
            return
        }
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        if autoplay {
            play()
        } else {
            isPlaying = false
        }
    }

    /// Resumes playback of the loaded item. No-op when nothing is loaded.
    func play() {
        guard currentSong != nil else { return }
        player.play()
        isPlaying = true
    }

    /// Pauses playback without unloading the item.
    func pause() {
        player.pause()
        isPlaying = false
    }

    /// Toggles between play and pause for the loaded item.
    func toggle() {
        if isPlaying { pause() } else { play() }
    }

    /// Stops playback and clears the loaded item. Used on sign-out so a
    /// new user doesn't hear the previous user's last song.
    func reset() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        currentSong = nil
        isPlaying = false
    }

    /// Whether the given song id is the active one in the player.
    /// Convenience for row-level UI ("show pause icon if this is me").
    func isCurrent(songId: String) -> Bool {
        currentSong?.id == songId
    }

    // MARK: - Helpers

    private func handlePlaybackEnded() {
        isPlaying = false
        player.seek(to: .zero)
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Best-effort: simulator without an audio output still renders UI
            // correctly; production should surface this through a logger.
        }
    }
}
