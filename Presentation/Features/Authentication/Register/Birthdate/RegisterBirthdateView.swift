// RegisterBirthdateView.swift
// RubyTune — Presentation / Features / Authentication / Register / Birthdate
//
// PRESENTATIONAL view for step 3 of the register wizard.
// Shows three wheel pickers — day, month (Spanish short names), year —
// and the standard "Continuar" button. Validation lives in the ViewModel.

import SwiftUI

/// Step 3 of the register wizard: pick a birthdate.
///
/// Layout (top to bottom):
/// 1. Two-tone hero title ("¿Cual es tu fecha" / "de nacimiento?").
/// 2. Three wheel pickers (day / month / year).
/// 3. Centered red "Continuar" button.
struct RegisterBirthdateView: View {

    @Binding var selectedDay: Int
    @Binding var selectedMonthIndex: Int
    @Binding var selectedYear: Int

    let dayRange: ClosedRange<Int>
    let yearRange: ClosedRange<Int>
    let monthShortNames: [String]

    let onContinueTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            heroTitle
                .padding(.top, AppSpacing.xl)

            wheels
                .padding(.top, AppSpacing.md)

            Spacer()

            HStack {
                Spacer()
                RegisterPrimaryButton(title: "Continuar", action: onContinueTap)
                Spacer()
            }
        }
    }

    /// "¿Cual es tu fecha" (white) + "de nacimiento?" (brand-red light).
    private var heroTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("¿Cual es tu fecha")
                .foregroundStyle(AppColors.primaryText)
            Text("de nacimiento?")
                .foregroundStyle(AppColors.brandRedLight)
        }
        .font(.system(size: 32, weight: .bold))
    }

    /// Three side-by-side wheel pickers for day, month, year.
    private var wheels: some View {
        HStack(spacing: 0) {
            Picker("Día", selection: $selectedDay) {
                ForEach(dayRange, id: \.self) { day in
                    Text("\(day)").tag(day)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)

            Picker("Mes", selection: $selectedMonthIndex) {
                ForEach(monthShortNames.indices, id: \.self) { index in
                    Text(monthShortNames[index]).tag(index)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)

            Picker("Año", selection: $selectedYear) {
                ForEach(yearRange, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
        }
        .frame(height: 180)
    }
}

#Preview("RegisterBirthdateView") {
    RegisterBirthdateView(
        selectedDay: .constant(15),
        selectedMonthIndex: .constant(5),
        selectedYear: .constant(2000),
        dayRange: 1...31,
        yearRange: 1925...2012,
        monthShortNames: [
            "Ene", "Feb", "Mar", "Abr", "May", "Jun",
            "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"
        ],
        onContinueTap: {}
    )
    .padding(AppSpacing.lg)
    .background(
        LinearGradient(
            colors: [
                AppColors.registerGradientTop,
                AppColors.registerGradientUpperMid,
                AppColors.registerGradientLowerMid,
                AppColors.registerGradientBottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    )
    .preferredColorScheme(.dark)
}
