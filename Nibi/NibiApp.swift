import SwiftUI
import SwiftData
import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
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
