import SwiftUI

struct QuickLogSheet: View {
    let store: WellnessStore
    @Environment(\.dismiss) private var dismiss
    @Environment(HeartRateService.self) private var heartRateService
    @State private var bpmText = ""
    @FocusState private var bpmFocused: Bool

    private var sel: WellnessEntry {
        let _ = store.dataVersion
        return store.selectedEntry
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    headerCaption

                    metricSection(
                        icon: "moon.fill",
                        label: "Sleep",
                        color: NibiTheme.sleep,
                        valueLabel: sel.sleepHours > 0 ? String(format: "%.1f h", sel.sleepHours) : "—",
                        chips: Self.sleepChoices.map { c in
                            (label: c.label, isSelected: c.contains(sel.sleepHours), tap: { store.setSleep(c.value) })
                        }
                    )

                    metricSection(
                        icon: "drop.fill",
                        label: "Water",
                        color: NibiTheme.hydration,
                        valueLabel: sel.waterGlasses > 0 ? "\(sel.waterGlasses) glasses" : "—",
                        chips: Self.waterChoices.map { c in
                            (label: c.label, isSelected: c.contains(sel.waterGlasses), tap: { store.setWater(c.value) })
                        }
                    )

                    metricSection(
                        icon: "fork.knife",
                        label: "Meals",
                        color: NibiTheme.nutrition,
                        valueLabel: sel.mealsLogged > 0 ? "\(sel.mealsLogged) meals" : "—",
                        chips: Self.mealChoices.map { c in
                            (label: c.label, isSelected: c.contains(sel.mealsLogged), tap: { store.setMeals(c.value) })
                        }
                    )

                    metricSection(
                        icon: "figure.walk",
                        label: "Movement",
                        color: NibiTheme.movement,
                        valueLabel: sel.movementMinutes > 0 ? "\(sel.movementMinutes) min" : "—",
                        chips: Self.movementChoices.map { c in
                            (label: c.label, isSelected: c.contains(sel.movementMinutes), tap: { store.setMovement(c.value) })
                        }
                    )

                    metricSection(
                        icon: "brain.head.profile",
                        label: "Stress",
                        color: NibiTheme.stress,
                        valueLabel: sel.stressLevel > 0 ? "\(Int(sel.stressLevel))/10" : "—",
                        chips: Self.stressChoices.map { c in
                            (label: c.label, isSelected: c.contains(sel.stressLevel), tap: { store.setStress(c.value) })
                        }
                    )

                    heartRateSection
                }
                .padding(16)
            }
            .background(NibiTheme.background)
            .navigationTitle("Quick Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }
        }
    }

    private var heartRateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                NibiIcon(name: "heart.fill", color: NibiTheme.heartRate, size: 18)
                    .frame(width: 24)
                Text("Heart Rate")
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Spacer()
                Text(sel.heartRateBPM.map { "\($0) BPM" } ?? "—")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.heartRate)
            }

            HStack(spacing: 8) {
                TextField("Enter BPM", text: $bpmText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .focused($bpmFocused)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(NibiTheme.heartRate.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Button {
                    commitBPM()
                } label: {
                    Text("Set")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(NibiTheme.heartRate)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .disabled(Int(bpmText) == nil)
                .opacity(Int(bpmText) == nil ? 0.5 : 1.0)
            }

            if heartRateService.isAvailable {
                Button {
                    Task {
                        await heartRateService.fetchLatestHeartRate()
                        if let bpm = heartRateService.latestBPM {
                            store.updateHeartRate(bpm)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                            .font(.caption.bold())
                        Text("Sync from Apple Health")
                            .font(.system(.caption, design: .rounded).bold())
                    }
                    .foregroundStyle(NibiTheme.heartRate)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(NibiTheme.heartRate.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(NibiTheme.heartRate.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    private func commitBPM() {
        guard let bpm = Int(bpmText), bpm > 30, bpm < 250 else { return }
        store.logManualHeartRate(bpm)
        bpmText = ""
        bpmFocused = false
    }

    private var headerCaption: some View {
        Text("Tap a chip to log. Changes save instantly.")
            .font(.system(.caption, design: .rounded))
            .foregroundStyle(NibiTheme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metricSection(
        icon: String,
        label: String,
        color: Color,
        valueLabel: String,
        chips: [(label: String, isSelected: Bool, tap: () -> Void)]
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                NibiIcon(name: icon, color: color, size: 18)
                    .frame(width: 24)
                Text(label)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Spacer()
                Text(valueLabel)
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(color)
            }

            HStack(spacing: 6) {
                ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                    CompactChip(
                        label: chip.label,
                        color: color,
                        isSelected: chip.isSelected
                    ) {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            chip.tap()
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    // MARK: - Choice tables

    private struct DoubleChoice {
        let label: String
        let value: Double
        let contains: (Double) -> Bool
    }

    private struct IntChoice {
        let label: String
        let value: Int
        let contains: (Int) -> Bool
    }

    private static let sleepChoices: [DoubleChoice] = [
        .init(label: "<5h", value: 4.0, contains: { $0 > 0 && $0 < 5 }),
        .init(label: "5–7h", value: 6.0, contains: { $0 >= 5 && $0 < 7 }),
        .init(label: "7–9h", value: 8.0, contains: { $0 >= 7 && $0 < 9 }),
        .init(label: "9h+", value: 9.5, contains: { $0 >= 9 })
    ]

    private static let waterChoices: [IntChoice] = [
        .init(label: "0–2", value: 1, contains: { $0 > 0 && $0 <= 2 }),
        .init(label: "3–5", value: 4, contains: { $0 >= 3 && $0 <= 5 }),
        .init(label: "6–8", value: 8, contains: { $0 >= 6 && $0 <= 8 }),
        .init(label: "9+", value: 10, contains: { $0 >= 9 })
    ]

    private static let mealChoices: [IntChoice] = [
        .init(label: "0", value: 0, contains: { $0 == 0 }),
        .init(label: "1", value: 1, contains: { $0 == 1 }),
        .init(label: "2", value: 2, contains: { $0 == 2 }),
        .init(label: "3", value: 3, contains: { $0 == 3 }),
        .init(label: "4+", value: 4, contains: { $0 >= 4 })
    ]

    private static let movementChoices: [IntChoice] = [
        .init(label: "None", value: 0, contains: { $0 == 0 }),
        .init(label: "<15m", value: 10, contains: { $0 > 0 && $0 < 15 }),
        .init(label: "15–30m", value: 20, contains: { $0 >= 15 && $0 < 30 }),
        .init(label: "30–60m", value: 45, contains: { $0 >= 30 && $0 < 60 }),
        .init(label: "60m+", value: 75, contains: { $0 >= 60 })
    ]

    private static let stressChoices: [DoubleChoice] = [
        .init(label: "Calm", value: 2, contains: { $0 > 0 && $0 <= 3 }),
        .init(label: "Light", value: 4, contains: { $0 > 3 && $0 <= 4 }),
        .init(label: "Mod", value: 5, contains: { $0 > 4 && $0 <= 6 }),
        .init(label: "High", value: 7, contains: { $0 > 6 && $0 <= 8 }),
        .init(label: "Severe", value: 9, contains: { $0 > 8 })
    ]
}
