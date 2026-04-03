import SwiftUI

struct NibiAvatarView: View {
    var size: CGFloat = 48
    var mood: MoodType?
    var animated: Bool = true

    @State private var breathPhase = false
    @State private var floatPhase = false
    @State private var glowPhase = false
    @State private var blinkTimer: Timer?
    @State private var isBlinking = false
    @State private var sparkleRotation: Double = 0
    @State private var eyeOffset: CGFloat = 0
    @State private var lookTimer: Timer?
    @State private var auraPhase = false

    var body: some View {
        ZStack {
            if animated && size >= 48 {
                solarAura
                sparkles
            }

            glowCircle

            Circle()
                .fill(NibiTheme.nibiGradient)
                .frame(width: size, height: size)

            face
        }
        .scaleEffect(animated ? (breathPhase ? 1.12 : 1.0) : 1.0)
        .offset(y: animated ? (floatPhase ? -size * 0.06 : size * 0.04) : 0)
        .shadow(
            color: NibiTheme.primary.opacity(glowPhase ? 0.45 : 0.2),
            radius: glowPhase ? size * 0.25 : size * 0.12,
            y: size * 0.06
        )
        .onAppear {
            startBlinking()
            startLooking()
            guard animated else { return }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                breathPhase = true
            }
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true).delay(0.3)) {
                floatPhase = true
            }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true).delay(0.5)) {
                glowPhase = true
            }
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                sparkleRotation = 360
            }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                auraPhase = true
            }
        }
        .onDisappear {
            blinkTimer?.invalidate()
            lookTimer?.invalidate()
        }
        .accessibilityLabel("Nibi avatar\(mood != nil ? ", feeling \(mood!.label)" : "")")
    }

    // MARK: - Face

    private var face: some View {
        HStack(spacing: size * 0.18) {
            eyeView
            eyeView
        }
        .offset(y: -size * 0.01)
    }

    private var eyeView: some View {
        let eyeHeight: CGFloat = {
            switch mood {
            case .great: return isBlinking ? size * 0.03 : size * 0.16
            case .good: return isBlinking ? size * 0.03 : size * 0.17
            case .okay: return isBlinking ? size * 0.03 : size * 0.14
            case .low: return isBlinking ? size * 0.03 : size * 0.15
            case .rough: return isBlinking ? size * 0.03 : size * 0.13
            case nil: return isBlinking ? size * 0.03 : size * 0.18
            }
        }()

        return ZStack {
            Capsule()
                .fill(.white)
                .frame(width: size * 0.13, height: eyeHeight)

            if !isBlinking {
                Circle()
                    .fill(.white.opacity(0.5))
                    .frame(width: size * 0.06, height: size * 0.06)
                    .offset(x: size * 0.02, y: -size * 0.04)
            }
        }
        .offset(x: eyeOffset)
        .animation(.easeInOut(duration: 0.12), value: isBlinking)
        .animation(.easeInOut(duration: 0.4), value: eyeOffset)
    }

    @ViewBuilder
    private var mouthView: some View {
        switch mood {
        case .great:
            MouthCurve(curvature: 0.6)
                .stroke(.white, style: StrokeStyle(lineWidth: size * 0.04, lineCap: .round))
                .frame(width: size * 0.22, height: size * 0.1)
        case .good:
            MouthCurve(curvature: 0.35)
                .stroke(.white, style: StrokeStyle(lineWidth: size * 0.035, lineCap: .round))
                .frame(width: size * 0.18, height: size * 0.08)
        case .okay:
            RoundedRectangle(cornerRadius: 1)
                .fill(.white)
                .frame(width: size * 0.14, height: size * 0.03)
        case .low:
            MouthCurve(curvature: -0.25)
                .stroke(.white, style: StrokeStyle(lineWidth: size * 0.035, lineCap: .round))
                .frame(width: size * 0.16, height: size * 0.07)
        case .rough:
            MouthCurve(curvature: -0.5)
                .stroke(.white, style: StrokeStyle(lineWidth: size * 0.035, lineCap: .round))
                .frame(width: size * 0.18, height: size * 0.09)
        case nil:
            EmptyView()
        }
    }

    // MARK: - Solar Aura

    private var solarAura: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [
                                auraColor(for: ring).opacity(0.0),
                                auraColor(for: ring).opacity(auraPhase ? 0.35 : 0.1),
                                auraColor(for: ring).opacity(0.0),
                                auraColor(for: ring).opacity(auraPhase ? 0.25 : 0.08),
                                auraColor(for: ring).opacity(0.0)
                            ],
                            center: .center
                        ),
                        lineWidth: size * (0.04 - CGFloat(ring) * 0.008)
                    )
                    .frame(
                        width: size * (1.35 + CGFloat(ring) * 0.3),
                        height: size * (1.35 + CGFloat(ring) * 0.3)
                    )
                    .scaleEffect(auraPhase ? 1.05 : 0.95)
                    .rotationEffect(.degrees(Double(ring) * 60 + sparkleRotation * (ring % 2 == 0 ? 0.5 : -0.3)))
                    .blur(radius: size * (0.02 + CGFloat(ring) * 0.02))
                    .animation(
                        .easeInOut(duration: 2.5 + Double(ring) * 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(ring) * 0.4),
                        value: auraPhase
                    )
            }
        }
    }

    private func auraColor(for ring: Int) -> Color {
        switch ring {
        case 0: return Color(hex: "C084FC")
        case 1: return Color(hex: "A78BFA")
        default: return Color(hex: "E879F9")
        }
    }

    // MARK: - Glow Ring

    private var glowCircle: some View {
        Circle()
            .fill(NibiTheme.primary.opacity(glowPhase ? 0.12 : 0.04))
            .frame(width: size * 1.45, height: size * 1.45)
            .blur(radius: size * 0.15)
    }

    // MARK: - Sparkles

    private var sparkles: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { i in
                SparkleView(size: size * 0.06)
                    .offset(x: sparkleOffset(index: i).x, y: sparkleOffset(index: i).y)
                    .opacity(glowPhase ? 0.9 : 0.3)
            }
        }
        .rotationEffect(.degrees(sparkleRotation))
    }

    private func sparkleOffset(index: Int) -> CGPoint {
        let angle = (Double(index) / 6.0) * Double.pi * 2
        let radius = Double(size) * 0.7
        return CGPoint(
            x: Foundation.cos(angle) * radius,
            y: Foundation.sin(angle) * radius
        )
    }

    // MARK: - Blink

    private func startBlinking() {
        blinkTimer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 2.5...5.0), repeats: true) { _ in
            isBlinking = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isBlinking = false
            }
            blinkTimer?.invalidate()
            startBlinking()
        }
    }

    private func startLooking() {
        let maxShift = size * 0.06
        lookTimer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 1.8...4.0), repeats: false) { _ in
            let options: [CGFloat] = [-maxShift, 0, maxShift, 0]
            let target = options.randomElement() ?? 0
            withAnimation(.easeInOut(duration: 0.4)) {
                eyeOffset = target
            }
            lookTimer?.invalidate()
            startLooking()
        }
    }
}

private struct MouthCurve: Shape {
    let curvature: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.midY + rect.height * curvature * 2)
        )
        return path
    }
}

private struct SparkleView: View {
    let size: CGFloat
    @State private var twinkle = false

    var body: some View {
        SparkleShape()
            .fill(NibiTheme.primaryLight)
            .frame(width: size, height: size)
            .scaleEffect(twinkle ? 1.3 : 0.6)
            .opacity(twinkle ? 1.0 : 0.3)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: Double.random(in: 0.8...1.5))
                    .repeatForever(autoreverses: true)
                    .delay(Double.random(in: 0...1.0))
                ) {
                    twinkle = true
                }
            }
    }
}

private struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.3

        var path = Path()
        for i in 0..<4 {
            let outerAngle = Double(i) * .pi / 2 - .pi / 2
            let innerAngle = outerAngle + .pi / 4
            let op = CGPoint(x: cx + CGFloat(Foundation.cos(outerAngle)) * outer,
                             y: cy + CGFloat(Foundation.sin(outerAngle)) * outer)
            let ip = CGPoint(x: cx + CGFloat(Foundation.cos(innerAngle)) * inner,
                             y: cy + CGFloat(Foundation.sin(innerAngle)) * inner)
            if i == 0 {
                path.move(to: op)
            } else {
                path.addLine(to: op)
            }
            path.addLine(to: ip)
        }
        path.closeSubpath()
        return path
    }
}

#Preview {
    VStack(spacing: 40) {
        HStack(spacing: 30) {
            NibiAvatarView(size: 80, mood: .great)
            NibiAvatarView(size: 80, mood: .okay)
            NibiAvatarView(size: 80, mood: .rough)
        }
        NibiAvatarView(size: 120, mood: .good)
    }
    .padding(40)
    .background(NibiTheme.background)
}
