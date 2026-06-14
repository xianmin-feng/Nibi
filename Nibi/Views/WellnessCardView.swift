import SwiftUI

struct WellnessCardView: View {
    let title: String
    let value: String
    let goal: String
    let progress: Double
    let color: Color
    let icon: String
    var isEmpty: Bool = false
    var onMinus: (() -> Void)? = nil
    var onPlus: (() -> Void)? = nil

    @State private var bounce = false
    @State private var flashSide: Int = 0
    @State private var repeatTimer: Timer?
    @State private var repeatCount = 0
    @State private var isHolding = false

    private var isInteractive: Bool { onMinus != nil || onPlus != nil }

    var body: some View {
        ZStack {
            cardContent

            if flashSide == 1 {
                RadialGradient(
                    colors: [color.opacity(isHolding ? 0.4 : 0.3), color.opacity(0)],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: 140
                )
                .allowsHitTesting(false)
                .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
            }
            if flashSide == -1 {
                RadialGradient(
                    colors: [color.opacity(isHolding ? 0.35 : 0.25), color.opacity(0)],
                    center: .bottomTrailing,
                    startRadius: 0,
                    endRadius: 140
                )
                .allowsHitTesting(false)
                .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
            }

            if isInteractive {
                HStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                    VStack(spacing: 0) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                onPlus?()
                                triggerBounce()
                                flash(side: 1)
                            }
                            .onLongPressGesture(minimumDuration: 0.3, pressing: { pressing in
                                if pressing {
                                    startRepeat(action: onPlus, side: 1)
                                } else {
                                    stopRepeat()
                                }
                            }, perform: {})
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                onMinus?()
                                triggerBounce()
                                flash(side: -1)
                            }
                            .onLongPressGesture(minimumDuration: 0.3, pressing: { pressing in
                                if pressing {
                                    startRepeat(action: onMinus, side: -1)
                                } else {
                                    stopRepeat()
                                }
                            }, perform: {})
                    }
                }
            }
        }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: bounce)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value), \(goal)")
        .accessibilityHint(isInteractive ? "Tap right side to adjust" : "")
    }

    private func startRepeat(action: (() -> Void)?, side: Int) {
        stopRepeat()
        isHolding = true
        flashSide = side
        repeatCount = 0

        let counter = RepeatCounter()
        repeatTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { timer in
            counter.count += 1
            action?()
            triggerBounce()

            if counter.count > 10 {
                action?()
                action?()
            }
        }
    }

    private func stopRepeat() {
        repeatTimer?.invalidate()
        repeatTimer = nil
        repeatCount = 0
        isHolding = false
        if flashSide != 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeOut(duration: 0.3)) { flashSide = 0 }
            }
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                NibiIcon(name: icon, color: color, size: 16)

                Spacer()

                if isEmpty {
                    emptyRing
                } else {
                    WellnessRingView(progress: progress, color: color, size: 36, lineWidth: 4)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(isEmpty ? NibiTheme.textSecondary : NibiTheme.textPrimary)
                    .scaleEffect(bounce ? 1.12 : 1.0)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            Text(goal)
                .font(.caption2)
                .foregroundStyle(isEmpty ? NibiTheme.textSecondary.opacity(0.6) : color.opacity(0.8))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(isEmpty ? NibiTheme.textSecondary.opacity(0.06) : color.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(16)
        .nibiCard()
        .overlay(alignment: .trailing) {
            if isInteractive {
                VStack(spacing: 14) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(color.opacity(flashSide == 1 ? 1.0 : 0.4))
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(color.opacity(flashSide == -1 ? 1.0 : 0.4))
                }
                .padding(.trailing, 10)
                .allowsHitTesting(false)
            }
        }
        .opacity(isEmpty ? 0.75 : 1.0)
    }

    private var emptyRing: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.12), lineWidth: 4)
            RoundedRectangle(cornerRadius: 1)
                .fill(color.opacity(0.3))
                .frame(width: 10, height: 2.5)
        }
        .frame(width: 36, height: 36)
    }

    private func triggerBounce() {
        withAnimation(.spring(duration: 0.12)) { bounce = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(duration: 0.12)) { bounce = false }
        }
    }

    private func flash(side: Int) {
        withAnimation(.easeIn(duration: 0.06)) {
            flashSide = side
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeOut(duration: 0.3)) {
                flashSide = 0
            }
        }
    }
}

private class RepeatCounter {
    var count = 0
}

struct WellnessRingView: View {
    let progress: Double
    let color: Color
    var size: CGFloat = 60
    var lineWidth: CGFloat = 6

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: min(animatedProgress, 1.0))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            if size > 40 {
                Text("\(Int(min(progress, 1.0) * 100))%")
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.6)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
        WellnessCardView(title: "Water", value: "5 glasses", goal: "Goal: 8", progress: 0.625, color: NibiTheme.hydration, icon: "drop.fill")
        WellnessCardView(title: "Heart Rate", value: "Not logged", goal: "No reading yet", progress: 0, color: NibiTheme.heartRate, icon: "heart.fill", isEmpty: true)
    }
    .padding()
}
