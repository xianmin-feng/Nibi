import SwiftUI

extension Notification.Name {
    static let replayOnboarding = Notification.Name("nibi_replay_onboarding")
}

struct ContentView: View {
    @Environment(AppearanceManager.self) private var appearance
    @State private var selectedTab = 0
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "nibi_onboarding_complete")

    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                mainTabView
                    .transition(.opacity)
            } else {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        hasCompletedOnboarding = true
                    }
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(appearance.resolvedColorScheme)
        .onAppear { appearance.applyAppearance() }
        .onReceive(NotificationCenter.default.publisher(for: .replayOnboarding)) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                hasCompletedOnboarding = false
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .toolbarBackground(.visible, for: .tabBar)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            ChatView()
                .toolbarBackground(.visible, for: .tabBar)
                .tabItem { Label("Chat", systemImage: "message.fill") }
                .tag(1)

            DailyCheckInView()
                .toolbarBackground(.visible, for: .tabBar)
                .tabItem { Label("Check-In", systemImage: "heart.fill") }
                .tag(2)

            MeditationView()
                .toolbarBackground(Color(hex: "1A1630"), for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarColorScheme(.dark, for: .tabBar)
                .tabItem { Label("Breathe", systemImage: "wind") }
                .tag(3)

            SettingsView()
                .toolbarBackground(.visible, for: .tabBar)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(4)
        }
        .tint(NibiTheme.primary)
    }
}

#Preview {
    ContentView()
        .environment(WellnessStore())
        .environment(AIService())
        .environment(HeartRateService())
        .environment(CustomCardStore())
        .environment(RoutineStore())
        .environment(AppearanceManager())
}
