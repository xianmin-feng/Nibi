import Foundation
import SwiftData

@Model
final class WellnessEntry {
    var id: UUID
    var date: Date
    var dateKey: String
    var mood: String?
    var sleepHours: Double
    var stressLevel: Double
    var waterGlasses: Int
    var movementMinutes: Int
    var mealsLogged: Int
    var heartRateBPM: Int?
    var heartRateReadings: [Int]
    var meditationMinutes: Int = 0
    var stretchMinutes: Int = 0
    var readingMinutes: Int = 0
    var screenBreaks: Int = 0
    var notes: String
    var weightKg: Double? = nil

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        mood: MoodType? = nil,
        sleepHours: Double = 0,
        stressLevel: Double = 0,
        waterGlasses: Int = 0,
        movementMinutes: Int = 0,
        mealsLogged: Int = 0,
        heartRateBPM: Int? = nil,
        heartRateReadings: [Int] = [],
        meditationMinutes: Int = 0,
        stretchMinutes: Int = 0,
        readingMinutes: Int = 0,
        screenBreaks: Int = 0,
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.dateKey = Self.keyFor(date)
        self.mood = mood?.rawValue
        self.sleepHours = sleepHours
        self.stressLevel = stressLevel
        self.waterGlasses = waterGlasses
        self.movementMinutes = movementMinutes
        self.mealsLogged = mealsLogged
        self.heartRateBPM = heartRateBPM
        self.heartRateReadings = heartRateReadings
        self.meditationMinutes = meditationMinutes
        self.stretchMinutes = stretchMinutes
        self.readingMinutes = readingMinutes
        self.screenBreaks = screenBreaks
        self.notes = notes
    }

    // MARK: - Mood Accessors

    var moodType: MoodType? {
        get { mood.flatMap { MoodType(rawValue: $0) } }
        set { mood = newValue?.rawValue }
    }

    // MARK: - Date Key

    private static let dateKeyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func keyFor(_ date: Date) -> String {
        dateKeyFormatter.string(from: date)
    }

    // MARK: - Goals (reads user-configured values from onboarding, falls back to defaults)

    static var waterGoal: Int {
        let v = UserDefaults.standard.integer(forKey: "nibi_goal_water")
        return v > 0 ? v : 8
    }
    static let movementGoal = 30
    static let mealsGoal = 3
    static var sleepGoal: Double {
        let v = UserDefaults.standard.double(forKey: "nibi_goal_sleep")
        return v > 0 ? v : 8.0
    }
    static let meditationGoal = 10
    static let stretchGoal = 15
    static let readingGoal = 20
    static let screenBreakGoal = 4

    var waterProgress: Double { Double(waterGlasses) / Double(Self.waterGoal) }
    var movementProgress: Double { Double(movementMinutes) / Double(Self.movementGoal) }
    var mealsProgress: Double { Double(mealsLogged) / Double(Self.mealsGoal) }
    var sleepProgress: Double { sleepHours / Self.sleepGoal }
    var stressNormalized: Double { stressLevel / 10.0 }
    var meditationProgress: Double { Double(meditationMinutes) / Double(Self.meditationGoal) }
    var stretchProgress: Double { Double(stretchMinutes) / Double(Self.stretchGoal) }
    var readingProgress: Double { Double(readingMinutes) / Double(Self.readingGoal) }
    var screenBreakProgress: Double { Double(screenBreaks) / Double(Self.screenBreakGoal) }

    var averageHeartRate: Int? {
        guard !heartRateReadings.isEmpty else { return heartRateBPM }
        return heartRateReadings.reduce(0, +) / heartRateReadings.count
    }

    var heartRateLabel: String {
        if let bpm = averageHeartRate ?? heartRateBPM {
            return "\(bpm) BPM"
        }
        return "Not logged"
    }

    // MARK: - Overall Score (0–100)
    //
    // Fixed denominator: all 6 core metrics always count (unlogged = 0 pts).
    // Bonus activities and heart rate can add extra points up to 100.
    //
    // Core weights (total 85):
    //   Mood 20, Sleep 25, Hydration 15, Movement 10, Nutrition 5, Stress 10
    // Bonus (up to 15):
    //   Meditation 4, Stretch 3, Reading 3, Screen breaks 3, Heart rate 2

    var wellnessScore: Int {
        let hasAnyData = moodType != nil || sleepHours > 0 || waterGlasses > 0
            || movementMinutes > 0 || mealsLogged > 0 || stressLevel > 0
            || meditationMinutes > 0 || stretchMinutes > 0 || readingMinutes > 0
            || screenBreaks > 0 || heartRateBPM != nil
        guard hasAnyData else { return 0 }

        var score: Double = 0

        // Mood: 0–20 pts
        if let m = moodType {
            score += m.numericValue / 5.0 * 20.0
        }

        // Sleep: 0–25 pts (bell curve peaking at goal, gentle taper for over/under)
        if sleepHours > 0 {
            let ideal = Self.sleepGoal
            let diff = abs(sleepHours - ideal)
            let sleepScore: Double
            if diff <= 1.0 {
                sleepScore = 1.0 - (diff * 0.05)
            } else if diff <= 2.0 {
                sleepScore = 0.95 - ((diff - 1.0) * 0.15)
            } else {
                sleepScore = max(0, 0.80 - ((diff - 2.0) * 0.2))
            }
            score += sleepScore * 25.0
        }

        // Hydration: 0–15 pts
        score += min(waterProgress, 1.0) * 15.0

        // Movement: 0–10 pts
        score += min(movementProgress, 1.0) * 10.0

        // Nutrition: 0–5 pts
        score += min(mealsProgress, 1.0) * 5.0

        // Stress: 0–10 pts (lower stress = higher score)
        if stressLevel > 0 {
            score += (1.0 - (stressLevel - 1.0) / 9.0) * 10.0
        }

        // Bonus: Meditation up to 4 pts
        if meditationMinutes > 0 {
            score += min(meditationProgress, 1.0) * 4.0
        }

        // Bonus: Stretch up to 3 pts
        if stretchMinutes > 0 {
            score += min(stretchProgress, 1.0) * 3.0
        }

        // Bonus: Reading up to 3 pts
        if readingMinutes > 0 {
            score += min(readingProgress, 1.0) * 3.0
        }

        // Bonus: Screen breaks up to 3 pts
        if screenBreaks > 0 {
            score += min(screenBreakProgress, 1.0) * 3.0
        }

        // Bonus: Heart rate in healthy resting range (up to 2 pts)
        if let bpm = averageHeartRate ?? heartRateBPM {
            switch bpm {
            case 50...80: score += 2.0
            case 81...100: score += 1.0
            case 40..<50: score += 1.0
            default: break
            }
        }

        return min(100, Int(round(score)))
    }

    var scoreLabel: String {
        switch wellnessScore {
        case 85...100: return "Excellent"
        case 70..<85: return "Great"
        case 55..<70: return "Good"
        case 40..<55: return "Fair"
        default: return "Getting started"
        }
    }
}
