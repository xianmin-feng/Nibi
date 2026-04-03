import SwiftUI

struct NibiIcon: View {
    let name: String
    let color: Color
    var size: CGFloat = 16

    var body: some View {
        iconShape
            .frame(width: size, height: size)
    }

    @ViewBuilder
    private var iconShape: some View {
        switch name {
        case "moon.fill":
            NibiMoonShape().fill(color)
        case "brain.head.profile":
            NibiWaveShape().fill(color)
        case "heart.fill":
            NibiHeartShape().fill(color)
        case "drop.fill":
            NibiDropShape().fill(color)
        case "figure.walk":
            NibiPersonShape().stroke(color, style: StrokeStyle(lineWidth: max(size * 0.12, 1.5), lineCap: .round))
        case "fork.knife":
            NibiForkKnifeShape().stroke(color, style: StrokeStyle(lineWidth: max(size * 0.1, 1.5), lineCap: .round))
        case "flame.fill":
            NibiFlameShape().fill(color)
        default:
            Circle().fill(color)
        }
    }
}

struct NibiMoonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.48

        var outer = Path()
        outer.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                     startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)

        var cutout = Path()
        cutout.addArc(center: CGPoint(x: cx + r * 0.55, y: cy - r * 0.2), radius: r * 0.65,
                      startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)

        return outer.subtracting(cutout)
    }
}

struct NibiHeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.5, y: h * 0.22))

        path.addCurve(
            to: CGPoint(x: 0, y: h * 0.32),
            control1: CGPoint(x: w * 0.38, y: 0),
            control2: CGPoint(x: 0, y: h * 0.08)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.95),
            control1: CGPoint(x: 0, y: h * 0.58),
            control2: CGPoint(x: w * 0.25, y: h * 0.78)
        )

        path.addCurve(
            to: CGPoint(x: w, y: h * 0.32),
            control1: CGPoint(x: w * 0.75, y: h * 0.78),
            control2: CGPoint(x: w, y: h * 0.58)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.22),
            control1: CGPoint(x: w, y: h * 0.08),
            control2: CGPoint(x: w * 0.62, y: 0)
        )

        path.closeSubpath()
        return path
    }
}

struct NibiWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.5, y: h))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.72))

        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.38),
            control1: CGPoint(x: w * 0.15, y: h * 0.72),
            control2: CGPoint(x: w * 0.08, y: h * 0.58)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.02),
            control1: CGPoint(x: w * 0.08, y: h * 0.15),
            control2: CGPoint(x: w * 0.26, y: h * 0.02)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.38),
            control1: CGPoint(x: w * 0.74, y: h * 0.02),
            control2: CGPoint(x: w * 0.92, y: h * 0.15)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.62, y: h * 0.55),
            control1: CGPoint(x: w * 0.92, y: h * 0.52),
            control2: CGPoint(x: w * 0.78, y: h * 0.55)
        )

        path.addQuadCurve(
            to: CGPoint(x: w * 0.58, y: h * 0.72),
            control: CGPoint(x: w * 0.55, y: h * 0.6)
        )

        return path
    }
}

struct NibiDropShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let cx = w * 0.5

        // Sharp point at the top
        path.move(to: CGPoint(x: cx, y: 0))

        // Left side: curves outward into the wide, round bottom
        path.addCurve(
            to: CGPoint(x: w * 0.05, y: h * 0.62),
            control1: CGPoint(x: cx - w * 0.01, y: h * 0.15),
            control2: CGPoint(x: w * 0.05, y: h * 0.40)
        )

        // Bottom-left arc: round belly
        path.addCurve(
            to: CGPoint(x: cx, y: h),
            control1: CGPoint(x: w * 0.05, y: h * 0.85),
            control2: CGPoint(x: w * 0.22, y: h)
        )

        // Bottom-right arc: mirrors left
        path.addCurve(
            to: CGPoint(x: w * 0.95, y: h * 0.62),
            control1: CGPoint(x: w * 0.78, y: h),
            control2: CGPoint(x: w * 0.95, y: h * 0.85)
        )

        // Right side: back up to the point
        path.addCurve(
            to: CGPoint(x: cx, y: 0),
            control1: CGPoint(x: w * 0.95, y: h * 0.40),
            control2: CGPoint(x: cx + w * 0.01, y: h * 0.15)
        )

        path.closeSubpath()
        return path
    }
}

struct NibiPersonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        let headR = w * 0.14
        path.addEllipse(in: CGRect(
            x: w * 0.5 - headR, y: h * 0.02,
            width: headR * 2, height: headR * 2
        ))

        path.move(to: CGPoint(x: w * 0.5, y: h * 0.22))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.56))

        path.move(to: CGPoint(x: w * 0.18, y: h * 0.34))
        path.addLine(to: CGPoint(x: w * 0.82, y: h * 0.42))

        path.move(to: CGPoint(x: w * 0.5, y: h * 0.56))
        path.addLine(to: CGPoint(x: w * 0.24, y: h * 0.96))

        path.move(to: CGPoint(x: w * 0.5, y: h * 0.56))
        path.addLine(to: CGPoint(x: w * 0.76, y: h * 0.96))

        return path
    }
}

struct NibiForkKnifeShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        let fl = w * 0.18
        let fc = w * 0.32
        let fr = w * 0.46

        path.move(to: CGPoint(x: fl, y: h * 0.02))
        path.addLine(to: CGPoint(x: fl, y: h * 0.32))
        path.move(to: CGPoint(x: fc, y: h * 0.02))
        path.addLine(to: CGPoint(x: fc, y: h * 0.32))
        path.move(to: CGPoint(x: fr, y: h * 0.02))
        path.addLine(to: CGPoint(x: fr, y: h * 0.32))

        path.move(to: CGPoint(x: fl - w * 0.02, y: h * 0.32))
        path.addQuadCurve(
            to: CGPoint(x: fr + w * 0.02, y: h * 0.32),
            control: CGPoint(x: fc, y: h * 0.46)
        )

        path.move(to: CGPoint(x: fc, y: h * 0.40))
        path.addLine(to: CGPoint(x: fc, y: h * 0.98))

        let kx = w * 0.74
        path.move(to: CGPoint(x: kx, y: h * 0.02))
        path.addCurve(
            to: CGPoint(x: kx, y: h * 0.48),
            control1: CGPoint(x: w * 0.96, y: h * 0.08),
            control2: CGPoint(x: w * 0.96, y: h * 0.38)
        )
        path.addLine(to: CGPoint(x: kx, y: h * 0.98))

        return path
    }
}

struct NibiFlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.5, y: 0))

        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.52),
            control1: CGPoint(x: w * 0.48, y: h * 0.18),
            control2: CGPoint(x: w * 0.08, y: h * 0.28)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.98),
            control1: CGPoint(x: w * 0.08, y: h * 0.78),
            control2: CGPoint(x: w * 0.24, y: h * 0.98)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.52),
            control1: CGPoint(x: w * 0.76, y: h * 0.98),
            control2: CGPoint(x: w * 0.92, y: h * 0.78)
        )

        path.addCurve(
            to: CGPoint(x: w * 0.5, y: 0),
            control1: CGPoint(x: w * 0.92, y: h * 0.28),
            control2: CGPoint(x: w * 0.52, y: h * 0.18)
        )

        path.closeSubpath()
        return path
    }
}

struct NibiPencilShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.15, y: h * 0.7))
        path.addLine(to: CGPoint(x: w * 0.7, y: h * 0.15))
        path.addLine(to: CGPoint(x: w * 0.85, y: h * 0.3))
        path.addLine(to: CGPoint(x: w * 0.3, y: h * 0.85))
        path.closeSubpath()
        path.move(to: CGPoint(x: w * 0.1, y: h * 0.75))
        path.addLine(to: CGPoint(x: w * 0.05, y: h * 0.95))
        path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.9))
        path.closeSubpath()
        return path
    }
}

struct NibiChevronShape: Shape {
    let pointsRight: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if pointsRight {
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        } else {
            path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        }
        return path
    }
}

struct NibiCheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.width * 0.35, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

// MARK: - Mood Faces

struct NibiMoodFace: View {
    let mood: MoodType
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(mood.color.opacity(0.18))

            Circle()
                .stroke(mood.color.opacity(0.4), lineWidth: size * 0.04)

            eyes
            mouth
        }
        .frame(width: size, height: size)
    }

    private var eyes: some View {
        HStack(spacing: size * 0.18) {
            eye(isSad: mood == .rough)
            eye(isSad: mood == .rough)
        }
        .offset(y: -size * 0.06)
    }

    private func eye(isSad: Bool) -> some View {
        Group {
            if isSad {
                Capsule()
                    .fill(mood.color)
                    .frame(width: size * 0.1, height: size * 0.06)
                    .offset(y: size * 0.02)
            } else if mood == .great {
                Capsule()
                    .fill(mood.color)
                    .frame(width: size * 0.1, height: size * 0.14)
            } else {
                Circle()
                    .fill(mood.color)
                    .frame(width: size * 0.1, height: size * 0.1)
            }
        }
    }

    private var mouth: some View {
        MoodMouthShape(mood: mood)
            .stroke(mood.color, style: StrokeStyle(lineWidth: max(size * 0.05, 1.5), lineCap: .round))
            .frame(width: size * 0.3, height: size * 0.15)
            .offset(y: size * 0.16)
    }
}

private struct MoodMouthShape: Shape {
    let mood: MoodType

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        switch mood {
        case .great:
            path.move(to: CGPoint(x: 0, y: h * 0.1))
            path.addQuadCurve(
                to: CGPoint(x: w, y: h * 0.1),
                control: CGPoint(x: w * 0.5, y: h * 1.2)
            )
        case .good:
            path.move(to: CGPoint(x: w * 0.05, y: h * 0.25))
            path.addQuadCurve(
                to: CGPoint(x: w * 0.95, y: h * 0.25),
                control: CGPoint(x: w * 0.5, y: h * 0.9)
            )
        case .okay:
            path.move(to: CGPoint(x: w * 0.1, y: h * 0.5))
            path.addLine(to: CGPoint(x: w * 0.9, y: h * 0.5))
        case .low:
            path.move(to: CGPoint(x: w * 0.05, y: h * 0.7))
            path.addQuadCurve(
                to: CGPoint(x: w * 0.95, y: h * 0.7),
                control: CGPoint(x: w * 0.5, y: h * 0.2)
            )
        case .rough:
            path.move(to: CGPoint(x: 0, y: h * 0.85))
            path.addQuadCurve(
                to: CGPoint(x: w, y: h * 0.85),
                control: CGPoint(x: w * 0.5, y: -h * 0.1)
            )
        }

        return path
    }
}
