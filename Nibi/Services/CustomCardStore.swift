import SwiftUI

struct CustomWellnessCard: Codable, Identifiable, Hashable {
    let id: UUID
    var title: String
    var unit: String
    var goal: Int
    var iconName: String
    var colorHex: String
    var step: Int

    var color: Color { Color(hex: colorHex) }

    static let catalog: [CustomWellnessCard] = [
        CustomWellnessCard(id: UUID(), title: "Caffeine", unit: "cups", goal: 3, iconName: "flame.fill", colorHex: "D4A04A", step: 1),
        CustomWellnessCard(id: UUID(), title: "Screen Time", unit: "hours", goal: 2, iconName: "moon.fill", colorHex: "6366F1", step: 1),
        CustomWellnessCard(id: UUID(), title: "Steps", unit: "steps", goal: 10000, iconName: "figure.walk", colorHex: "34D399", step: 1000),
        CustomWellnessCard(id: UUID(), title: "Meditation", unit: "min", goal: 10, iconName: "brain.head.profile", colorHex: "A78BFA", step: 5),
        CustomWellnessCard(id: UUID(), title: "Reading", unit: "min", goal: 20, iconName: "moon.fill", colorHex: "14B8A6", step: 5),
        CustomWellnessCard(id: UUID(), title: "Stretching", unit: "min", goal: 15, iconName: "figure.walk", colorHex: "FB923C", step: 5),
        CustomWellnessCard(id: UUID(), title: "Journaling", unit: "entries", goal: 1, iconName: "heart.fill", colorHex: "EC4899", step: 1),
        CustomWellnessCard(id: UUID(), title: "Gratitude", unit: "entries", goal: 3, iconName: "heart.fill", colorHex: "F472B6", step: 1),
    ]

    static let availableIcons = ["drop.fill", "moon.fill", "heart.fill", "brain.head.profile", "figure.walk", "fork.knife", "flame.fill"]

    static let availableColors: [(name: String, hex: String)] = [
        ("Blue", "5BB8F5"),
        ("Orange", "FF8C61"),
        ("Green", "6DD5B8"),
        ("Purple", "B4A5FF"),
        ("Pink", "EC4899"),
        ("Amber", "D4A04A"),
        ("Teal", "14B8A6"),
        ("Red", "FF5757"),
    ]
}

@Observable
final class CustomCardStore {
    private(set) var cards: [CustomWellnessCard] = []
    private var dailyValues: [String: [String: Int]] = [:]
    var dataVersion = 0

    init() {
        loadCards()
        loadDailyValues()
    }

    // MARK: - Card Management

    func addCard(_ card: CustomWellnessCard) {
        cards.append(card)
        saveCards()
        dataVersion += 1
    }

    func removeCard(id: UUID) {
        cards.removeAll { $0.id == id }
        dailyValues.removeValue(forKey: id.uuidString)
        saveCards()
        saveDailyValues()
        dataVersion += 1
    }

    func hasCard(titled title: String) -> Bool {
        cards.contains { $0.title.lowercased() == title.lowercased() }
    }

    func updateCard(id: UUID, title: String? = nil, unit: String? = nil, goal: Int? = nil, iconName: String? = nil, colorHex: String? = nil, step: Int? = nil) {
        guard let index = cards.firstIndex(where: { $0.id == id }) else { return }
        if let title { cards[index].title = title }
        if let unit { cards[index].unit = unit }
        if let goal { cards[index].goal = goal }
        if let iconName { cards[index].iconName = iconName }
        if let colorHex { cards[index].colorHex = colorHex }
        if let step { cards[index].step = step }
        saveCards()
        dataVersion += 1
    }

    // MARK: - Value Logging

    func value(for cardID: UUID, on date: Date) -> Int {
        let key = WellnessEntry.keyFor(date)
        return dailyValues[cardID.uuidString]?[key] ?? 0
    }

    func logValue(cardID: UUID, date: Date, delta: Int) {
        let key = WellnessEntry.keyFor(date)
        let idStr = cardID.uuidString
        if dailyValues[idStr] == nil { dailyValues[idStr] = [:] }
        let current = dailyValues[idStr]?[key] ?? 0
        dailyValues[idStr]?[key] = max(0, current + delta)
        saveDailyValues()
        dataVersion += 1
    }

    func progress(for card: CustomWellnessCard, on date: Date) -> Double {
        guard card.goal > 0 else { return 0 }
        let val = value(for: card.id, on: date)
        return Double(val) / Double(card.goal)
    }

    // MARK: - Export Support

    func allValues(for date: Date) -> [(title: String, value: Int, goal: Int, unit: String)] {
        cards.map { card in
            let val = value(for: card.id, on: date)
            return (title: card.title, value: val, goal: card.goal, unit: card.unit)
        }
    }

    // MARK: - Persistence

    private static let cardsKey = "nibi_custom_cards"
    private static let valuesKey = "nibi_custom_values"

    private func saveCards() {
        if let data = try? JSONEncoder().encode(cards) {
            UserDefaults.standard.set(data, forKey: Self.cardsKey)
        }
    }

    private func loadCards() {
        guard let data = UserDefaults.standard.data(forKey: Self.cardsKey),
              let decoded = try? JSONDecoder().decode([CustomWellnessCard].self, from: data) else { return }
        cards = decoded
    }

    private func saveDailyValues() {
        if let data = try? JSONEncoder().encode(dailyValues) {
            UserDefaults.standard.set(data, forKey: Self.valuesKey)
        }
    }

    private func loadDailyValues() {
        guard let data = UserDefaults.standard.data(forKey: Self.valuesKey),
              let decoded = try? JSONDecoder().decode([String: [String: Int]].self, from: data) else { return }
        dailyValues = decoded
    }
}
