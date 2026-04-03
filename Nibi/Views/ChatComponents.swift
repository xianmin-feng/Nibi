import SwiftUI

// MARK: - Shared Presets

enum ChatPresets {
    static let topics: [(icon: String, text: String)] = [
        ("heart.text.square",  "How's my wellness today?"),
        ("wind",               "Teach me a breathing technique"),
        ("brain.head.profile", "I'm feeling stressed"),
        ("moon.zzz",           "Help me wind down for sleep"),
        ("bolt.heart",         "Quick energy boost tip"),
        ("figure.walk",        "Suggest a movement break"),
        ("cup.and.saucer",     "Remind me to hydrate"),
        ("sparkles",           "Give me a positive affirmation"),
        ("leaf",               "Guide me through meditation"),
        ("face.smiling",       "Talk about my mood"),
    ]
}

// MARK: - Typing Dot

struct ChatTypingDot: View {
    let delay: Double
    @State private var animating = false

    var body: some View {
        Circle()
            .fill(NibiTheme.primaryLight)
            .frame(width: 8, height: 8)
            .offset(y: animating ? -3 : 3)
            .animation(
                .easeInOut(duration: 0.45)
                .repeatForever(autoreverses: true)
                .delay(delay),
                value: animating
            )
            .onAppear { animating = true }
    }
}

// MARK: - Thinking Label

struct ChatThinkingLabel: View {
    @State private var dotCount = 0
    @State private var timer: Timer?

    private let phrases = ["Thinking", "Thinking.", "Thinking..", "Thinking..."]

    var body: some View {
        Text(phrases[dotCount % phrases.count])
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(NibiTheme.textSecondary)
            .onAppear {
                timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    dotCount += 1
                }
            }
            .onDisappear { timer?.invalidate() }
    }
}

// MARK: - Reveal State

final class ChatRevealState {
    var charIndex: String.Index
    var tickCount = 0

    init(startIndex: String.Index) {
        self.charIndex = startIndex
    }
}

// MARK: - Preset Strip

struct ChatPresetStrip: View {
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ChatPresets.topics, id: \.text) { preset in
                    Button {
                        onSelect(preset.text)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: preset.icon)
                                .font(.system(size: 11))
                            Text(preset.text)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(NibiTheme.primary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(NibiTheme.primary.opacity(0.08))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(.ultraThinMaterial)
    }
}

// MARK: - Typing Indicator

struct ChatTypingIndicator: View {
    var mood: MoodType?

    var body: some View {
        HStack(spacing: 8) {
            NibiAvatarView(size: 24, mood: mood, animated: false)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { index in
                        ChatTypingDot(delay: Double(index) * 0.2)
                    }
                }

                ChatThinkingLabel()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(NibiTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}
