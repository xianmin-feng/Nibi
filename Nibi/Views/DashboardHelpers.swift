import SwiftUI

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
