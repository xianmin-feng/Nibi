import SwiftUI

enum WeightUnit: String {
    case kg, lbs

    var label: String {
        switch self {
        case .kg: "kg"
        case .lbs: "lbs"
        }
    }

    func display(_ kg: Double) -> Double {
        switch self {
        case .kg: return kg
        case .lbs: return kg * 2.2046226218
        }
    }

    func toKg(_ value: Double) -> Double {
        switch self {
        case .kg: return value
        case .lbs: return value / 2.2046226218
        }
    }

    static var current: WeightUnit {
        get {
            let raw = UserDefaults.standard.string(forKey: "nibi_weight_unit") ?? "kg"
            return WeightUnit(rawValue: raw) ?? .kg
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "nibi_weight_unit")
        }
    }
}

struct WeightLogSheet: View {
    let store: WellnessStore
    @Environment(\.dismiss) private var dismiss
    @State private var input: String = ""
    @State private var unit: WeightUnit = WeightUnit.current
    @FocusState private var inputFocused: Bool

    private var sel: WellnessEntry {
        let _ = store.dataVersion
        return store.selectedEntry
    }

    private var history: [(date: Date, kg: Double)] {
        let _ = store.dataVersion
        return store.weightHistory(days: 30).reversed()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerCard
                    historySection
                }
                .padding(16)
            }
            .background(NibiTheme.background)
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { commit() }
                        .font(.system(.body, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                        .disabled(parsedKg == nil)
                }
            }
            .onAppear {
                prefillInput()
                inputFocused = true
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(sel.weightKg == nil ? "Add today's weight" : "Update today's weight")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(NibiTheme.textSecondary)

            HStack(spacing: 12) {
                TextField("0.0", text: $input)
                    .keyboardType(.decimalPad)
                    .focused($inputFocused)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Picker("", selection: $unit) {
                    Text("kg").tag(WeightUnit.kg)
                    Text("lbs").tag(WeightUnit.lbs)
                }
                .pickerStyle(.segmented)
                .frame(width: 110)
                .onChange(of: unit) { _, newValue in
                    WeightUnit.current = newValue
                    convertInput(toUnit: newValue)
                }
            }
        }
        .padding(20)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
    }

    @ViewBuilder
    private var historySection: some View {
        if history.isEmpty {
            Text("History will appear here once you've logged a few days.")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(NibiTheme.textSecondary)
                .padding(.horizontal, 4)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                VStack(spacing: 0) {
                    ForEach(Array(history.enumerated()), id: \.offset) { idx, entry in
                        historyRow(entry: entry)
                        if idx < history.count - 1 {
                            Divider().padding(.leading, 16)
                        }
                    }
                }
                .background(NibiTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
            }
        }
    }

    private func historyRow(entry: (date: Date, kg: Double)) -> some View {
        HStack {
            Text(Self.dateFormatter.string(from: entry.date))
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)
            Spacer()
            Text(String(format: "%.1f %@", unit.display(entry.kg), unit.label))
                .font(.system(.subheadline, design: .rounded).bold())
                .foregroundStyle(NibiTheme.textPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f
    }()

    private var parsedKg: Double? {
        guard let value = Double(input.replacingOccurrences(of: ",", with: ".")), value > 0 else { return nil }
        return unit.toKg(value)
    }

    private func prefillInput() {
        if let kg = sel.weightKg {
            input = String(format: "%.1f", unit.display(kg))
        }
    }

    private func convertInput(toUnit newUnit: WeightUnit) {
        guard let value = Double(input.replacingOccurrences(of: ",", with: ".")), value > 0 else { return }
        // Old unit before this change is `newUnit`'s opposite — but @State `unit` already mutated.
        // We need to re-display the previously-stored kg in the new unit.
        if let kg = sel.weightKg {
            input = String(format: "%.1f", newUnit.display(kg))
        } else {
            // Convert the typed value from the old unit into kg, then display in new unit.
            let oldUnit: WeightUnit = newUnit == .kg ? .lbs : .kg
            let kg = oldUnit.toKg(value)
            input = String(format: "%.1f", newUnit.display(kg))
        }
    }

    private func commit() {
        guard let kg = parsedKg else { return }
        store.setWeight(kg)
        dismiss()
    }
}
