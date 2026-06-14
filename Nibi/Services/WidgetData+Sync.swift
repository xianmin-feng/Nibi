import Foundation

extension WidgetData {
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
