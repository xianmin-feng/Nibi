import SwiftUI

// MARK: - Wellness Resources

struct WellnessResource: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let badge: String
    let icon: String
    let color: Color
    let url: URL

    static let featured: [WellnessResource] = [
        WellnessResource(
            title: "The 30-30-3 Rule",
            subtitle: "30g protein, 30g fiber, 3 servings of probiotics daily for gut health and energy.",
            badge: "NUTRITION",
            icon: "leaf.fill",
            color: Color(hex: "6DD5B8"),
            url: URL(string: "https://www.healthline.com/nutrition/high-fiber-diet-plan")!
        ),
        WellnessResource(
            title: "Huberman Lab: Sleep Toolkit",
            subtitle: "Science-backed protocols for optimizing sleep quality and morning energy.",
            badge: "PODCAST",
            icon: "headphones",
            color: Color(hex: "7C9EF7"),
            url: URL(string: "https://www.hubermanlab.com/newsletter/toolkit-for-sleep")!
        ),
        WellnessResource(
            title: "The Glucose Goddess Method",
            subtitle: "Simple food hacks to steady blood sugar — more energy, fewer cravings.",
            badge: "ARTICLE",
            icon: "chart.line.uptrend.xyaxis",
            color: Color(hex: "FFB347"),
            url: URL(string: "https://www.glucosegoddess.com/the-method")!
        ),
        WellnessResource(
            title: "4-7-8 Breathing Explained",
            subtitle: "Why the breathing technique in Nibi's Breathe tab works for anxiety and sleep.",
            badge: "GUIDE",
            icon: "wind",
            color: Color(hex: "A78BFA"),
            url: URL(string: "https://www.healthline.com/health/4-7-8-breathing")!
        ),
        WellnessResource(
            title: "Feel Better, Live More",
            subtitle: "Dr. Rangan Chatterjee's podcast on the four pillars: relax, eat, move, sleep.",
            badge: "PODCAST",
            icon: "headphones",
            color: Color(hex: "F472B6"),
            url: URL(string: "https://drchatterjee.com/podcast/")!
        ),
        WellnessResource(
            title: "10-Minute Morning Stretch",
            subtitle: "A quick daily routine to wake up your body and reduce stiffness.",
            badge: "VIDEO",
            icon: "figure.cooldown",
            color: Color(hex: "FB923C"),
            url: URL(string: "https://www.youtube.com/watch?v=4pKly2JojMw")!
        ),
        WellnessResource(
            title: "Why You Need Probiotics",
            subtitle: "How fermented foods and good bacteria support digestion, mood, and immunity.",
            badge: "NUTRITION",
            icon: "leaf.fill",
            color: Color(hex: "6DD5B8"),
            url: URL(string: "https://www.healthline.com/nutrition/probiotics-101")!
        ),
        WellnessResource(
            title: "The Daily Stoic",
            subtitle: "Short daily reflections on resilience, focus, and living with intention.",
            badge: "PODCAST",
            icon: "headphones",
            color: Color(hex: "7C9EF7"),
            url: URL(string: "https://dailystoic.com/podcast/")!
        ),
    ]

    /// Returns 3 resources for today, rotating daily so content feels fresh.
    static var todaysPicks: [WellnessResource] {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        let startIndex = (dayOfYear * 3) % featured.count
        var picks: [WellnessResource] = []
        for i in 0..<3 {
            picks.append(featured[(startIndex + i) % featured.count])
        }
        return picks
    }
}

// MARK: - DayScore (used by weekly chart)

struct DayScore {
    let date: Date
    let dateKey: String
    let dayName: String
    let score: Int
    let hasData: Bool
}

// MARK: - WeeklyBar

struct WeeklyBar: View {
    let day: DayScore
    let isSelected: Bool

    @State private var animatedHeight: CGFloat = 0

    static let blueTop = Color(hex: "5BB8F5")
    static let blueBottom = Color(hex: "A8D8FF")
    static let blueTopSelected = Color(hex: "3A9FE8")
    static let blueBottomSelected = Color(hex: "7EC8F8")

    private var barGradient: LinearGradient {
        if day.score == 0 {
            return LinearGradient(
                colors: [NibiTheme.textSecondary.opacity(0.12), NibiTheme.textSecondary.opacity(0.06)],
                startPoint: .top, endPoint: .bottom
            )
        }
        return isSelected
            ? LinearGradient(colors: [Self.blueTopSelected, Self.blueBottomSelected], startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [Self.blueTop.opacity(0.8), Self.blueBottom.opacity(0.5)], startPoint: .top, endPoint: .bottom)
    }

    var body: some View {
        VStack(spacing: 5) {
            if day.score > 0 {
                Text("\(day.score)")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(isSelected ? Self.blueTopSelected : NibiTheme.textSecondary)
            }

            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(barGradient)
                .frame(width: 22, height: animatedHeight)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .stroke(isSelected ? Self.blueTopSelected.opacity(0.6) : .clear, lineWidth: 1.5)
                )

            Text(day.dayName)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(isSelected ? Self.blueTopSelected : NibiTheme.textSecondary)

            Circle()
                .fill(Calendar.current.isDateInToday(day.date) ? Self.blueTopSelected : .clear)
                .frame(width: 4, height: 4)
        }
        .frame(width: 36)
        .onAppear {
            let target = day.score > 0 ? CGFloat(day.score) / 100.0 * 110.0 : 4.0
            withAnimation(.spring(duration: 0.6).delay(Double.random(in: 0...0.2))) {
                animatedHeight = target
            }
        }
        .onChange(of: day.score) { _, newValue in
            let target = newValue > 0 ? CGFloat(newValue) / 100.0 * 110.0 : 4.0
            withAnimation(.spring(duration: 0.4)) {
                animatedHeight = target
            }
        }
    }
}

// MARK: - WellnessRing

struct WellnessRing: View {
    let score: Int
    let size: CGFloat

    @State private var animatedProgress: Double = 0

    private var progress: Double { Double(score) / 100.0 }

    private var ringColor: Color {
        switch score {
        case 85...100: return Color(hex: "6DD5B8")
        case 70..<85: return Color(hex: "A8E6CF")
        case 55..<70: return Color(hex: "FFD166")
        case 40..<55: return Color(hex: "FF9A8B")
        default: return Color(hex: "EF6461")
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(ringColor.opacity(0.15), lineWidth: size * 0.1)

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [ringColor.opacity(0.6), ringColor],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360 * animatedProgress)
                    ),
                    style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Text("\(score)")
                .font(.system(size: size * 0.28, weight: .bold, design: .rounded))
                .foregroundStyle(ringColor)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                animatedProgress = progress
            }
        }
        .onChange(of: score) { _, newValue in
            withAnimation(.easeOut(duration: 0.4)) {
                animatedProgress = Double(newValue) / 100.0
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Wellness score: \(score) out of 100")
    }
}

// MARK: - HeartBeatIcon

struct HeartBeatIcon: View {
    @State private var phase1 = false
    @State private var phase2 = false

    var body: some View {
        ZStack {
            Circle()
                .fill(NibiTheme.heartRate.opacity(phase2 ? 0.15 : 0.05))
                .frame(width: 52, height: 52)
                .blur(radius: 4)

            NibiHeartShape()
                .fill(NibiTheme.heartRate)
                .frame(width: 28, height: 24)
                .scaleEffect(phase1 ? 1.2 : 0.9)
                .shadow(color: NibiTheme.heartRate.opacity(phase2 ? 0.5 : 0.1), radius: 8)
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 0.45)
                .repeatForever(autoreverses: true)
            ) {
                phase1 = true
            }
            withAnimation(
                .easeInOut(duration: 0.45)
                .repeatForever(autoreverses: true)
                .delay(0.15)
            ) {
                phase2 = true
            }
        }
    }
}

// MARK: - Streak Milestones

enum StreakMilestone {
    case sevenDays
    case fourteenDays
    case thirtyDays
    case sixtyDays
    case hundredDays

    init?(streak: Int) {
        switch streak {
        case 7: self = .sevenDays
        case 14: self = .fourteenDays
        case 30: self = .thirtyDays
        case 60: self = .sixtyDays
        case 100: self = .hundredDays
        default: return nil
        }
    }

    var title: String {
        switch self {
        case .sevenDays: "1 Week Streak!"
        case .fourteenDays: "2 Week Streak!"
        case .thirtyDays: "30 Day Streak!"
        case .sixtyDays: "60 Day Streak!"
        case .hundredDays: "100 Day Streak!"
        }
    }

    var subtitle: String {
        switch self {
        case .sevenDays: "A whole week of showing up for yourself."
        case .fourteenDays: "Two weeks strong. You're building real habits."
        case .thirtyDays: "A full month! This is who you are now."
        case .sixtyDays: "60 days of dedication. Truly inspiring."
        case .hundredDays: "Triple digits! You're unstoppable."
        }
    }

    var nibiEyeScale: CGFloat {
        switch self {
        case .sevenDays: 1.2
        case .fourteenDays: 1.3
        case .thirtyDays: 1.4
        case .sixtyDays: 1.5
        case .hundredDays: 1.6
        }
    }

    /// Key for tracking whether we already celebrated this milestone.
    var celebratedKey: String {
        "nibi_streak_celebrated_\(title.filter(\.isNumber))"
    }
}

// MARK: - Confetti View

struct ConfettiView: View {
    let colors: [Color] = [
        .red, .orange, .yellow, .green, .blue, .purple, .pink,
        Color(hex: "FFD166"), Color(hex: "6DD5B8"), Color(hex: "A8D8FF"),
    ]

    @State private var particles: [ConfettiParticle] = []
    @State private var animating = false

    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                ConfettiPiece(particle: particle, animating: animating)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            particles = (0..<60).map { _ in
                ConfettiParticle(
                    color: colors.randomElement()!,
                    x: CGFloat.random(in: 0...1),
                    delay: Double.random(in: 0...0.4),
                    speed: Double.random(in: 1.5...3.0),
                    spin: Double.random(in: 200...720),
                    shape: ConfettiShape.allCases.randomElement()!
                )
            }
            withAnimation {
                animating = true
            }
        }
    }
}

enum ConfettiShape: CaseIterable {
    case circle, rectangle, strip
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let x: CGFloat
    let delay: Double
    let speed: Double
    let spin: Double
    let shape: ConfettiShape
}

private struct ConfettiPiece: View {
    let particle: ConfettiParticle
    let animating: Bool

    @State private var yOffset: CGFloat = -60
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1

    var body: some View {
        GeometryReader { geo in
            confettiShape
                .foregroundStyle(particle.color)
                .rotationEffect(.degrees(rotation))
                .opacity(opacity)
                .position(
                    x: geo.size.width * particle.x + CGFloat.random(in: -20...20),
                    y: yOffset
                )
                .onAppear {
                    withAnimation(
                        .easeOut(duration: particle.speed)
                        .delay(particle.delay)
                    ) {
                        yOffset = geo.size.height + 40
                        rotation = particle.spin
                        opacity = 0
                    }
                }
        }
    }

    @ViewBuilder
    private var confettiShape: some View {
        switch particle.shape {
        case .circle:
            Circle().frame(width: 8, height: 8)
        case .rectangle:
            RoundedRectangle(cornerRadius: 1).frame(width: 10, height: 7)
        case .strip:
            Capsule().frame(width: 4, height: 14)
        }
    }
}

// MARK: - Streak Celebration Overlay

struct StreakCelebrationView: View {
    let milestone: StreakMilestone
    let onDismiss: () -> Void

    @State private var showContent = false
    @State private var showConfetti = false
    @State private var avatarScale: CGFloat = 0.5
    @State private var avatarGlow = false

    var body: some View {
        ZStack {
            Color.black.opacity(showContent ? 0.4 : 0)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: 24) {
                // Nibi avatar with excited reaction
                ZStack {
                    Circle()
                        .fill(NibiTheme.primary.opacity(avatarGlow ? 0.3 : 0.1))
                        .frame(width: 130, height: 130)
                        .scaleEffect(avatarGlow ? 1.2 : 1.0)

                    NibiAvatarView(size: 100, mood: .great)
                        .scaleEffect(avatarScale)
                }

                VStack(spacing: 8) {
                    Text(milestone.title)
                        .font(.system(.title, design: .rounded).bold())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)

                    Text(milestone.subtitle)
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                }

                Button {
                    dismiss()
                } label: {
                    Text("Keep Going!")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(NibiTheme.primary, in: Capsule())
                }
                .padding(.top, 8)
            }
            .scaleEffect(showContent ? 1 : 0.8)
            .opacity(showContent ? 1 : 0)

            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.5)) {
                showContent = true
                avatarScale = milestone.nibiEyeScale
            }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                avatarGlow = true
            }
            // Slight delay before confetti
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                showConfetti = true
            }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.25)) {
            showContent = false
            showConfetti = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onDismiss()
        }
    }
}

// MARK: - Wiggle Effect

struct WiggleModifier: ViewModifier {
    let isActive: Bool
    @State private var angle: Double = 0

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isActive ? angle : 0))
            .onAppear {
                if isActive {
                    withAnimation(.easeInOut(duration: 0.12).repeatForever(autoreverses: true)) {
                        angle = 1.2
                    }
                }
            }
            .onChange(of: isActive) { _, active in
                if active {
                    withAnimation(.easeInOut(duration: 0.12).repeatForever(autoreverses: true)) {
                        angle = 1.2
                    }
                } else {
                    withAnimation(.spring(duration: 0.2)) {
                        angle = 0
                    }
                }
            }
    }
}

extension View {
    func wiggling(_ isActive: Bool) -> some View {
        modifier(WiggleModifier(isActive: isActive))
    }

    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
