import SwiftUI

struct ChatView: View {
    @Environment(WellnessStore.self) private var store
    @Environment(AIService.self) private var aiService
    @Environment(HeartRateService.self) private var heartRateService
    @Environment(RoutineStore.self) private var routineStore
    @Environment(CustomCardStore.self) private var customCardStore
    @State private var inputText = ""
    @FocusState private var isInputFocused: Bool

    @State private var revealingMessageID: UUID?
    @State private var revealedText = ""
    @State private var revealTimer: Timer?
    @State private var showClearConfirm = false
    @State private var scrollTick = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                messagesArea

                if aiService.isProcessing {
                    typingIndicator
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                presetStrip
                    .opacity(isInputFocused || aiService.isProcessing || revealingMessageID != nil ? 0 : 1)
                    .frame(height: isInputFocused || aiService.isProcessing || revealingMessageID != nil ? 0 : nil, alignment: .top)
                    .clipped()
                    .animation(.easeInOut(duration: 0.2), value: isInputFocused)
                    .animation(.easeInOut(duration: 0.2), value: aiService.isProcessing)
                    .animation(.easeInOut(duration: 0.2), value: revealingMessageID)

                inputBar
            }
            .background(NibiTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        NibiAvatarView(size: 30, mood: store.todayEntry.moodType, animated: false)
                        Text("Nibi")
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(NibiTheme.textPrimary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showClearConfirm = true
                    } label: {
                        Text("···")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                }
            }
            .confirmationDialog("Clear all messages?", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("Clear Chat", role: .destructive) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        stopReveal()
                        store.clearChat()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Messages

    private var messagesArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    let _ = store.dataVersion
                    ForEach(store.chatMessages) { message in
                        MessageBubbleView(
                            message: message,
                            revealedText: message.id == revealingMessageID ? revealedText : nil
                        )
                        .id(message.id)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                    }

                    Color.clear.frame(height: 40).id("bottom")
                }
                .padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                scrollToBottom(proxy: proxy, animated: false)
            }
            .onChange(of: store.chatMessages.count) {
                scrollToBottom(proxy: proxy, animated: true)
            }
            .onChange(of: aiService.isProcessing) { _, processing in
                if processing {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
            }
            .onChange(of: scrollTick) {
                DispatchQueue.main.async {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            }
        }
    }

    // MARK: - Preset Topics

    private var presetStrip: some View {
        ChatPresetStrip { text in
            inputText = text
            sendMessage()
        }
    }

    // MARK: - Typing Indicator

    private var typingIndicator: some View {
        ChatTypingIndicator(mood: store.todayEntry.moodType)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 12) {
            TextField("Message Nibi...", text: $inputText, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...5)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(NibiTheme.primary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .focused($isInputFocused)

            Button {
                sendMessage()
            } label: {
                ZStack {
                    Circle()
                        .fill(
                            inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? NibiTheme.textSecondary.opacity(0.4)
                                : NibiTheme.primary
                        )
                        .frame(width: 36, height: 36)

                    NibiChevronShape(pointsRight: true)
                        .stroke(.white, lineWidth: 2.5)
                        .frame(width: 10, height: 14)
                        .rotationEffect(.degrees(-90))
                }
            }
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || aiService.isProcessing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        isInputFocused = false

        let userMessage = ChatMessage(content: text, isFromUser: true)
        withAnimation(.spring(duration: 0.3)) {
            store.addMessage(userMessage)
        }
        inputText = ""

        Task {
            var context = store.buildContext(routineStore: routineStore, customCardStore: customCardStore)
            let hrContext = heartRateService.contextSummary
            if !hrContext.isEmpty {
                context += "\n" + hrContext
            }
            let history = store.chatMessages
            let response = await aiService.sendMessage(text, context: context, history: history)
            let nibiMessage = ChatMessage(content: response, isFromUser: false)
            withAnimation(.spring(duration: 0.3)) {
                store.addMessage(nibiMessage)
            }
            startReveal(for: nibiMessage)
        }
    }

    // MARK: - Typewriter

    private func startReveal(for message: ChatMessage) {
        stopReveal()

        let content = message.content
        let length = content.count
        guard length > 5 else { return }

        revealingMessageID = message.id
        revealedText = ""

        let state = ChatRevealState(startIndex: content.startIndex)
        let charsPerTick = max(1, length / 60)
        let interval: TimeInterval = 0.03

        revealTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [self] timer in
            let end = content.index(state.charIndex, offsetBy: charsPerTick, limitedBy: content.endIndex) ?? content.endIndex
            state.charIndex = end
            revealedText = String(content[content.startIndex..<state.charIndex])

            state.tickCount += 1
            if state.tickCount % 5 == 0 {
                scrollTick += 1
            }

            if state.charIndex >= content.endIndex {
                timer.invalidate()
                revealedText = content
                scrollTick += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.revealingMessageID = nil
                    self.revealedText = ""
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        self.scrollTick += 1
                    }
                }
            }
        }
    }

    private func stopReveal() {
        revealTimer?.invalidate()
        revealTimer = nil
        revealingMessageID = nil
        revealedText = ""
    }

    private func scrollToBottom(proxy: ScrollViewProxy, animated: Bool) {
        guard let lastMessage = store.chatMessages.last else { return }
        if animated {
            withAnimation(.easeOut(duration: 0.3)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }
}

// Shared types TypingDot, ThinkingLabel, RevealState moved to ChatComponents.swift

#Preview {
    ChatView()
        .environment(WellnessStore())
        .environment(AIService())
        .environment(HeartRateService())
        .environment(RoutineStore())
        .environment(CustomCardStore())
}
