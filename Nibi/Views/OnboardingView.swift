import SwiftUI

struct OnboardingView: View {
    @Environment(WellnessStore.self) private var store
    @State private var page = 0
    @State private var userName = ""
    @State private var waterGoal = 8
    @State private var sleepGoal = 8.0
    @State private var checkInHour = 9
    @State private var checkInMinute = 0
    @State private var eyeOffset: CGFloat = 0

    var onComplete: () -> Void

    private let totalPages = 5

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    welcomePage.tag(0)
                    meetNibiPage.tag(1)
                    goalsPage.tag(2)
                    checkInTimePage.tag(3)
                    readyPage.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: page)

                pageIndicatorAndButton
                    .padding(.bottom, 48)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: backgroundColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .animation(.easeInOut(duration: 0.6), value: page)
    }

    private var backgroundColors: [Color] {
        switch page {
        case 0: return [Color(hex: "FAF8FF"), Color(hex: "EDE9FE")]
        case 1: return [Color(hex: "EDE9FE"), Color(hex: "DDD6FE")]
        case 2: return [Color(hex: "F0F9FF"), Color(hex: "E0F2FE")]
        case 3: return [Color(hex: "FFF7ED"), Color(hex: "FFEDD5")]
        case 4: return [Color(hex: "ECFDF5"), Color(hex: "D1FAE5")]
        default: return [Color(hex: "FAF8FF"), Color(hex: "EDE9FE")]
        }
    }

    // MARK: - Page 1: Welcome

    private var welcomePage: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(NibiTheme.primary.opacity(0.1))
                    .frame(width: 180, height: 180)
                Circle()
                    .fill(NibiTheme.primary.opacity(0.06))
                    .frame(width: 240, height: 240)
                NibiAvatarView(size: 120, mood: .great)
            }

            VStack(spacing: 12) {
                Text("Welcome to Nibi")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("Your daily wellness companion\nthat genuinely cares about you")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Page 2: Meet Nibi

    private var meetNibiPage: some View {
        VStack(spacing: 28) {
            Spacer()

            NibiAvatarView(size: 80, mood: .good)

            VStack(spacing: 12) {
                Text("Meet Nibi")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("Nibi means \"you\" in Japanese — because\nthis app is all about you.")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            VStack(alignment: .leading, spacing: 16) {
                featureRow(icon: "heart.fill", color: NibiTheme.heartRate, title: "Emotionally Aware", desc: "Nibi understands how you feel and responds with empathy")
                featureRow(icon: "bell.fill", color: NibiTheme.movement, title: "Gentle Nudges", desc: "Reminders to hydrate, move, and take breaks")
                featureRow(icon: "chart.bar.fill", color: NibiTheme.primary, title: "Track Progress", desc: "See your wellness journey with daily scores")
                featureRow(icon: "wind", color: NibiTheme.meditation, title: "Guided Breathing", desc: "Meditation and breathing exercises built in")
            }
            .padding(20)
            .background(.white.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
            .padding(.horizontal, 8)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func featureRow(icon: String, color: Color, title: String, desc: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Text(desc)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
            }
        }
    }

    // MARK: - Page 3: Goals

    private var goalsPage: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "target")
                .font(.system(size: 48))
                .foregroundStyle(NibiTheme.hydration)

            VStack(spacing: 12) {
                Text("Set Your Goals")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("We'll help you stay on track.\nYou can always change these later.")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            VStack(spacing: 20) {
                goalSlider(
                    icon: "drop.fill",
                    color: NibiTheme.hydration,
                    label: "Daily Water",
                    value: "\(waterGoal) glasses",
                    binding: Binding(
                        get: { Double(waterGoal) },
                        set: { waterGoal = Int($0) }
                    ),
                    range: 4...15,
                    step: 1
                )

                goalSlider(
                    icon: "moon.fill",
                    color: NibiTheme.sleep,
                    label: "Sleep Target",
                    value: String(format: "%.0fh", sleepGoal),
                    binding: $sleepGoal,
                    range: 5...10,
                    step: 0.5
                )
            }
            .padding(20)
            .background(.white.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func goalSlider(icon: String, color: Color, label: String, value: String, binding: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Spacer()
                Text(value)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(color)
            }
            Slider(value: binding, in: range, step: step)
                .tint(color)
        }
    }

    // MARK: - Page 4: Check-In Time

    private var checkInTimePage: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 48))
                .foregroundStyle(NibiTheme.movement)

            VStack(spacing: 12) {
                Text("Check-In Reminder")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("When should Nibi remind you\nto check in each day?")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            VStack(spacing: 16) {
                timePreset("Morning", time: "9:00 AM", hour: 9, minute: 0, icon: "sunrise.fill", color: .orange)
                timePreset("Afternoon", time: "12:00 PM", hour: 12, minute: 0, icon: "sun.max.fill", color: NibiTheme.moodColor)
                timePreset("Evening", time: "8:00 PM", hour: 20, minute: 0, icon: "moon.stars.fill", color: NibiTheme.sleep)
            }
            .padding(20)
            .background(.white.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func timePreset(_ label: String, time: String, hour: Int, minute: Int, icon: String, color: Color) -> some View {
        let isSelected = checkInHour == hour && checkInMinute == minute
        return Button {
            withAnimation(.spring(duration: 0.25)) {
                checkInHour = hour
                checkInMinute = minute
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? .white : color)
                    .frame(width: 40, height: 40)
                    .background(isSelected ? color : color.opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(isSelected ? NibiTheme.textPrimary : NibiTheme.textSecondary)
                    Text(time)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(color)
                        .font(.title3)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Page 5: Ready

    private var readyPage: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(NibiTheme.accent.opacity(0.15))
                    .frame(width: 180, height: 180)
                NibiAvatarView(size: 100, mood: .great)
            }

            VStack(spacing: 12) {
                Text("You're All Set!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("Nibi is ready to support your\nwellness journey. Let's begin!")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            VStack(alignment: .leading, spacing: 10) {
                summaryItem(icon: "drop.fill", color: NibiTheme.hydration, text: "\(waterGoal) glasses of water daily")
                summaryItem(icon: "moon.fill", color: NibiTheme.sleep, text: String(format: "%.0fh sleep target", sleepGoal))
                summaryItem(icon: "bell.fill", color: NibiTheme.movement, text: "\(formattedCheckInTime) check-in reminder")
            }
            .padding(20)
            .background(.white.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private func summaryItem(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)
        }
    }

    private var formattedCheckInTime: String {
        let h = checkInHour % 12 == 0 ? 12 : checkInHour % 12
        let ampm = checkInHour < 12 ? "AM" : "PM"
        if checkInMinute == 0 {
            return "\(h):00 \(ampm)"
        }
        return String(format: "%d:%02d %@", h, checkInMinute, ampm)
    }

    // MARK: - Bottom Controls

    private var pageIndicatorAndButton: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(0..<totalPages, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? NibiTheme.primary : NibiTheme.primary.opacity(0.2))
                        .frame(width: i == page ? 24 : 8, height: 8)
                        .animation(.spring(duration: 0.3), value: page)
                }
            }

            Button {
                if page < totalPages - 1 {
                    withAnimation { page += 1 }
                } else {
                    finishOnboarding()
                }
            } label: {
                Text(page < totalPages - 1 ? "Continue" : "Let's Go!")
                    .font(.system(.body, design: .rounded).bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(NibiTheme.nibiGradient)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 32)

            if page > 0 && page < totalPages - 1 {
                Button {
                    withAnimation { page -= 1 }
                } label: {
                    Text("Back")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Save & Complete

    private func finishOnboarding() {
        let defaults = UserDefaults.standard
        defaults.set(waterGoal, forKey: "nibi_goal_water")
        defaults.set(sleepGoal, forKey: "nibi_goal_sleep")
        defaults.set(checkInHour, forKey: "nibi_checkin_hour")
        defaults.set(checkInMinute, forKey: "nibi_checkin_minute")
        defaults.set(true, forKey: "nibi_onboarding_complete")

        NudgeManager.shared.requestPermissionAndSchedule()

        withAnimation(.easeInOut(duration: 0.4)) {
            onComplete()
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
        .environment(WellnessStore())
}
