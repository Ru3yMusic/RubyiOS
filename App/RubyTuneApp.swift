// RubyTuneApp.swift
// RubyTune
//
// Entry point of the application.
// Mounts the `AuthCoordinator` (which owns the auth NavigationStack)
// and forces dark color scheme since RubyTune is a dark-first experience.

import SwiftUI

/// Main entry point of the RubyTune application.
@main
struct RubyTuneApp: App {

    var body: some Scene {
        WindowGroup {
            AuthCoordinator()
                .preferredColorScheme(.dark)
        }
    }
}
