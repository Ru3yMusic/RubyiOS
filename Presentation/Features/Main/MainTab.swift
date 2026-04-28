// MainTab.swift
// RubyTune — Presentation / Features / Main
//
// The four bottom-tab destinations of the logged-in app. Each case
// carries the title and SF Symbol fallback used by `MainTabBar`. Asset
// names are kept inline in the bar so this file stays a small enum.

import Foundation

/// Destinations exposed by the bottom tab bar after login.
enum MainTab: String, CaseIterable, Hashable, Identifiable {
    case home
    case search
    case library
    case create

    var id: String { rawValue }

    /// User-facing label shown under each tab icon.
    var title: String {
        switch self {
        case .home:    return "Inicio"
        case .search:  return "Buscar"
        case .library: return "Biblioteca"
        case .create:  return "Crear"
        }
    }

    /// Asset catalog name attempted first; falls back to `sfSymbol` when
    /// the asset isn't bundled yet.
    var assetName: String {
        switch self {
        case .home:    return "nav-home"
        case .search:  return "nav-search"
        case .library: return "nav-library"
        case .create:  return "nav-create"
        }
    }

    /// SF Symbol used while the bundled icon isn't available.
    var sfSymbol: String {
        switch self {
        case .home:    return "house.fill"
        case .search:  return "magnifyingglass"
        case .library: return "square.stack.fill"
        case .create:  return "plus.square.fill"
        }
    }
}
