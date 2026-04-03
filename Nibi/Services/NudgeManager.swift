import Foundation
import UserNotifications

final class NudgeManager {

    static let shared = NudgeManager()

    // Hours when break reminders fire (every 2 hours during waking time)
    private let breakHours = [9, 11, 13, 15, 17, 19]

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

                if checkInEnabled {
                    self.scheduleMorningCheckIn()
                }
                if hydrationEnabled {
                    self.scheduleHydrationReminders()
                }
                if movementEnabled {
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

    // MARK: - Private

    private func scheduleMorningCheckIn() {
        let content = UNMutableNotificationContent()
        content.title = "Good morning!"
        content.body = "Nibi here — ready for a quick check-in? How are you feeling today?"
        content.sound = .default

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

        for (index, hour) in breakHours.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "Hydration Nudge"
            content.body = messages[index]
            content.sound = .default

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

        for (index, hour) in breakHours.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "Stand Up & Move"
            content.body = messages[index]
            content.sound = .default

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

        for (index, hour) in breakHours.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "5-Minute Break"
            content.body = messages[index]
            content.sound = .default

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

        var dateComponents = DateComponents()
        dateComponents.hour = 21
        dateComponents.minute = 30

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "nibi.evening", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
