// PlayerSeed.swift
// RubyTune — Core / Domain / Entities
//
// Lightweight value object that travels from `OnboardingComplete` to the
// Home placeholder. It tells Home which song to display and whether the
// user wanted playback to start automatically.
//
// Real audio playback is intentionally out of scope — this seed is the
// hand-off contract that the future player layer will consume.

/// Hand-off payload between onboarding and Home: which song to surface and
/// whether playback should start immediately.
struct PlayerSeed: Hashable {
    let songId: String
    let shouldPlay: Bool
}
