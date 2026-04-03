import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Timeline Provider

struct WellnessProvider: TimelineProvider {
    func placeholder(in context: Context) -> WellnessEntry {
        WellnessEntry(date: Date(), data: .empty)
    }

    func getSnapshot(in context: Context, completion: @escaping (WellnessEntry) -> Void) {
        let data = WidgetData.load()
        completion(WellnessEntry(date: Date(), data: data))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WellnessEntry>) -> Void) {
        let data = WidgetData.load()
        let entry = WellnessEntry(date: Date(), data: data)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Timeline Entry

struct WellnessEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

// MARK: - Drink Water Intent

struct DrinkWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Drink Water"
    static var description = IntentDescription("Log a glass of water")

    func perform() async throws -> some IntentResult {
        WidgetData.incrementWater()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Widget Views

struct NibiWidgetSmallView: View {
    let entry: WellnessEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Nibi")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(Color(hex: "7C6AEF"))
                Spacer()
                Text("\(entry.data.wellnessScore)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)
            }

            Text(entry.data.scoreLabel)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.secondary)

            Spacer()

            HStack(spacing: 12) {
                miniStat(icon: "drop.fill", value: "\(entry.data.waterGlasses)", color: Color(hex: "5BB8F5"))
                miniStat(icon: "moon.fill", value: entry.data.sleepHours > 0 ? String(format: "%.0f", entry.data.sleepHours) : "–", color: Color(hex: "B4A5FF"))
            }

            Button(intent: DrinkWaterIntent()) {
                HStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                        .font(.caption2)
                    Text("Water")
                        .font(.system(.caption2, design: .rounded).bold())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background(Color(hex: "5BB8F5"))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .containerBackground(for: .widget) {
            Color(hex: "FAF8FF")
        }
    }

    private func miniStat(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(color)
            Text(value)
                .font(.system(.caption, design: .rounded).bold())
                .foregroundStyle(.primary)
        }
    }

    private var scoreColor: Color {
        switch entry.data.wellnessScore {
        case 70...: return Color(hex: "6DD5B8")
        case 40..<70: return Color(hex: "FFD166")
        default: return Color(hex: "FF9A8B")
        }
    }
}

struct NibiWidgetMediumView: View {
    let entry: WellnessEntry

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "C084FC")], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 24, height: 24)
                        .overlay(
                            Text("N")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        )
                    Text("Nibi")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(Color(hex: "7C6AEF"))
                }

                Spacer()

                Text("\(entry.data.wellnessScore)")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)

                Text(entry.data.scoreLabel)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                statRow(icon: "drop.fill", label: "Water", value: "\(entry.data.waterGlasses)/\(entry.data.waterGoal)", color: Color(hex: "5BB8F5"))
                statRow(icon: "moon.fill", label: "Sleep", value: entry.data.sleepHours > 0 ? String(format: "%.1fh", entry.data.sleepHours) : "–", color: Color(hex: "B4A5FF"))
                statRow(icon: "figure.walk", label: "Move", value: "\(entry.data.movementMinutes)m", color: Color(hex: "FF8C61"))

                Button(intent: DrinkWaterIntent()) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.caption2)
                        Text("Drink Water")
                            .font(.system(.caption2, design: .rounded).bold())
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "5BB8F5"))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .containerBackground(for: .widget) {
            Color(hex: "FAF8FF")
        }
    }

    private func statRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(color)
                .frame(width: 16)
            Text(label)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.caption, design: .rounded).bold())
                .foregroundStyle(.primary)
        }
    }

    private var scoreColor: Color {
        switch entry.data.wellnessScore {
        case 70...: return Color(hex: "6DD5B8")
        case 40..<70: return Color(hex: "FFD166")
        default: return Color(hex: "FF9A8B")
        }
    }
}

// MARK: - Widget Definition

struct NibiWellnessWidget: Widget {
    let kind: String = "NibiWellnessWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WellnessProvider()) { entry in
            if #available(iOSApplicationExtension 17.0, *) {
                NibiWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("Nibi Wellness")
        .description("Your daily wellness score and quick actions.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct NibiWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WellnessEntry

    var body: some View {
        switch family {
        case .systemMedium:
            NibiWidgetMediumView(entry: entry)
        default:
            NibiWidgetSmallView(entry: entry)
        }
    }
}

// MARK: - Color Extension (Widget)

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
