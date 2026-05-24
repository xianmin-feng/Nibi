import Foundation
import UserNotifications

final class NudgeManager {

    static let shared = NudgeManager()

    // Hours when break reminders fire (every 2 hours during waking time)
    private let breakHours = [9, 11, 13, 15, 17, 19]

    // MARK: - Engagement Tracking

    private let engagementKey = "nibi_nudge_engagement"

    /// Record that the user engaged with the app after a nudge category was delivered.
    /// Call this from the notification delegate or when the app becomes active.
    func recordEngagement(for category: NudgeCategory) {
        var history = loadEngagement()
        var entries = history[category.rawValue] ?? []
        entries.append(NudgeEvent(date: Date(), engaged: true))
        // Keep last 30 events per category
        if entries.count > 30 { entries = Array(entries.suffix(30)) }
        history[category.rawValue] = entries
        saveEngagement(history)
    }

    /// Record that a nudge was delivered (called when scheduling fires).
    func recordDelivery(for category: NudgeCategory) {
        var history = loadEngagement()
        var entries = history[category.rawValue] ?? []
        entries.append(NudgeEvent(date: Date(), engaged: false))
        if entries.count > 30 { entries = Array(entries.suffix(30)) }
        history[category.rawValue] = entries
        saveEngagement(history)
    }

    /// Engagement rate for a category over the last N events (0.0–1.0).
    /// Returns 1.0 if no history (give benefit of the doubt to new users).
    func engagementRate(for category: NudgeCategory, last n: Int = 14) -> Double {
        let history = loadEngagement()
        guard let entries = history[category.rawValue], !entries.isEmpty else { return 1.0 }
        let recent = entries.suffix(n)
        let engaged = recent.filter(\.engaged).count
        return Double(engaged) / Double(recent.count)
    }

    // MARK: - Today's Progress Check

    /// Returns which nudge categories should be skipped because the user already met their goal today.
    func categoriesWithGoalsMet() -> Set<NudgeCategory> {
        var met = Set<NudgeCategory>()
        let defaults = UserDefaults(suiteName: "group.com.nibi.app") ?? .standard

        // Read widget data which is synced from WellnessStore on every save
        if let data = defaults.data(forKey: "nibi_widget_data"),
           let widget = try? JSONDecoder().decode(WidgetData.self, from: data) {
            if widget.waterGlasses >= widget.waterGoal {
                met.insert(.hydration)
            }
        }

        return met
    }

    /// Determines which hours to schedule for a category based on engagement.
    /// Low engagement (<25%) → schedule only 2 nudges/day instead of 6.
    /// Medium engagement (25-60%) → schedule 4 nudges/day.
    /// High engagement (>60%) → schedule all 6.
    func activeHours(for category: NudgeCategory) -> [Int] {
        let rate = engagementRate(for: category)
        if rate < 0.25 {
            // Low engagement: only midday nudges
            return [11, 15]
        } else if rate < 0.6 {
            // Medium: skip early and late
            return [9, 13, 15, 17]
        } else {
            return breakHours
        }
    }

    // MARK: - Public API

    func requestPermissionAndSchedule(
        checkInEnabled: Bool = true,
        hydrationEnabled: Bool = true,
        movementEnabled: Bool = true,
        breakEnabled: Bool = true,
        eveningEnabled: Bool = true
    ) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            DispatchQueue.main.async {
                self.scheduleAllNudges(
                    checkInEnabled: checkInEnabled,
                    hydrationEnabled: hydrationEnabled,
                    movementEnabled: movementEnabled,
                    breakEnabled: breakEnabled,
                    eveningEnabled: eveningEnabled
                )
            }
        }
    }

    func scheduleAllNudges(
        checkInEnabled: Bool = true,
        hydrationEnabled: Bool = true,
        movementEnabled: Bool = true,
        breakEnabled: Bool = true,
        eveningEnabled: Bool = true
    ) {
        let center = UNUserNotificationCenter.current()

        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else {
                #if DEBUG
                print("[NudgeManager] Not authorized — skipping schedule")
                #endif
                return
            }

            DispatchQueue.main.async {
                center.removeAllPendingNotificationRequests()

                let goalsMet = self.categoriesWithGoalsMet()

                if checkInEnabled {
                    self.scheduleMorningCheckIn()
                }
                if hydrationEnabled && !goalsMet.contains(.hydration) {
                    self.scheduleHydrationReminders()
                }
                if movementEnabled && !goalsMet.contains(.movement) {
                    self.scheduleMovementReminders()
                }
                if breakEnabled {
                    self.scheduleBreakReminders()
                }
                if eveningEnabled {
                    self.scheduleEveningWindDown()
                }

                #if DEBUG
                center.getPendingNotificationRequests { requests in
                    print("[NudgeManager] Scheduled \(requests.count) notifications")
                    for r in requests {
                        print("  - \(r.identifier): \(r.content.title)")
                    }
                }
                #endif
            }
        }
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }

    func sendTestReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Hydration Nudge"
        content.body = "Time for a glass of water! Your body will thank you."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let request = UNNotificationRequest(identifier: "nibi.test.\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Private Scheduling

    private func scheduleMorningCheckIn() {
        let content = UNMutableNotificationContent()
        content.title = "Good morning!"
        content.body = "Nibi here — ready for a quick check-in? How are you feeling today?"
        content.sound = .default
        content.categoryIdentifier = NudgeCategory.checkIn.rawValue

        let savedHour = UserDefaults.standard.integer(forKey: "nibi_checkin_hour")
        let savedMinute = UserDefaults.standard.integer(forKey: "nibi_checkin_minute")
        var dateComponents = DateComponents()
        dateComponents.hour = savedHour > 0 ? savedHour : 9
        dateComponents.minute = savedMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "nibi.morning", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func scheduleHydrationReminders() {
        let messages = [
            "Time for a glass of water! Your body will thank you.",
            "Hydration check -- have you had water recently?",
            "Quick reminder: a glass of water goes a long way.",
            "Hey, don't forget to drink some water! Stay refreshed.",
            "Two hours since your last nudge -- time for another sip.",
            "Staying hydrated keeps your mind sharp. Grab some water!"
        ]

        let hours = activeHours(for: .hydration)
        for hour in hours {
            let index = breakHours.firstIndex(of: hour) ?? 0
            let content = UNMutableNotificationContent()
            content.title = "Hydration Nudge"
            content.body = messages[index % messages.count]
            content.sound = .default
            content.categoryIdentifier = NudgeCategory.hydration.rawValue

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "nibi.water.\(hour)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func scheduleMovementReminders() {
        let messages = [
            "Stand up and stretch! Your body has been still for a while.",
            "Time to move -- even a quick walk around the room helps.",
            "You've been sitting for a while. Stand up, stretch, breathe.",
            "Movement break! A short walk can boost your energy and focus.",
            "Hey, stand up and give your legs a stretch. You'll feel better.",
            "Sitting too long isn't great for you. Time for a quick move!"
        ]

        let hours = activeHours(for: .movement)
        for hour in hours {
            let index = breakHours.firstIndex(of: hour) ?? 0
            let content = UNMutableNotificationContent()
            content.title = "Stand Up & Move"
            content.body = messages[index % messages.count]
            content.sound = .default
            content.categoryIdentifier = NudgeCategory.movement.rawValue

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 30

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "nibi.movement.\(hour)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func scheduleBreakReminders() {
        let messages = [
            "You've been going for a while. Take a 5-minute break -- step away, breathe, reset.",
            "Break time! Close your eyes for a moment, stretch, and give yourself 5 minutes.",
            "Hey, it's been 2 hours. A short 5-minute break will help you stay fresh.",
            "Nibi says: take 5. Step away from the screen, look at something far away, and breathe.",
            "Quick 5-minute reset! Stretch your neck, roll your shoulders, and relax your jaw.",
            "Two hours in -- you've earned a break. Just 5 minutes can make a big difference."
        ]

        let hours = activeHours(for: .breaks)
        for hour in hours {
            let index = breakHours.firstIndex(of: hour) ?? 0
            let content = UNMutableNotificationContent()
            content.title = "5-Minute Break"
            content.body = messages[index % messages.count]
            content.sound = .default
            content.categoryIdentifier = NudgeCategory.breaks.rawValue

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 15

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "nibi.break.\(hour)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func scheduleEveningWindDown() {
        let content = UNMutableNotificationContent()
        content.title = "Wind-down time"
        content.body = "Nice work today. Consider putting screens away soon -- restful sleep starts now."
        content.sound = .default
        content.categoryIdentifier = NudgeCategory.evening.rawValue

        var dateComponents = DateComponents()
        dateComponents.hour = 21
        dateComponents.minute = 30

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "nibi.evening", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Engagement Persistence

    private func loadEngagement() -> [String: [NudgeEvent]] {
        guard let data = UserDefaults.standard.data(forKey: engagementKey),
              let history = try? JSONDecoder().decode([String: [NudgeEvent]].self, from: data) else {
            return [:]
        }
        return history
    }

    private func saveEngagement(_ history: [String: [NudgeEvent]]) {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: engagementKey)
        }
    }
}

// MARK: - Supporting Types

enum NudgeCategory: String, CaseIterable {
    case checkIn = "nibi.checkin"
    case hydration = "nibi.hydration"
    case movement = "nibi.movement"
    case breaks = "nibi.breaks"
    case evening = "nibi.evening"

    init?(fromIdentifier id: String) {
        switch id {
        case _ where id.contains("morning"), NudgeCategory.checkIn.rawValue:
            self = .checkIn
        case _ where id.contains("water"), NudgeCategory.hydration.rawValue:
            self = .hydration
        case _ where id.contains("movement"), NudgeCategory.movement.rawValue:
            self = .movement
        case _ where id.contains("break"), NudgeCategory.breaks.rawValue:
            self = .breaks
        case _ where id.contains("evening"), NudgeCategory.evening.rawValue:
            self = .evening
        default:
            return nil
        }
    }
}

struct NudgeEvent: Codable {
    let date: Date
    let engaged: Bool
}
