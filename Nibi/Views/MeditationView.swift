import SwiftUI

private enum BreathPhase: String {
    case idle = "Ready"
    case inhale = "Inhale"
    case hold = "Hold"
    case exhale = "Exhale"
    case finished = "Well done"

    var duration: Int {
        switch self {
        case .inhale: return 4
        case .hold: return 7
        case .exhale: return 8
        case .idle, .finished: return 0
        }
    }

    var color: Color {
        switch self {
        case .inhale: return Color(hex: "7EC8F8")
        case .hold: return Color(hex: "B4A5FF")
        case .exhale: return Color(hex: "6DD5B8")
        case .idle: return NibiTheme.primaryLight
        case .finished: return Color(hex: "6DD5B8")
        }
    }

    var instruction: String {
        switch self {
        case .idle: return "Tap Start to begin"
        case .inhale: return "Breathe in through your nose"
        case .hold: return "Hold your breath gently"
        case .exhale: return "Slowly breathe out through your mouth"
        case .finished: return "Take a moment to notice how you feel"
        }
    }
}

struct MeditationView: View {
    @Environment(WellnessStore.self) private var store
    @State private var phase: BreathPhase = .idle
    @State private var secondsLeft = 0
    @State private var currentCycle = 0
    @State private var totalCycles = 4
    @State private var isRunning = false
    @State private var ballScale: CGFloat = 0.45
    @State private var ballOpacity: Double = 0.6
    @State private var timer: Timer?
    @State private var elapsedTotal = 0
    @State private var soundEnabled = true

    private let oneCycleDuration = 4 + 7 + 8

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient
                VStack(spacing: 0) {
                    Spacer().frame(height: 16)
                    phaseLabel
                    Spacer().frame(height: 16)
                    breathBall
                    Spacer().frame(height: 14)
                    timerDisplay
                    Spacer().frame(height: 10)
                    instructionText
                    Spacer().frame(height: 6)
                    cycleIndicator
                    Spacer().frame(height: 28)
                    controls
                    Spacer().frame(height: 12)
                    cyclePicker
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "1A1630"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Breathe")
                        .font(.system(.title3, design: .rounded).bold())
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        soundEnabled.toggle()
                        if isRunning {
                            if soundEnabled {
                                AmbientPlayer.shared.start()
                            } else {
                                AmbientPlayer.shared.stop()
                            }
                        }
                    } label: {
                        Image(systemName: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        ZStack {
            Color(hex: "1A1630")
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    phase.color.opacity(0.18),
                    Color.clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.2), value: phase)
        }
    }

    // MARK: - Phase Label

    private var phaseLabel: some View {
        Text(phase.rawValue.uppercased())
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .tracking(3)
            .foregroundStyle(phase.color)
            .contentTransition(.numericText())
            .animation(.easeInOut(duration: 0.4), value: phase)
    }

    // MARK: - Breath Ball

    private var breathBall: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [phase.color.opacity(0.08), .clear],
                        center: .center,
                        startRadius: 50,
                        endRadius: 140
                    )
                )
                .frame(width: 280, height: 280)
                .scaleEffect(ballScale * 1.3)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [phase.color.opacity(0.15), phase.color.opacity(0.04)],
                        center: .center,
                        startRadius: 16,
                        endRadius: 100
                    )
                )
                .frame(width: 210, height: 210)
                .scaleEffect(ballScale * 1.15)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [phase.color, phase.color.opacity(0.6)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 70
                    )
                )
                .frame(width: 140, height: 140)
                .scaleEffect(ballScale)
                .shadow(color: phase.color.opacity(ballOpacity * 0.5), radius: 25)

            if phase != .idle && phase != .finished {
                Text("\(secondsLeft)")
                    .font(.system(size: 38, weight: .light, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.25), value: secondsLeft)
            }
        }
        .frame(height: 280)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Breathing ball, \(phase.rawValue)\(secondsLeft > 0 ? ", \(secondsLeft) seconds remaining" : "")")
    }

    // MARK: - Timer Display

    private var timerDisplay: some View {
        Group {
            if isRunning || phase == .finished {
                let totalSeconds = totalCycles * oneCycleDuration
                let remaining = max(0, totalSeconds - elapsedTotal)
                let mins = remaining / 60
                let secs = remaining % 60
                Text(String(format: "%d:%02d", mins, secs))
                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
            } else {
                let totalSeconds = totalCycles * oneCycleDuration
                let mins = totalSeconds / 60
                let secs = totalSeconds % 60
                Text(String(format: "%d:%02d total", mins, secs))
                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
    }

    // MARK: - Instruction

    private var instructionText: some View {
        Text(phase.instruction)
            .font(.system(.body, design: .rounded))
            .foregroundStyle(.white.opacity(0.6))
            .multilineTextAlignment(.center)
            .frame(height: 44)
            .animation(.easeInOut(duration: 0.4), value: phase)
    }

    // MARK: - Cycle Indicator

    private var cycleIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalCycles, id: \.self) { i in
                Circle()
                    .fill(i < currentCycle ? phase.color : .white.opacity(0.15))
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: currentCycle)
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 20) {
            if isRunning {
                Button {
                    stopSession()
                } label: {
                    Text("Stop")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 140, height: 52)
                        .background(.white.opacity(0.12))
                        .clipShape(Capsule())
                }
            } else {
                Button {
                    startSession()
                } label: {
                    Text(phase == .finished ? "Restart" : "Start")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Color(hex: "1A1630"))
                        .frame(width: 140, height: 52)
                        .background(phase == .idle ? NibiTheme.primaryLight : phase.color)
                        .clipShape(Capsule())
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Cycle Picker

    private var cyclePicker: some View {
        Group {
            if !isRunning && phase == .idle {
                VStack(spacing: 8) {
                    Text("CYCLES")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.3))

                    HStack(spacing: 16) {
                        ForEach([2, 4, 6, 8], id: \.self) { count in
                            Button {
                                totalCycles = count
                            } label: {
                                Text("\(count)")
                                    .font(.system(.subheadline, design: .rounded).bold())
                                    .foregroundStyle(totalCycles == count ? Color(hex: "1A1630") : .white.opacity(0.5))
                                    .frame(width: 44, height: 36)
                                    .background(totalCycles == count ? NibiTheme.primaryLight : .white.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .frame(height: 70)
    }

    // MARK: - Session Logic

    private func startSession() {
        currentCycle = 0
        elapsedTotal = 0
        isRunning = true
        if soundEnabled { AmbientPlayer.shared.start() }
        beginCycle()
    }

    private func stopSession() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        if AmbientPlayer.shared.isPlaying { AmbientPlayer.shared.stop() }
        withAnimation(.easeInOut(duration: 0.6)) {
            phase = .idle
            ballScale = 0.45
            ballOpacity = 0.6
        }
        secondsLeft = 0
        currentCycle = 0
        elapsedTotal = 0
    }

    private func beginCycle() {
        guard currentCycle < totalCycles else {
            finishSession()
            return
        }
        transitionTo(.inhale)
    }

    private func transitionTo(_ next: BreathPhase) {
        phase = next
        secondsLeft = next.duration

        switch next {
        case .inhale:
            withAnimation(.easeInOut(duration: Double(next.duration))) {
                ballScale = 1.0
                ballOpacity = 1.0
            }
        case .hold:
            withAnimation(.easeInOut(duration: 0.3)) {
                ballScale = 1.0
                ballOpacity = 0.85
            }
        case .exhale:
            withAnimation(.easeInOut(duration: Double(next.duration))) {
                ballScale = 0.45
                ballOpacity = 0.6
            }
        default:
            break
        }

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            tick()
        }
    }

    private func tick() {
        guard isRunning else {
            timer?.invalidate()
            return
        }

        elapsedTotal += 1

        if secondsLeft > 1 {
            secondsLeft -= 1
        } else {
            timer?.invalidate()
            advancePhase()
        }
    }

    private func advancePhase() {
        switch phase {
        case .inhale:
            transitionTo(.hold)
        case .hold:
            transitionTo(.exhale)
        case .exhale:
            currentCycle += 1
            if currentCycle < totalCycles {
                transitionTo(.inhale)
            } else {
                finishSession()
            }
        default:
            break
        }
    }

    private func finishSession() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        if AmbientPlayer.shared.isPlaying { AmbientPlayer.shared.stop() }

        let meditationMins = max(1, elapsedTotal / 60)
        store.updateMeditation(meditationMins)

        withAnimation(.easeInOut(duration: 0.8)) {
            phase = .finished
            ballScale = 0.7
            ballOpacity = 0.8
        }
        secondsLeft = 0
    }
}

#Preview {
    MeditationView()
}
