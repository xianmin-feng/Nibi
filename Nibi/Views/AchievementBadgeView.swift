import SwiftUI

struct AchievementBadge: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
    let isEarned: Bool

    static func all(streak: Int, entry: WellnessEntry, store: WellnessStore) -> [AchievementBadge] {
        let score = entry.wellnessScore
        let totalWater = store.totalWaterAllTime()

        return [
            AchievementBadge(
                id: "first_checkin", title: "First Step",
                description: "Complete your first check-in",
                icon: "star.fill", color: NibiTheme.moodColor,
                isEarned: store.hasCheckedIn(for: Date())
            ),
            AchievementBadge(
                id: "streak_3", title: "3-Day Streak",
                description: "Check in 3 days in a row",
                icon: "flame.fill", color: .orange,
                isEarned: streak >= 3
            ),
            AchievementBadge(
                id: "streak_7", title: "Week Warrior",
                description: "7-day check-in streak",
                icon: "flame.fill", color: Color(hex: "FF5757"),
                isEarned: streak >= 7
            ),
            AchievementBadge(
                id: "streak_14", title: "Fortnight Focus",
                description: "14-day check-in streak",
                icon: "flame.fill", color: Color(hex: "E879F9"),
                isEarned: streak >= 14
            ),
            AchievementBadge(
                id: "streak_30", title: "Monthly Master",
                description: "30-day check-in streak",
                icon: "crown.fill", color: NibiTheme.primary,
                isEarned: streak >= 30
            ),
            AchievementBadge(
                id: "hydration_8", title: "Hydrated",
                description: "Drink 8 glasses in a day",
                icon: "drop.fill", color: NibiTheme.hydration,
                isEarned: entry.waterGlasses >= 8
            ),
            AchievementBadge(
                id: "hydration_100", title: "Water Century",
                description: "Drink 100 total glasses",
                icon: "drop.circle.fill", color: NibiTheme.hydration,
                isEarned: totalWater >= 100
            ),
            AchievementBadge(
                id: "sleep_8", title: "Well Rested",
                description: "Log 8+ hours of sleep",
                icon: "moon.fill", color: NibiTheme.sleep,
                isEarned: entry.sleepHours >= 8
            ),
            AchievementBadge(
                id: "move_60", title: "Active Hour",
                description: "Log 60+ minutes of movement",
                icon: "figure.walk", color: NibiTheme.movement,
                isEarned: entry.movementMinutes >= 60
            ),
            AchievementBadge(
                id: "zen_master", title: "Zen Master",
                description: "Log meditation in a day",
                icon: "wind", color: NibiTheme.meditation,
                isEarned: entry.meditationMinutes > 0
            ),
            AchievementBadge(
                id: "low_stress", title: "Cool & Calm",
                description: "Stress level 3 or below",
                icon: "leaf.fill", color: NibiTheme.accent,
                isEarned: entry.stressLevel <= 3 && entry.stressLevel > 0
            ),
            AchievementBadge(
                id: "score_80", title: "High Score",
                description: "Reach a wellness score of 80+",
                icon: "trophy.fill", color: NibiTheme.moodColor,
                isEarned: score >= 80
            ),
            AchievementBadge(
                id: "score_100", title: "Perfect Day",
                description: "Reach a wellness score of 100",
                icon: "sparkles", color: NibiTheme.primary,
                isEarned: score >= 100
            ),
            AchievementBadge(
                id: "meals_3", title: "Well Fed",
                description: "Log 3 meals in a day",
                icon: "fork.knife", color: NibiTheme.nutrition,
                isEarned: entry.mealsLogged >= 3
            ),
        ]
    }

    static func earned(streak: Int, entry: WellnessEntry, store: WellnessStore) -> [AchievementBadge] {
        all(streak: streak, entry: entry, store: store).filter(\.isEarned)
    }
}

struct AllBadgesView: View {
    let streak: Int
    let entry: WellnessEntry
    let store: WellnessStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                let badges = AchievementBadge.all(streak: streak, entry: entry, store: store)
                let earnedCount = badges.filter(\.isEarned).count

                VStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("\(earnedCount) / \(badges.count)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(NibiTheme.primary)
                        Text("Badges Earned")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(.top, 8)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(badges) { badge in
                            badgeCard(badge)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 32)
            }
            .background(NibiTheme.background)
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded).bold())
                }
            }
        }
    }

    private func badgeCard(_ badge: AchievementBadge) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(badge.isEarned ? badge.color.opacity(0.15) : Color.gray.opacity(0.08))
                    .frame(width: 56, height: 56)
                Image(systemName: badge.icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(badge.isEarned ? badge.color : Color.gray.opacity(0.35))
            }

            VStack(spacing: 2) {
                Text(badge.title)
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(badge.isEarned ? NibiTheme.textPrimary : NibiTheme.textSecondary)
                Text(badge.description)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(badge.isEarned ? badge.color.opacity(0.04) : Color.gray.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        .opacity(badge.isEarned ? 1.0 : 0.6)
    }
}
