import SwiftUI

struct TrendsSectionView: View {
    @Environment(WellnessStore.self) private var store
    @State private var selectedMetric: TrendMetric = .score
    @State private var timeRange: TrendRange = .month
    @State private var expanded: Bool = UserDefaults.standard.object(forKey: "nibi_trends_expanded_v2") == nil ? true : UserDefaults.standard.bool(forKey: "nibi_trends_expanded_v2")

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader

            if expanded {
                rangePicker
                metricPicker
                chartSection
                statsSection
            }
        }
        .animation(.spring(duration: 0.3), value: expanded)
    }

    // MARK: - Header

    private var sectionHeader: some View {
        Button {
            withAnimation(.spring(duration: 0.3)) {
                expanded.toggle()
                UserDefaults.standard.set(expanded, forKey: "nibi_trends_expanded_v2")
            }
        } label: {
            HStack(spacing: 6) {
                Text("Trends")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .rotationEffect(.degrees(expanded ? 0 : -90))

                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Range Picker

    private var rangePicker: some View {
        Picker("Range", selection: $timeRange) {
            ForEach(TrendRange.allCases) { range in
                Text(range.label).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Metric Picker

    private var metricPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TrendMetric.allCases) { metric in
                    Button {
                        withAnimation(.spring(duration: 0.25)) { selectedMetric = metric }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: metric.icon)
                                .font(.system(size: 11))
                            Text(metric.label)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(selectedMetric == metric ? .white : metric.color)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedMetric == metric ? metric.color : metric.color.opacity(0.1))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Chart

    private var chartSection: some View {
        let data = trendData
        let hasData = data.contains { $0.value > 0 }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(selectedMetric.label)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Spacer()

                if let avg = averageValue(data) {
                    Text("Avg: \(formattedValue(avg))")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(selectedMetric.color)
                }
            }

            if hasData {
                trendChart(data: data)
            } else {
                Text("No data for this period yet")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            }
        }
        .padding(20)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        .shadow(color: NibiTheme.cardShadow, radius: 8, y: 2)
    }

    private func trendChart(data: [TrendPoint]) -> some View {
        let maxVal = data.map(\.value).max() ?? 1
        let normalizedMax = max(maxVal, 1.0)

        return VStack(spacing: 0) {
            GeometryReader { geo in
                let width = geo.size.width
                let height: CGFloat = 160
                let stepX = data.count > 1 ? width / CGFloat(data.count - 1) : width / 2

                ZStack(alignment: .bottomLeading) {
                    ForEach(0..<4, id: \.self) { i in
                        let y = height * CGFloat(i) / 3
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: width, y: y))
                        }
                        .stroke(NibiTheme.textSecondary.opacity(0.1), lineWidth: 0.5)
                    }

                    if data.count > 1 {
                        Path { path in
                            for (index, point) in data.enumerated() {
                                let x = CGFloat(index) * stepX
                                let y = height - (CGFloat(point.value / normalizedMax) * height)
                                if index == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                        }
                        .stroke(selectedMetric.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                        Path { path in
                            for (index, point) in data.enumerated() {
                                let x = CGFloat(index) * stepX
                                let y = height - (CGFloat(point.value / normalizedMax) * height)
                                if index == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                            if let last = data.indices.last {
                                path.addLine(to: CGPoint(x: CGFloat(last) * stepX, y: height))
                                path.addLine(to: CGPoint(x: 0, y: height))
                                path.closeSubpath()
                            }
                        }
                        .fill(
                            LinearGradient(
                                colors: [selectedMetric.color.opacity(0.2), selectedMetric.color.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        ForEach(data.indices, id: \.self) { index in
                            let point = data[index]
                            if point.value > 0 {
                                let x = CGFloat(index) * stepX
                                let y = height - (CGFloat(point.value / normalizedMax) * height)
                                Circle()
                                    .fill(selectedMetric.color)
                                    .frame(width: 6, height: 6)
                                    .position(x: x, y: y)
                            }
                        }
                    }
                }
                .frame(height: height)
            }
            .frame(height: 160)

            if data.count <= 14 {
                HStack(spacing: 0) {
                    ForEach(data.indices, id: \.self) { index in
                        if index == 0 || index == data.count - 1 || index == data.count / 2 {
                            Text(data[index].label)
                                .font(.system(size: 9, weight: .medium, design: .rounded))
                                .foregroundStyle(NibiTheme.textSecondary)
                        }
                        if index < data.count - 1 { Spacer() }
                    }
                }
                .padding(.top, 6)
            }
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        let data = trendData.filter { $0.value > 0 }
        guard !data.isEmpty else { return AnyView(EmptyView()) }

        let values = data.map(\.value)
        let avg = values.reduce(0, +) / Double(values.count)
        let best = values.max() ?? 0
        let lowest = values.min() ?? 0
        let daysLogged = data.count

        return AnyView(
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                statCard(title: "Average", value: formattedValue(avg), color: selectedMetric.color)
                statCard(title: "Best", value: formattedValue(best), color: Color(hex: "6DD5B8"))
                statCard(title: "Lowest", value: formattedValue(lowest), color: Color(hex: "FF9A8B"))
                statCard(title: "Days Logged", value: "\(daysLogged)", color: NibiTheme.primary)
            }
        )
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(title)
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(NibiTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    // MARK: - Data

    private var trendData: [TrendPoint] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let days = timeRange.days
        let entries = store.recentEntries(days: days)
        let entryMap = Dictionary(uniqueKeysWithValues: entries.map { (WellnessEntry.keyFor($0.date), $0) })

        return (0..<days).reversed().compactMap { offset -> TrendPoint? in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = WellnessEntry.keyFor(date)
            let entry = entryMap[key]
            let value = extractValue(from: entry)
            let label = dayLabel(for: date, range: timeRange)
            return TrendPoint(date: date, value: value, label: label)
        }
    }

    private func extractValue(from entry: WellnessEntry?) -> Double {
        guard let e = entry else { return 0 }
        switch selectedMetric {
        case .score: return Double(e.wellnessScore)
        case .sleep: return e.sleepHours
        case .water: return Double(e.waterGlasses)
        case .movement: return Double(e.movementMinutes)
        case .stress: return e.stressLevel
        case .meals: return Double(e.mealsLogged)
        case .meditation: return Double(e.meditationMinutes)
        }
    }

    private static let trendDayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f
    }()

    private func dayLabel(for date: Date, range: TrendRange) -> String {
        Self.trendDayFormatter.string(from: date)
    }

    private func averageValue(_ data: [TrendPoint]) -> Double? {
        let nonZero = data.filter { $0.value > 0 }
        guard !nonZero.isEmpty else { return nil }
        return nonZero.map(\.value).reduce(0, +) / Double(nonZero.count)
    }

    private func formattedValue(_ value: Double) -> String {
        switch selectedMetric {
        case .sleep: return String(format: "%.1fh", value)
        case .water: return "\(Int(value))g"
        case .movement: return "\(Int(value))m"
        case .stress: return String(format: "%.0f", value)
        case .meals: return "\(Int(value))"
        case .meditation: return "\(Int(value))m"
        case .score: return "\(Int(value))"
        }
    }
}

// MARK: - Supporting Types

private struct TrendPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    let label: String
}

enum TrendMetric: String, CaseIterable, Identifiable {
    case score, sleep, water, movement, stress, meals, meditation

    var id: String { rawValue }

    var label: String {
        switch self {
        case .score: return "Score"
        case .sleep: return "Sleep"
        case .water: return "Water"
        case .movement: return "Movement"
        case .stress: return "Stress"
        case .meals: return "Meals"
        case .meditation: return "Meditation"
        }
    }

    var icon: String {
        switch self {
        case .score: return "chart.line.uptrend.xyaxis"
        case .sleep: return "moon.fill"
        case .water: return "drop.fill"
        case .movement: return "figure.walk"
        case .stress: return "brain.head.profile"
        case .meals: return "fork.knife"
        case .meditation: return "wind"
        }
    }

    var color: Color {
        switch self {
        case .score: return NibiTheme.primary
        case .sleep: return NibiTheme.sleep
        case .water: return NibiTheme.hydration
        case .movement: return NibiTheme.movement
        case .stress: return NibiTheme.stress
        case .meals: return NibiTheme.nutrition
        case .meditation: return NibiTheme.meditation
        }
    }
}

enum TrendRange: String, CaseIterable, Identifiable {
    case week = "7 Days"
    case twoWeeks = "14 Days"
    case month = "30 Days"

    var id: String { rawValue }
    var label: String { rawValue }

    var days: Int {
        switch self {
        case .week: return 7
        case .twoWeeks: return 14
        case .month: return 30
        }
    }
}

#Preview {
    ScrollView {
        TrendsSectionView()
            .padding(.horizontal, 16)
    }
    .environment(WellnessStore())
}
