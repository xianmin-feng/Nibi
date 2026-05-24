import AppIntents
import SwiftData

// MARK: - Shared SwiftData Access

private enum IntentModelContainer {
    static let shared: ModelContainer = {
        let schema = Schema([WellnessEntry.self, ChatMessage.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: [config])
    }()

    @MainActor
    static func todayEntry() -> WellnessEntry {
        let context = shared.mainContext
        let key = WellnessEntry.keyFor(Date())
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let entry = WellnessEntry(date: Date())
        context.insert(entry)
        try? context.save()
        return entry
    }

    @MainActor
    static func save() {
        try? shared.mainContext.save()
    }
}

// MARK: - Log Water

struct LogWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Water"
    static var description = IntentDescription("Log glasses of water to your Nibi wellness tracker.")
    static var openAppWhenRun = false

    @Parameter(title: "Glasses", default: 1)
    var glasses: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let clamped = max(1, min(glasses, 10))
        let entry = IntentModelContainer.todayEntry()
        entry.waterGlasses += clamped
        IntentModelContainer.save()
        WidgetData.syncFromEntry(entry)

        let total = entry.waterGlasses
        let goal = WellnessEntry.waterGoal
        if total >= goal {
            return .result(dialog: "Logged \(clamped) \(clamped == 1 ? "glass" : "glasses"). You've hit your goal of \(goal) glasses!")
        }
        return .result(dialog: "Logged \(clamped) \(clamped == 1 ? "glass" : "glasses"). You're at \(total)/\(goal) for today.")
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$glasses) glasses of water")
    }
}

// MARK: - Log Movement

struct LogMovementIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Movement"
    static var description = IntentDescription("Log minutes of movement to your Nibi wellness tracker.")
    static var openAppWhenRun = false

    @Parameter(title: "Minutes", default: 10)
    var minutes: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let clamped = max(1, min(minutes, 120))
        let entry = IntentModelContainer.todayEntry()
        entry.movementMinutes += clamped
        IntentModelContainer.save()

        let total = entry.movementMinutes
        let goal = WellnessEntry.movementGoal
        return .result(dialog: "Logged \(clamped) min of movement. You're at \(total)/\(goal) min today.")
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$minutes) minutes of movement")
    }
}

// MARK: - Log Meals

struct LogMealIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Meal"
    static var description = IntentDescription("Log a meal to your Nibi wellness tracker.")
    static var openAppWhenRun = false

    @Parameter(title: "Meals", default: 1)
    var count: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let clamped = max(1, min(count, 6))
        let entry = IntentModelContainer.todayEntry()
        entry.mealsLogged = min(entry.mealsLogged + clamped, 10)
        IntentModelContainer.save()

        return .result(dialog: "Logged \(clamped) \(clamped == 1 ? "meal" : "meals"). Total today: \(entry.mealsLogged).")
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$count) meals")
    }
}

// MARK: - Check Wellness Score

struct CheckWellnessIntent: AppIntent {
    static var title: LocalizedStringResource = "Check Wellness Score"
    static var description = IntentDescription("Check your current Nibi wellness score for today.")
    static var openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let entry = IntentModelContainer.todayEntry()
        let score = entry.wellnessScore

        if score == 0 {
            return .result(dialog: "You haven't logged anything today yet. Open Nibi to check in!")
        }

        var parts: [String] = []
        parts.append("Your wellness score is \(score)/100 (\(entry.scoreLabel))")
        if entry.waterGlasses > 0 {
            parts.append("Water: \(entry.waterGlasses)/\(WellnessEntry.waterGoal)")
        }
        if entry.movementMinutes > 0 {
            parts.append("Movement: \(entry.movementMinutes)/\(WellnessEntry.movementGoal) min")
        }
        if let mood = entry.moodType {
            parts.append("Mood: \(mood.label)")
        }

        return .result(dialog: "\(parts.joined(separator: ". ")).")
    }
}

// MARK: - Log Meditation

struct LogMeditationIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Meditation"
    static var description = IntentDescription("Log minutes of meditation to your Nibi wellness tracker.")
    static var openAppWhenRun = false

    @Parameter(title: "Minutes", default: 5)
    var minutes: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let clamped = max(1, min(minutes, 60))
        let entry = IntentModelContainer.todayEntry()
        entry.meditationMinutes += clamped
        IntentModelContainer.save()

        return .result(dialog: "Logged \(clamped) min of meditation. Total today: \(entry.meditationMinutes) min.")
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$minutes) minutes of meditation")
    }
}

// MARK: - Shortcuts Provider

struct NibiShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogWaterIntent(),
            phrases: [
                "Log water in \(.applicationName)",
                "Drink water in \(.applicationName)"
            ],
            shortTitle: "Log Water",
            systemImageName: "drop.fill"
        )
        AppShortcut(
            intent: LogMovementIntent(),
            phrases: [
                "Log movement in \(.applicationName)",
                "Log exercise in \(.applicationName)"
            ],
            shortTitle: "Log Movement",
            systemImageName: "figure.walk"
        )
        AppShortcut(
            intent: CheckWellnessIntent(),
            phrases: [
                "Check my wellness in \(.applicationName)",
                "How am I doing in \(.applicationName)",
                "Wellness score in \(.applicationName)"
            ],
            shortTitle: "Wellness Score",
            systemImageName: "heart.fill"
        )
        AppShortcut(
            intent: LogMealIntent(),
            phrases: [
                "Log a meal in \(.applicationName)",
                "Log food in \(.applicationName)"
            ],
            shortTitle: "Log Meal",
            systemImageName: "fork.knife"
        )
        AppShortcut(
            intent: LogMeditationIntent(),
            phrases: [
                "Log meditation in \(.applicationName)"
            ],
            shortTitle: "Log Meditation",
            systemImageName: "brain.head.profile"
        )
    }
}
