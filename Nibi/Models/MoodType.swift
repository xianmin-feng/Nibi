import SwiftUI

enum MoodType: String, Codable, CaseIterable, Identifiable {
    case great, good, okay, low, rough

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .great: "😊"
        case .good: "🙂"
        case .okay: "😐"
        case .low: "😔"
        case .rough: "😢"
        }
    }

    var label: String {
        switch self {
        case .great: "Great"
        case .good: "Good"
        case .okay: "Okay"
        case .low: "Low"
        case .rough: "Rough"
        }
    }

    var color: Color {
        switch self {
        case .great: Color(hex: "6DD5B8")
        case .good: Color(hex: "A8E6CF")
        case .okay: Color(hex: "FFD166")
        case .low: Color(hex: "FF9A8B")
        case .rough: Color(hex: "EF6461")
        }
    }

    var encouragement: String {
        switch self {
        case .great: "Wonderful! Let's keep this energy going."
        case .good: "Nice! A solid day ahead."
        case .okay: "That's perfectly fine. Let's make the most of today."
        case .low: "I'm here with you. Small steps count."
        case .rough: "I hear you. Let's take it one moment at a time."
        }
    }

    var numericValue: Double {
        switch self {
        case .great: 5
        case .good: 4
        case .okay: 3
        case .low: 2
        case .rough: 1
        }
    }
}
