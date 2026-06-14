import SwiftUI

enum CheckInPreset: String, CaseIterable, Identifiable {
    case greatDay = "Great Day"
    case okayDay = "Okay Day"
    case roughDay = "Rough Day"
    case restDay = "Rest Day"
    case activeDay = "Active Day"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .greatDay: "sun.max.fill"
        case .okayDay: "cloud.sun.fill"
        case .roughDay: "cloud.rain.fill"
        case .restDay: "bed.double.fill"
        case .activeDay: "figure.run"
        }
    }

    var color: Color {
        switch self {
        case .greatDay: Color(hex: "6DD5B8")
        case .okayDay: Color(hex: "FFD166")
        case .roughDay: Color(hex: "EF6461")
        case .restDay: Color(hex: "A78BFA")
        case .activeDay: Color(hex: "5BB8F5")
        }
    }

    var subtitle: String {
        switch self {
        case .greatDay: "Good mood, slept well, stayed active"
        case .okayDay: "Average day, nothing special"
        case .roughDay: "Low energy, stressed, not great"
        case .restDay: "Lots of sleep, light day, recovery"
        case .activeDay: "Big workout, good food, high energy"
        }
    }

    func apply(to entry: inout WellnessEntry) {
        switch self {
        case .greatDay:
            entry.moodType = .great
            entry.sleepHours = 8
            entry.waterGlasses = 8
            entry.mealsLogged = 3
            entry.movementMinutes = 30
            entry.stressLevel = 2
        case .okayDay:
            entry.moodType = .okay
            entry.sleepHours = 7
            entry.waterGlasses = 5
            entry.mealsLogged = 3
            entry.movementMinutes = 15
            entry.stressLevel = 5
        case .roughDay:
            entry.moodType = .rough
            entry.sleepHours = 5.5
            entry.waterGlasses = 3
            entry.mealsLogged = 2
            entry.movementMinutes = 0
            entry.stressLevel = 8
        case .restDay:
            entry.moodType = .good
            entry.sleepHours = 9.5
            entry.waterGlasses = 6
            entry.mealsLogged = 3
            entry.movementMinutes = 10
            entry.stressLevel = 2
        case .activeDay:
            entry.moodType = .great
            entry.sleepHours = 7.5
            entry.waterGlasses = 10
            entry.mealsLogged = 4
            entry.movementMinutes = 60
            entry.stressLevel = 3
        }
    }
}

struct CatchUpSheet: View {
    let store: WellnessStore
    @Environment(\.dismiss) private var dismiss
    @State private var missedDays: [Date] = []
    @State private var selectedPresets: [String: CheckInPreset] = [:]
    @State private var savedCount = 0

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f
    }()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Catch Up on Missed Days")
                            .font(.system(.title3, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)

                        Text("Pick a preset for each day, or skip the ones you don't remember. You can always go back and edit from the dashboard.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(CheckInPreset.allCases) { preset in
                                HStack(spacing: 4) {
                                    Image(systemName: preset.icon)
                                        .font(.caption2)
                                        .foregroundStyle(preset.color)
                                    Text(preset.rawValue)
                                        .font(.system(.caption2, design: .rounded).bold())
                                        .foregroundStyle(NibiTheme.textSecondary)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(preset.color.opacity(0.1), in: Capsule())
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(spacing: 10) {
                        ForEach(missedDays, id: \.self) { date in
                            let key = WellnessEntry.keyFor(date)
                            let selected = selectedPresets[key]

                            VStack(spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(Self.dayFormatter.string(from: date))
                                            .font(.system(.subheadline, design: .rounded).bold())
                                            .foregroundStyle(NibiTheme.textPrimary)

                                        if let preset = selected {
                                            Text(preset.subtitle)
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundStyle(preset.color)
                                        } else {
                                            Text("No preset selected")
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundStyle(NibiTheme.textSecondary)
                                        }
                                    }

                                    Spacer()

                                    if selected != nil {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(NibiTheme.primary)
                                    }
                                }

                                HStack(spacing: 6) {
                                    ForEach(CheckInPreset.allCases) { preset in
                                        Button {
                                            if selectedPresets[key] == preset {
                                                selectedPresets.removeValue(forKey: key)
                                            } else {
                                                selectedPresets[key] = preset
                                            }
                                        } label: {
                                            VStack(spacing: 3) {
                                                Image(systemName: preset.icon)
                                                    .font(.system(size: 16))
                                                Text(preset.rawValue.split(separator: " ").first ?? "")
                                                    .font(.system(size: 9, weight: .medium, design: .rounded))
                                            }
                                            .foregroundStyle(selected == preset ? .white : preset.color)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(
                                                selected == preset ? preset.color : preset.color.opacity(0.1),
                                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            )
                                        }
                                    }
                                }
                            }
                            .padding(12)
                            .background(NibiTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    .padding(.horizontal)

                    if !selectedPresets.isEmpty {
                        Button {
                            saveCatchUp()
                        } label: {
                            Text("Save \(selectedPresets.count) \(selectedPresets.count == 1 ? "Day" : "Days")")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NibiTheme.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(NibiTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .overlay {
                if savedCount > 0 {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(NibiTheme.primary)
                        Text("Caught up \(savedCount) \(savedCount == 1 ? "day" : "days")!")
                            .font(.system(.title3, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)
                    }
                    .padding(32)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    .transition(.scale.combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
                }
            }
            .onAppear {
                loadMissedDays()
            }
        }
    }

    private func loadMissedDays() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var days: [Date] = []
        for i in 1...14 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            if !store.hasCheckedIn(for: date) {
                days.append(date)
            }
        }
        missedDays = days
    }

    private func saveCatchUp() {
        for (key, preset) in selectedPresets {
            guard let date = missedDays.first(where: { WellnessEntry.keyFor($0) == key }) else { continue }
            var entry = WellnessEntry(date: date)
            preset.apply(to: &entry)
            entry.dateKey = key
            store.saveCheckIn(entry)
        }
        withAnimation(.spring(duration: 0.4)) {
            savedCount = selectedPresets.count
        }
    }
}

func missedCheckInDays(store: WellnessStore, lookback: Int = 14) -> Int {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    var count = 0
    for i in 1...lookback {
        guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
        if !store.hasCheckedIn(for: date) { count += 1 }
    }
    return count
}
