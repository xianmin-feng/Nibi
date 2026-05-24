import SwiftUI
import SwiftData
import UIKit
import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Record delivery for engagement tracking
        let id = notification.request.identifier
        if let category = NudgeCategory(fromIdentifier: id) {
            NudgeManager.shared.recordDelivery(for: category)
        }
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // User tapped the notification — record engagement
        let id = response.notification.request.identifier
        if let category = NudgeCategory(fromIdentifier: id) {
            NudgeManager.shared.recordEngagement(for: category)
        }
        completionHandler()
    }
}

@main
struct NibiApp: App {
    @State private var wellnessStore = WellnessStore()
    @State private var aiService = AIService()
    @State private var heartRateService = HeartRateService()
    @State private var customCardStore = CustomCardStore()
    @State private var routineStore = RoutineStore()
    @State private var appearanceManager = AppearanceManager()

    private let notificationDelegate = NotificationDelegate()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WellnessEntry.self,
            ChatMessage.self
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(wellnessStore)
                .environment(aiService)
                .environment(heartRateService)
                .environment(customCardStore)
                .environment(routineStore)
                .environment(appearanceManager)
                .onAppear {
                    UNUserNotificationCenter.current().delegate = notificationDelegate
                    wellnessStore.configure(context: sharedModelContainer.mainContext)
                    configureAppearance()
                    NudgeManager.shared.requestPermissionAndSchedule()
                    Task {
                        await heartRateService.requestAuthorization()
                        heartRateService.startObserving()
                        heartRateService.syncToStore(wellnessStore)
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    // Reschedule nudges on foreground so goal-met checks are fresh
                    NudgeManager.shared.scheduleAllNudges()
                    // Refresh HealthKit data and sync to wellness store
                    Task {
                        await heartRateService.refreshAll()
                        heartRateService.syncToStore(wellnessStore)
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }

    private func configureAppearance() {
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
    }
}
