import Foundation

struct WidgetData: Codable {
    var wellnessScore: Int
    var scoreLabel: String
    var waterGlasses: Int
    var waterGoal: Int
    var sleepHours: Double
    var movementMinutes: Int
    var stressLevel: Double
    var moodEmoji: String
    var lastUpdated: Date

    static let empty = WidgetData(
        wellnessScore: 0,
        scoreLabel: "No data",
        waterGlasses: 0,
        waterGoal: 8,
        sleepHours: 0,
        movementMinutes: 0,
        stressLevel: 0,
        moodEmoji: "–",
        lastUpdated: Date()
    )

    static let suiteName = "group.com.nibi.app"
    static let key = "nibi_widget_data"

    static func save(_ data: WidgetData) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: key)
        }
    }

    static func load() -> WidgetData {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(WidgetData.self, from: data) else {
            return .empty
        }
        return decoded
    }

    static func incrementWater() {
        var data = load()
        data.waterGlasses += 1
        data.lastUpdated = Date()
        save(data)
    }

    /// Sync widget data from a WellnessEntry (used by AppIntents outside the main app).
    static func syncFromEntry(_ entry: WellnessEntry) {
        let data = WidgetData(
            wellnessScore: entry.wellnessScore,
            scoreLabel: entry.scoreLabel,
            waterGlasses: entry.waterGlasses,
            waterGoal: WellnessEntry.waterGoal,
            sleepHours: entry.sleepHours,
            movementMinutes: entry.movementMinutes,
            stressLevel: entry.stressLevel,
            moodEmoji: entry.moodType?.label ?? "–",
            lastUpdated: Date()
        )
        save(data)
    }
}
