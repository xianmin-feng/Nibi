import SwiftUI

struct MessageBubbleView: View {
    let message: ChatMessage
    var revealedText: String?
    @State private var showCopied = false

    private var displayText: String {
        revealedText ?? message.content
    }

    private var isStillRevealing: Bool {
        if let revealed = revealedText {
            return revealed.count < message.content.count
        }
        return false
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isFromUser {
                Spacer(minLength: 48)
            } else {
                NibiAvatarView(size: 32, animated: false)
                    .padding(.bottom, 4)
            }

            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 4) {
                Text(displayText)
                    .font(.body)
                    .foregroundStyle(message.isFromUser ? .white : NibiTheme.textPrimary)
                    .textSelection(.enabled)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        message.isFromUser
                            ? AnyShapeStyle(NibiTheme.nibiGradient)
                            : AnyShapeStyle(NibiTheme.primary.opacity(0.1))
                    )
                    .clipShape(BubbleShape(isFromUser: message.isFromUser))
                    .contextMenu {
                        Button {
                            UIPasteboard.general.string = message.content
                            withAnimation { showCopied = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation { showCopied = false }
                            }
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                        }
                    }

                HStack(spacing: 4) {
                    Text(message.timeString)
                        .font(.caption2)
                        .foregroundStyle(NibiTheme.textSecondary)

                    if showCopied {
                        Text("Copied")
                            .font(.caption2)
                            .foregroundStyle(NibiTheme.accent)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 4)
                .opacity(isStillRevealing ? 0 : 1)
            }

            if !message.isFromUser {
                Spacer(minLength: 48)
            }
        }
        .padding(.horizontal, 12)
    }
}

private struct BubbleShape: Shape {
    let isFromUser: Bool

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 18
        let smallRadius: CGFloat = 4

        let path = UIBezierPath()
        if isFromUser {
            path.move(to: CGPoint(x: rect.minX + radius, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
            path.addArc(withCenter: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius, startAngle: -.pi / 2, endAngle: 0, clockwise: true)
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - smallRadius))
            path.addArc(withCenter: CGPoint(x: rect.maxX - smallRadius, y: rect.maxY - smallRadius), radius: smallRadius, startAngle: 0, endAngle: .pi / 2, clockwise: true)
            path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
            path.addArc(withCenter: CGPoint(x: rect.minX + radius, y: rect.maxY - radius), radius: radius, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
            path.addArc(withCenter: CGPoint(x: rect.minX + radius, y: rect.minY + radius), radius: radius, startAngle: .pi, endAngle: -.pi / 2, clockwise: true)
        } else {
            path.move(to: CGPoint(x: rect.minX + smallRadius, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
            path.addArc(withCenter: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius, startAngle: -.pi / 2, endAngle: 0, clockwise: true)
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
            path.addArc(withCenter: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius), radius: radius, startAngle: 0, endAngle: .pi / 2, clockwise: true)
            path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
            path.addArc(withCenter: CGPoint(x: rect.minX + radius, y: rect.maxY - radius), radius: radius, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + smallRadius))
            path.addArc(withCenter: CGPoint(x: rect.minX + smallRadius, y: rect.minY + smallRadius), radius: smallRadius, startAngle: .pi, endAngle: -.pi / 2, clockwise: true)
        }
        path.close()
        return Path(path.cgPath)
    }
}

#Preview {
    VStack(spacing: 12) {
        MessageBubbleView(message: ChatMessage(content: "How are you feeling today?", isFromUser: false))
        MessageBubbleView(message: ChatMessage(content: "I'm doing pretty well! Had a good night's sleep.", isFromUser: true))
    }
    .padding()
}
