// ArtistPickerView.swift
// RubyTune — Presentation / Features / Onboarding
//
// Purely presentational artist picker. Renders the heading, a live
// "X/3" counter, a 2-column grid of artist cards and a "Continuar" CTA
// gated by `canContinue`. All selection logic lives in the ViewModel —
// this view only fires `onToggle(id)` / `onContinue` / `onBack`.
//
// Hides the system navigation bar so the wizard gradient flows edge to
// edge and a custom `AuthBackButton` lives in the local top bar.

import SwiftUI

/// Stateless artist picker screen for onboarding.
struct ArtistPickerView: View {

    // MARK: - Inputs

    let artists: [MockArtist]
    let counterLabel: String
    let canContinue: Bool
    let isSelected: (String) -> Bool
    let onToggle: (String) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void

    // MARK: - Layout

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // MARK: - Body

    var body: some View {
        ZStack {
            background

            VStack(spacing: 24) {
                topBar
                heading
                ScrollView { grid }
                continueButton
            }
            .padding(.top, 8)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Sections

    private var background: some View {
        LinearGradient(
            stops: [
                .init(color: AppColors.registerGradientTop, location: 0.00),
                .init(color: AppColors.registerGradientUpperMid, location: 0.06),
                .init(color: AppColors.registerGradientLowerMid, location: 0.75),
                .init(color: AppColors.registerGradientBottom, location: 1.00)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack {
            AuthBackButton(action: onBack)
            Spacer()
            Text(counterLabel)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 16)
    }

    private var heading: some View {
        Text("Elige 3 o más artistas que te gusten")
            .font(.title2.weight(.bold))
            .foregroundStyle(AppColors.primaryText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
    }

    private var grid: some View {
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(artists) { artist in
                ArtistPickerCard(
                    artist: artist,
                    isSelected: isSelected(artist.id),
                    onTap: { onToggle(artist.id) }
                )
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }

    private var continueButton: some View {
        RegisterPrimaryButton(title: "Continuar", action: onContinue)
            .opacity(canContinue ? 1.0 : 0.5)
            .disabled(!canContinue)
            .padding(.bottom, 16)
    }
}

// MARK: - ArtistPickerCard

/// One artist tile inside the picker grid: circular cover, name, and a
/// checkmark badge when selected. Lives in this file because it's only
/// used by `ArtistPickerView`.
private struct ArtistPickerCard: View {

    let artist: MockArtist
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: URL(string: artist.photoUrl)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ZStack {
                            Color.white.opacity(0.08)
                            Image(systemName: "person.fill")
                                .font(.system(size: 32, weight: .regular))
                                .foregroundStyle(AppColors.primaryText.opacity(0.4))
                        }
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .overlay {
                        Circle().stroke(
                            isSelected ? AppColors.brandRed : Color.clear,
                            lineWidth: 3
                        )
                    }

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(AppColors.primaryText, AppColors.brandRed)
                            .padding(2)
                    }
                }

                Text(artist.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ArtistPickerView(
        artists: MockMusicCatalog.artists,
        counterLabel: "0/3",
        canContinue: false,
        isSelected: { _ in false },
        onToggle: { _ in },
        onContinue: {},
        onBack: {}
    )
    .preferredColorScheme(.dark)
}
