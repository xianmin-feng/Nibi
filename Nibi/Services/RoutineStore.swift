import SwiftUI

enum Weekday: Int, Codable, CaseIterable, Identifiable, Comparable {
    case monday = 2, tuesday = 3, wednesday = 4, thursday = 5, friday = 6, saturday = 7, sunday = 1

    var id: Int { rawValue }

    var short: String {
        switch self {
        case .monday: "Mon"
        case .tuesday: "Tue"
        case .wednesday: "Wed"
        case .thursday: "Thu"
        case .friday: "Fri"
        case .saturday: "Sat"
        case .sunday: "Sun"
        }
    }

    var full: String {
        switch self {
        case .monday: "Monday"
        case .tuesday: "Tuesday"
        case .wednesday: "Wednesday"
        case .thursday: "Thursday"
        case .friday: "Friday"
        case .saturday: "Saturday"
        case .sunday: "Sunday"
        }
    }

    static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        let order: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
        return (order.firstIndex(of: lhs) ?? 0) < (order.firstIndex(of: rhs) ?? 0)
    }

    static func fromCalendar(_ weekday: Int) -> Weekday? {
        Weekday(rawValue: weekday)
    }
}

struct FitnessClass: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var location: String
    var day: Weekday
    var time: String
    var icon: String
    var colorHex: String

    var color: Color { Color(hex: colorHex) }

    static let presets: [(name: String, icon: String, colorHex: String)] = [
        ("BodyCombat", "figure.martial.arts", "FF5757"),
        ("BodyPump", "figure.strengthtraining.traditional", "FF8C61"),
        ("HIIT", "figure.highintensity.intervaltraining", "FFD166"),
        ("Yoga", "figure.yoga", "9F7AEA"),
        ("Pilates", "figure.pilates", "6DD5B8"),
        ("Cycling", "figure.indoor.cycle", "5BB8F5"),
        ("Running", "figure.run", "48BB78"),
        ("Walking", "figure.walk", "68D391"),
        ("Swimming", "figure.pool.swim", "4299E1"),
        ("Boxing", "figure.boxing", "FF9A8B"),
        ("Dance", "figure.dance", "E879F9"),
    ]
}

struct SupplementItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var icon: String
    var colorHex: String

    var color: Color { Color(hex: colorHex) }

    static let presets: [(name: String, icon: String, colorHex: String)] = [
        ("Vitamin D3", "sun.max.fill", "FFD166"),
        ("Melatonin", "moon.fill", "B4A5FF"),
        ("Probiotics", "leaf.fill", "48BB78"),
        ("Protein 30g", "fork.knife", "FF8C61"),
        ("Fiber", "carrot.fill", "ED8936"),
        ("Omega-3", "capsule.fill", "5BB8F5"),
        ("Multivitamin", "pills.fill", "6DD5B8"),
        ("Magnesium", "sparkles", "9F7AEA"),
        ("Creatine", "bolt.fill", "FF5757"),
        ("Collagen", "heart.fill", "FF9A8B"),
    ]
}

@Observable
class RoutineStore {
    var fitnessClasses: [FitnessClass] = []
    var supplements: [SupplementItem] = []
    var checkedSupplements: Set<UUID> = []

    private let classesKey = "nibi_fitness_classes"
    private let supplementsKey = "nibi_supplements"
    private let checkedKey = "nibi_checked_supplements"
    private let checkedDateKey = "nibi_checked_supplements_date"
    private let supplementSeedMigrationKey = "nibi_supplement_seed_migrated_v1"

    init() {
        load()
        resetCheckedIfNewDay()
    }

    var todayClasses: [FitnessClass] {
        let today = Calendar.current.component(.weekday, from: Date())
        return fitnessClasses
            .filter { $0.day.rawValue == today }
            .sorted { $0.time < $1.time }
    }

    var weekSchedule: [(Weekday, [FitnessClass])] {
        let grouped = Dictionary(grouping: fitnessClasses, by: \.day)
        return Weekday.allCases.sorted().compactMap { day in
            guard let classes = grouped[day], !classes.isEmpty else { return nil }
            return (day, classes.sorted { $0.time < $1.time })
        }
    }

    func isChecked(_ id: UUID) -> Bool {
        checkedSupplements.contains(id)
    }

    func toggleSupplement(_ id: UUID) {
        if checkedSupplements.contains(id) {
            checkedSupplements.remove(id)
        } else {
            checkedSupplements.insert(id)
        }
        saveChecked()
    }

    var supplementProgress: Double {
        guard !supplements.isEmpty else { return 0 }
        return Double(checkedSupplements.count) / Double(supplements.count)
    }

    func addClass(_ item: FitnessClass) {
        fitnessClasses.append(item)
        save()
    }

    func removeClass(_ id: UUID) {
        fitnessClasses.removeAll { $0.id == id }
        save()
    }

    func addSupplement(_ item: SupplementItem) {
        supplements.append(item)
        save()
    }

    func removeSupplement(_ id: UUID) {
        supplements.removeAll { $0.id == id }
        checkedSupplements.remove(id)
        save()
        saveChecked()
    }

    private func save() {
        saveClasses()
        saveSupplements()
    }

    private func saveClasses() {
        if let data = try? JSONEncoder().encode(fitnessClasses) {
            UserDefaults.standard.set(data, forKey: classesKey)
        }
    }

    private func saveSupplements() {
        if let data = try? JSONEncoder().encode(supplements) {
            UserDefaults.standard.set(data, forKey: supplementsKey)
        }
    }

    private func saveChecked() {
        let ids = checkedSupplements.map(\.uuidString)
        UserDefaults.standard.set(ids, forKey: checkedKey)
        UserDefaults.standard.set(dateStamp(), forKey: checkedDateKey)
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: classesKey),
           let decoded = try? JSONDecoder().decode([FitnessClass].self, from: data) {
            fitnessClasses = decoded
        } else {
            seedDefaults()
        }
        if let data = UserDefaults.standard.data(forKey: supplementsKey),
           let decoded = try? JSONDecoder().decode([SupplementItem].self, from: data) {
            supplements = decoded
        } else {
            seedSupplementDefaults()
        }
        // One-time migration: a previous bug saved an empty [] for supplements during
        // the class seed, preventing supplement defaults from ever loading. Re-seed
        // once for affected installs.
        if supplements.isEmpty && !UserDefaults.standard.bool(forKey: supplementSeedMigrationKey) {
            seedSupplementDefaults()
            UserDefaults.standard.set(true, forKey: supplementSeedMigrationKey)
        }
        if let ids = UserDefaults.standard.stringArray(forKey: checkedKey) {
            checkedSupplements = Set(ids.compactMap { UUID(uuidString: $0) })
        }
    }

    private let historyKey = "nibi_supplement_history"

    private func resetCheckedIfNewDay() {
        let saved = UserDefaults.standard.string(forKey: checkedDateKey) ?? ""
        let today = dateStamp()
        if saved != today {
            archiveSupplementHistory(date: saved)
            checkedSupplements.removeAll()
            saveChecked()
        }
    }

    private func archiveSupplementHistory(date: String) {
        guard !date.isEmpty, !checkedSupplements.isEmpty else { return }
        var history = loadSupplementHistory()
        let names = checkedSupplements.compactMap { id in
            supplements.first { $0.id == id }?.name
        }
        history[date] = names
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }

    func loadSupplementHistory() -> [String: [String]] {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) else { return [:] }
        return decoded
    }

    func supplementCompletionRate(days: Int = 7) -> Double {
        guard !supplements.isEmpty else { return 0 }
        let history = loadSupplementHistory()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let todayKey = dateStamp()
        var totalPossible = 0
        var totalTaken = 0
        for dayOffset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
            let key = Self.dateStampFormatter.string(from: date)
            totalPossible += supplements.count
            if key == todayKey {
                totalTaken += checkedSupplements.count
            } else {
                totalTaken += (history[key]?.count ?? 0)
            }
        }
        return totalPossible > 0 ? Double(totalTaken) / Double(totalPossible) : 0
    }

    private static let dateStampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private func dateStamp() -> String {
        Self.dateStampFormatter.string(from: Date())
    }

    private func seedDefaults() {
        fitnessClasses = [
            FitnessClass(name: "BodyCombat", location: "Les Mills", day: .monday, time: "7:00 PM", icon: "figure.martial.arts", colorHex: "FF5757"),
            FitnessClass(name: "BodyPump", location: "Les Mills", day: .wednesday, time: "6:30 PM", icon: "figure.strengthtraining.traditional", colorHex: "FF8C61"),
            FitnessClass(name: "HIIT", location: "Barry's Bootcamp", day: .saturday, time: "9:00 AM", icon: "figure.highintensity.intervaltraining", colorHex: "FFD166"),
            FitnessClass(name: "Yoga", location: "Six Yoga", day: .sunday, time: "10:00 AM", icon: "figure.yoga", colorHex: "9F7AEA"),
        ]
        saveClasses()
    }

    private func seedSupplementDefaults() {
        supplements = [
            SupplementItem(name: "Vitamin D3", icon: "sun.max.fill", colorHex: "FFD166"),
            SupplementItem(name: "Melatonin", icon: "moon.fill", colorHex: "B4A5FF"),
            SupplementItem(name: "Probiotics", icon: "leaf.fill", colorHex: "48BB78"),
            SupplementItem(name: "Protein 30g", icon: "fork.knife", colorHex: "FF8C61"),
            SupplementItem(name: "Fiber", icon: "carrot.fill", colorHex: "ED8936"),
            SupplementItem(name: "Healthy Fats", icon: "drop.fill", colorHex: "5BB8F5"),
        ]
        saveSupplements()
    }
}
