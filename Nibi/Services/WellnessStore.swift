import Foundation
import Observation
import SwiftData

@Observable
final class WellnessStore {

    var selectedDate: Date = Date()
    var modelContext: ModelContext?
    var dataVersion: Int = 0

    init() {}

    func configure(context: ModelContext) {
        self.modelContext = context
        migrateStressDefaults()
        ensureWelcomeMessage()
    }

    // MARK: - Selected Entry

    var selectedEntry: WellnessEntry {
        entry(for: selectedDate)
    }

    var todayEntry: WellnessEntry {
        entry(for: Date())
    }

    func entry(for date: Date) -> WellnessEntry {
        guard let context = modelContext else { return WellnessEntry(date: date) }
        let key = WellnessEntry.keyFor(date)
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        return WellnessEntry(date: date)
    }

    func hasCheckedIn(for date: Date) -> Bool {
        let key = WellnessEntry.keyFor(date)
        guard let context = modelContext else { return false }
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        guard let entry = try? context.fetch(descriptor).first else { return false }
        return entry.mood != nil
    }

    var hasCheckedInToday: Bool {
        hasCheckedIn(for: Date())
    }

    var isSelectedDateToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    // MARK: - Mutations

    func saveCheckIn(_ entry: WellnessEntry) {
        guard modelContext != nil else { return }
        let target = ensureEntry(for: entry.date)
        target.mood = entry.mood
        target.sleepHours = entry.sleepHours
        target.stressLevel = entry.stressLevel
        target.waterGlasses = entry.waterGlasses
        target.movementMinutes = entry.movementMinutes
        target.mealsLogged = entry.mealsLogged
        target.heartRateBPM = entry.heartRateBPM ?? target.heartRateBPM
        if !entry.heartRateReadings.isEmpty {
            target.heartRateReadings = entry.heartRateReadings
        }
        target.meditationMinutes = entry.meditationMinutes
        target.stretchMinutes = entry.stretchMinutes
        target.readingMinutes = entry.readingMinutes
        target.screenBreaks = entry.screenBreaks
        target.notes = entry.notes
        save()
    }

    func clearEntry(for date: Date) {
        guard let context = modelContext else { return }
        let key = WellnessEntry.keyFor(date)
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        if let entries = try? context.fetch(descriptor) {
            for entry in entries {
                context.delete(entry)
            }
            save()
        }
    }

    func updateWater(_ amount: Int) {
        let e = ensureEntry(for: selectedDate)
        e.waterGlasses = max(0, e.waterGlasses + amount)
        save()
    }

    func updateSleep(_ delta: Double) {
        let e = ensureEntry(for: selectedDate)
        e.sleepHours = max(0, min(e.sleepHours + delta, 24))
        save()
    }

    func updateMovement(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.movementMinutes = max(0, e.movementMinutes + minutes)
        save()
    }

    func updateMeals(_ count: Int) {
        let e = ensureEntry(for: selectedDate)
        e.mealsLogged = max(0, min(e.mealsLogged + count, 10))
        save()
    }

    func updateStress(_ level: Double) {
        let e = ensureEntry(for: selectedDate)
        e.stressLevel = max(1, min(level, 10))
        save()
    }

    func updateHeartRate(_ bpm: Int) {
        let e = ensureEntry(for: selectedDate)
        e.heartRateBPM = bpm
        e.heartRateReadings.append(bpm)
        save()
    }

    func logManualHeartRate(_ bpm: Int) {
        guard bpm > 30 && bpm < 250 else { return }
        updateHeartRate(bpm)
    }

    func updateMeditation(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.meditationMinutes = max(0, e.meditationMinutes + minutes)
        save()
    }

    func updateStretching(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.stretchMinutes = max(0, e.stretchMinutes + minutes)
        save()
    }

    func updateReading(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.readingMinutes = max(0, e.readingMinutes + minutes)
        save()
    }

    func updateScreenBreaks(_ count: Int) {
        let e = ensureEntry(for: selectedDate)
        e.screenBreaks = max(0, e.screenBreaks + count)
        save()
    }

    func updateMood(_ mood: MoodType) {
        let e = ensureEntry(for: selectedDate)
        e.moodType = mood
        save()
    }

    func updateNotes(_ notes: String) {
        let e = ensureEntry(for: selectedDate)
        e.notes = notes
        save()
    }

    func setMeditation(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.meditationMinutes = max(0, minutes)
        save()
    }

    func setStretching(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.stretchMinutes = max(0, minutes)
        save()
    }

    func setReading(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.readingMinutes = max(0, minutes)
        save()
    }

    func setScreenBreaks(_ count: Int) {
        let e = ensureEntry(for: selectedDate)
        e.screenBreaks = max(0, count)
        save()
    }

    func setWater(_ glasses: Int) {
        let e = ensureEntry(for: selectedDate)
        e.waterGlasses = max(0, glasses)
        save()
    }

    func setSleep(_ hours: Double) {
        let e = ensureEntry(for: selectedDate)
        e.sleepHours = max(0, min(hours, 24))
        save()
    }

    func setMovement(_ minutes: Int) {
        let e = ensureEntry(for: selectedDate)
        e.movementMinutes = max(0, minutes)
        save()
    }

    func setMeals(_ count: Int) {
        let e = ensureEntry(for: selectedDate)
        e.mealsLogged = max(0, min(count, 10))
        save()
    }

    func setStress(_ level: Double) {
        let e = ensureEntry(for: selectedDate)
        e.stressLevel = max(0, min(level, 10))
        save()
    }

    func setWeight(_ kg: Double?) {
        let e = ensureEntry(for: selectedDate)
        if let kg, kg > 0 {
            e.weightKg = kg
        } else {
            e.weightKg = nil
        }
        save()
    }

    /// Returns weight entries (date, kg) within the last N days, sorted oldest → newest.
    func weightHistory(days: Int = 30) -> [(date: Date, kg: Double)] {
        guard let context = modelContext else { return [] }
        let calendar = Calendar.current
        guard let startDate = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: Date())) else { return [] }
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.date >= startDate && $0.weightKg != nil },
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        let entries = (try? context.fetch(descriptor)) ?? []
        return entries.compactMap { entry in
            guard let kg = entry.weightKg else { return nil }
            return (date: entry.date, kg: kg)
        }
    }

    /// Returns the very first (oldest) recorded weight, used as "starting weight".
    func startingWeightKg() -> Double? {
        startingWeightEntry()?.weightKg
    }

    /// Returns the entry containing the very first recorded weight.
    func startingWeightEntry() -> WellnessEntry? {
        guard let context = modelContext else { return nil }
        var descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.weightKg != nil },
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        descriptor.fetchLimit = 1
        return (try? context.fetch(descriptor))?.first
    }

    /// Date of the earliest WellnessEntry (any field), used as program Day 1.
    func programStartDate() -> Date? {
        guard let context = modelContext else { return nil }
        var descriptor = FetchDescriptor<WellnessEntry>(
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        descriptor.fetchLimit = 1
        return (try? context.fetch(descriptor))?.first?.date
    }

    /// Date of the most recent weigh-in strictly before the given date.
    func lastWeightLogDate(before date: Date) -> Date? {
        guard let context = modelContext else { return nil }
        let start = Calendar.current.startOfDay(for: date)
        var descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.weightKg != nil && $0.date < start },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return (try? context.fetch(descriptor))?.first?.date
    }

    // MARK: - Chat Messages (cached to avoid repeated fetches)

    private var _cachedMessages: [ChatMessage]?

    var chatMessages: [ChatMessage] {
        if let cached = _cachedMessages { return cached }
        guard let context = modelContext else { return [] }
        let descriptor = FetchDescriptor<ChatMessage>(
            sortBy: [SortDescriptor(\.timestamp, order: .forward)]
        )
        let result = (try? context.fetch(descriptor)) ?? []
        _cachedMessages = result
        return result
    }

    private func invalidateMessageCache() {
        _cachedMessages = nil
    }

    func addMessage(_ message: ChatMessage) {
        guard let context = modelContext else { return }
        context.insert(message)
        invalidateMessageCache()
        save()
    }

    func clearChat() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<ChatMessage>()
        if let all = try? context.fetch(descriptor) {
            for msg in all { context.delete(msg) }
        }
        let welcome = ChatMessage(
            content: "Fresh start! How can I support you today?",
            isFromUser: false
        )
        context.insert(welcome)
        invalidateMessageCache()
        save()
    }

    // MARK: - Statistics

    func recentEntries(days: Int = 7) -> [WellnessEntry] {
        guard let context = modelContext else { return [] }
        let calendar = Calendar.current
        guard let startDate = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: Date())) else { return [] }
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.date >= startDate },
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    var currentStreak: Int {
        guard let context = modelContext else { return 0 }
        let calendar = Calendar.current
        guard let startDate = calendar.date(byAdding: .day, value: -60, to: calendar.startOfDay(for: Date())) else { return 0 }
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.date >= startDate && $0.mood != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        guard let entries = try? context.fetch(descriptor) else { return 0 }

        let dateKeys = Set(entries.map(\.dateKey))
        var streak = 0
        var date = Date()
        while true {
            let key = WellnessEntry.keyFor(date)
            guard dateKeys.contains(key) else { break }
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return streak
    }

    func averageMood(days: Int = 7) -> Double? {
        let recent = recentEntries(days: days).compactMap { $0.moodType?.numericValue }
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0, +) / Double(recent.count)
    }

    func hasEntry(for date: Date) -> Bool {
        guard let context = modelContext else { return false }
        let key = WellnessEntry.keyFor(date)
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        guard let entry = try? context.fetch(descriptor).first else { return false }
        return entry.mood != nil
            || entry.sleepHours > 0
            || entry.waterGlasses > 0
            || entry.movementMinutes > 0
            || entry.stressLevel > 0
            || entry.mealsLogged > 0
            || entry.heartRateBPM != nil
    }

    private static let timeContextFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f
    }()

    var wellnessContext: String {
        buildContext(routineStore: nil, customCardStore: nil)
    }

    func buildContext(routineStore: RoutineStore?, customCardStore: CustomCardStore?) -> String {
        let t = todayEntry
        var parts: [String] = []
        parts.append("Date: \(WellnessEntry.keyFor(Date()))")
        parts.append("Current time: \(Self.timeContextFormatter.string(from: Date())) (\(timeOfDayLabel))")

        let intentionKey = "nibi_intention_\(WellnessEntry.keyFor(Date()))"
        if let intention = UserDefaults.standard.string(forKey: intentionKey), !intention.isEmpty {
            parts.append("Today's intention: \"\(intention)\"")
        }

        if let mood = t.moodType {
            parts.append("Today's mood: \(mood.label)")
        }
        if t.sleepHours > 0 {
            parts.append("Sleep: \(String(format: "%.1f", t.sleepHours)) hours (goal: \(Int(WellnessEntry.sleepGoal))h)")
        }
        if t.stressLevel > 0 {
            parts.append("Stress level: \(Int(t.stressLevel))/10")
        }
        if t.waterGlasses > 0 {
            parts.append("Water: \(t.waterGlasses)/\(WellnessEntry.waterGoal) glasses")
        }
        if t.movementMinutes > 0 {
            parts.append("Movement: \(t.movementMinutes)/\(WellnessEntry.movementGoal) minutes")
        }
        if t.mealsLogged > 0 {
            parts.append("Meals: \(t.mealsLogged)/\(WellnessEntry.mealsGoal)")
        }
        if let hr = t.averageHeartRate {
            parts.append("Heart rate (avg today): \(hr) BPM")
        } else if let hr = t.heartRateBPM {
            parts.append("Latest heart rate: \(hr) BPM")
        }
        if t.heartRateReadings.count > 1 {
            let minHR = t.heartRateReadings.min() ?? 0
            let maxHR = t.heartRateReadings.max() ?? 0
            parts.append("Heart rate range today: \(minHR)–\(maxHR) BPM")
        }
        if t.meditationMinutes > 0 {
            parts.append("Meditation: \(t.meditationMinutes)/\(WellnessEntry.meditationGoal) min")
        }
        if t.stretchMinutes > 0 {
            parts.append("Stretching: \(t.stretchMinutes)/\(WellnessEntry.stretchGoal) min")
        }
        if t.readingMinutes > 0 {
            parts.append("Reading: \(t.readingMinutes)/\(WellnessEntry.readingGoal) min")
        }
        if t.screenBreaks > 0 {
            parts.append("Screen breaks: \(t.screenBreaks)/\(WellnessEntry.screenBreakGoal)")
        }
        if !t.notes.isEmpty {
            parts.append("User notes: \"\(t.notes)\"")
        }

        if t.wellnessScore > 0 {
            parts.append("Today's wellness score: \(t.wellnessScore)/100 (\(t.scoreLabel))")
        }

        let streak = currentStreak
        if streak > 1 {
            parts.append("Check-in streak: \(streak) days")
        }

        if let avg = averageMood() {
            parts.append("Average mood (7d): \(String(format: "%.1f", avg))/5")
        }

        if let routine = routineStore {
            let todayClasses = routine.todayClasses
            if !todayClasses.isEmpty {
                let classNames = todayClasses.map { "\($0.name) at \($0.time) (\($0.location))" }
                parts.append("Today's fitness classes: \(classNames.joined(separator: ", "))")
            }
            if !routine.supplements.isEmpty {
                let taken = routine.supplements.filter { routine.isChecked($0.id) }.map(\.name)
                let remaining = routine.supplements.filter { !routine.isChecked($0.id) }.map(\.name)
                if !taken.isEmpty {
                    parts.append("Supplements taken today: \(taken.joined(separator: ", "))")
                }
                if !remaining.isEmpty {
                    parts.append("Supplements remaining: \(remaining.joined(separator: ", "))")
                }
            }
        }

        if let cards = customCardStore, !cards.cards.isEmpty {
            let today = Date()
            let logged = cards.cards.compactMap { card -> String? in
                let val = cards.value(for: card.id, on: today)
                guard val > 0 else { return nil }
                return "\(card.title): \(val)/\(card.goal) \(card.unit)"
            }
            if !logged.isEmpty {
                parts.append("Custom tracking: \(logged.joined(separator: ", "))")
            }
        }

        return parts.joined(separator: "\n")
    }

    var timeOfDayLabel: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "morning"
        case 12..<17: return "afternoon"
        case 17..<21: return "evening"
        default: return "night"
        }
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default: return "Hey there"
        }
    }

    // MARK: - Fetch for Export

    func totalWaterAllTime() -> Int {
        fetchAllEntries().reduce(0) { $0 + $1.waterGlasses }
    }

    func fetchAllEntries() -> [WellnessEntry] {
        guard let context = modelContext else { return [] }
        let descriptor = FetchDescriptor<WellnessEntry>(
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchEntries(from start: Date, to end: Date) -> [WellnessEntry] {
        guard let context = modelContext else { return [] }
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.date >= start && $0.date <= end },
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Private

    private func ensureEntry(for date: Date) -> WellnessEntry {
        guard let context = modelContext else { return WellnessEntry(date: date) }
        let key = WellnessEntry.keyFor(date)
        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.dateKey == key }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let newEntry = WellnessEntry(date: date)
        context.insert(newEntry)
        save()
        return newEntry
    }

    private func migrateStressDefaults() {
        let migrationKey = "stress_default_migrated_v1"
        guard !UserDefaults.standard.bool(forKey: migrationKey),
              let context = modelContext else { return }

        let descriptor = FetchDescriptor<WellnessEntry>(
            predicate: #Predicate { $0.mood == nil && $0.stressLevel == 1 }
        )
        if let entries = try? context.fetch(descriptor) {
            for entry in entries {
                entry.stressLevel = 0
            }
            save()
        }
        UserDefaults.standard.set(true, forKey: migrationKey)
    }

    private func ensureWelcomeMessage() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<ChatMessage>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        if count == 0 {
            let welcome = ChatMessage(
                content: "Hey there! I'm Nibi, your wellness companion.\n\nI'm here to help you stay on top of your daily well-being — hydration, movement, sleep, stress, and everything in between.\n\nHow are you feeling today?",
                isFromUser: false
            )
            context.insert(welcome)
            save()
        }
    }

    private func save() {
        try? modelContext?.save()
        dataVersion += 1
        syncWidgetData()
    }

    func syncWidgetData() {
        let e = todayEntry
        let data = WidgetData(
            wellnessScore: e.wellnessScore,
            scoreLabel: e.scoreLabel,
            waterGlasses: e.waterGlasses,
            waterGoal: WellnessEntry.waterGoal,
            sleepHours: e.sleepHours,
            movementMinutes: e.movementMinutes,
            stressLevel: e.stressLevel,
            moodEmoji: e.moodType?.label ?? "–",
            lastUpdated: Date()
        )
        WidgetData.save(data)
    }
}
