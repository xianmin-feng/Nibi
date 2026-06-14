import SwiftUI
import UniformTypeIdentifiers
import ObjectiveC

private extension Notification.Name {
    static let cardDragEnded = Notification.Name("NibiCardDragEnded")
}

private class DragEndDetector {
    deinit {
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .cardDragEnded, object: nil)
        }
    }
}

private nonisolated(unsafe) var kDragDetectorKey: UInt8 = 0

enum WellnessCardID: String, CaseIterable, Identifiable, Codable {
    case hydration, movement, sleep, stress, nutrition
    var id: String { rawValue }
}

enum CardSlot: Hashable, Identifiable, Codable {
    case builtin(WellnessCardID)
    case custom(UUID)

    var id: String {
        switch self {
        case .builtin(let b): return "b_\(b.rawValue)"
        case .custom(let uuid): return "c_\(uuid.uuidString)"
        }
    }

    var dragString: String { id }

    init?(dragString: String) {
        if dragString.hasPrefix("b_"), let b = WellnessCardID(rawValue: String(dragString.dropFirst(2))) {
            self = .builtin(b)
        } else if dragString.hasPrefix("c_"), let uuid = UUID(uuidString: String(dragString.dropFirst(2))) {
            self = .custom(uuid)
        } else {
            return nil
        }
    }
}

struct DashboardView: View {
    @Environment(WellnessStore.self) private var store
    @Environment(HeartRateService.self) private var heartRateService
    @Environment(CustomCardStore.self) private var customCardStore
    @Environment(AIService.self) private var aiService
    @State private var showChat = false
    @State private var cardOrder: [CardSlot] = DashboardView.loadCardOrder()
    @State private var draggingCard: CardSlot?
    @State private var isEditingGrid = false
    @State private var showAddCard = false
    @State private var toastMessage: String?
    @State private var isSyncingHR = false
    @State private var wellnessGridExpanded: Bool = UserDefaults.standard.object(forKey: "nibi_wellness_expanded") == nil ? true : UserDefaults.standard.bool(forKey: "nibi_wellness_expanded")
    @State private var nibiOffset: CGSize = .zero
    @State private var nibiDragOffset: CGSize = .zero
    @State private var isDraggingNibi = false
    @State private var dailyIntention: String = ""
    @State private var isEditingIntention = false
    @State private var showBadges = false
    @State private var celebratingMilestone: StreakMilestone?
    @State private var weeklyDigest: String?
    @State private var isLoadingDigest = false
    @State private var digestExpanded = false
    @State private var showCatchUp = false
    @State private var showQuickLog = false
    @State private var showWeightLog = false
    @State private var moreWellnessExpanded = false

    private var sel: WellnessEntry {
        let _ = store.dataVersion
        return store.selectedEntry
    }
    private var checkedIn: Bool {
        let _ = store.dataVersion
        return store.hasCheckedIn(for: store.selectedDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    greetingSection
                    if store.isSelectedDateToday {
                        dailyIntentionView
                    }
                    DateStripView()
                    if store.isSelectedDateToday && missedDaysCount > 0 {
                        catchUpPill
                    }
                    if checkedIn || sel.wellnessScore > 0 {
                        wellnessSummaryCard
                    } else if store.isSelectedDateToday {
                        checkInPrompt
                    }
                    weightSection
                    if heartRateService.latestBPM != nil && store.isSelectedDateToday {
                        heartRateBanner
                    }
                    wellnessGrid
                    moreWellnessSection
                    MyRoutineView()
                    if store.currentStreak >= 1 {
                        streakBanner
                    }
                    if store.isSelectedDateToday {
                        weeklyDigestCard
                    }
                    badgesSection
                    weeklyScoreChart
                    TrendsSectionView()
                    wellnessResourcesSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
                .onDrop(of: [.text], isTargeted: nil) { _ in
                    withAnimation(.easeOut(duration: 0.2)) { draggingCard = nil }
                    saveCardOrder()
                    return true
                }
            }
            .background(NibiTheme.background)
            .overlay(alignment: .topTrailing) {
                floatingNibiButton
                    .offset(x: nibiOffset.width + nibiDragOffset.width,
                            y: nibiOffset.height + nibiDragOffset.height)
                    .padding(.trailing, 16)
                    .padding(.top, -10)
            }
            .onReceive(NotificationCenter.default.publisher(for: .cardDragEnded)) { _ in
                draggingCard = nil
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Nibi")
                        .font(.system(.title3, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }
            .sheet(isPresented: $showChat) {
                ChatDrawerView()
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(24)
            }
            .sheet(isPresented: $showBadges) {
                AllBadgesView(streak: store.currentStreak, entry: sel, store: store)
            }
            .sheet(isPresented: $showCatchUp) {
                CatchUpSheet(store: store)
            }
            .sheet(isPresented: $showQuickLog) {
                QuickLogSheet(store: store)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showWeightLog) {
                WeightLogSheet(store: store)
                    .presentationDetents([.medium, .large])
            }
            .overlay {
                if let milestone = celebratingMilestone {
                    StreakCelebrationView(milestone: milestone) {
                        celebratingMilestone = nil
                    }
                    .transition(.opacity)
                }
            }
            .overlay(alignment: .bottom) {
                if let message = toastMessage {
                    toastView(message)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 90)
                }
            }
            .onChange(of: loggedCoreCount) { oldValue, newValue in
                if oldValue < 5 && newValue == 5 && store.isSelectedDateToday {
                    triggerCompletionCelebration()
                }
            }
        }
    }

    private func triggerCompletionCelebration() {
        let key = "nibi_completion_celebrated_\(WellnessEntry.keyFor(Date()))"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showToast("All 5 logged today — nice work!")
    }

    // MARK: - Toast

    private func syncHeartRate() {
        guard !isSyncingHR else { return }
        isSyncingHR = true
        Task {
            await heartRateService.fetchLatestHeartRate()
            await heartRateService.fetchTodayReadings()
            isSyncingHR = false
            if let bpm = heartRateService.latestBPM {
                store.updateHeartRate(bpm)
                showToast("Synced: \(bpm) BPM")
            } else {
                showToast("No heart rate data found. Connect an Apple Watch or compatible device.")
            }
        }
    }

    private func showToast(_ message: String) {
        withAnimation(.spring(duration: 0.35)) { toastMessage = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeOut(duration: 0.3)) { toastMessage = nil }
        }
    }

    private func toastView(_ message: String) -> some View {
        HStack(spacing: 10) {
            NibiIcon(name: "heart.fill", color: .white, size: 14)
            Text(message)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous)
                .fill(.ultraThinMaterial)
                .background(
                    RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous)
                        .fill(NibiTheme.textPrimary.opacity(0.85))
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        .padding(.horizontal, 24)
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(store.greeting + "!")
                .font(.system(.title2, design: .rounded).bold())
                .foregroundStyle(NibiTheme.textPrimary)

            Text(selectedDateString)
                .font(.subheadline)
                .foregroundStyle(NibiTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    // MARK: - Daily Intention

    private let intentionPresets = [
        "Stay hydrated",
        "Be present & mindful",
        "Move my body",
        "Get quality sleep tonight",
        "Eat nourishing meals",
        "Take breaks & breathe",
        "Be kind to myself",
        "Less screen, more green",
        "Gratitude & positivity",
        "Stretch & recover",
    ]

    private var dailyIntentionView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: dailyIntention.isEmpty ? "sparkles" : "star.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(dailyIntention.isEmpty ? NibiTheme.textSecondary : NibiTheme.primary)

                if isEditingIntention {
                    TextField("Today I want to focus on...", text: $dailyIntention)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                        .onSubmit {
                            isEditingIntention = false
                            saveIntention()
                        }
                } else {
                    Text(dailyIntention.isEmpty ? "Set today's intention..." : dailyIntention)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(dailyIntention.isEmpty ? NibiTheme.textSecondary : NibiTheme.textPrimary)
                        .lineLimit(1)

                    Spacer()
                }

                if isEditingIntention {
                    Button {
                        isEditingIntention = false
                        saveIntention()
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(NibiTheme.primary)
                    }
                }
            }

            if isEditingIntention && dailyIntention.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(intentionPresets, id: \.self) { preset in
                            Button {
                                dailyIntention = preset
                                isEditingIntention = false
                                saveIntention()
                            } label: {
                                Text(preset)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(NibiTheme.primary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(NibiTheme.primary.opacity(0.08))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(NibiTheme.primary.opacity(dailyIntention.isEmpty ? 0.04 : 0.08))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        .onTapGesture {
            if !isEditingIntention {
                isEditingIntention = true
            }
        }
        .animation(.spring(duration: 0.25), value: isEditingIntention)
        .onAppear { loadIntention() }
    }

    private func saveIntention() {
        let key = "nibi_intention_\(WellnessEntry.keyFor(Date()))"
        UserDefaults.standard.set(dailyIntention, forKey: key)
        promoteCardForIntention()
    }

    private func loadIntention() {
        let key = "nibi_intention_\(WellnessEntry.keyFor(Date()))"
        dailyIntention = UserDefaults.standard.string(forKey: key) ?? ""
    }

    private static let intentionCardMap: [String: WellnessCardID] = [
        "Stay hydrated": .hydration,
        "Move my body": .movement,
        "Get quality sleep tonight": .sleep,
        "Eat nourishing meals": .nutrition,
        "Take breaks & breathe": .stress,
        "Be present & mindful": .stress,
        "Be kind to myself": .stress,
        "Stretch & recover": .movement,
        "Less screen, more green": .movement,
    ]

    private func promoteCardForIntention() {
        guard let cardID = Self.intentionCardMap[dailyIntention] else { return }
        let target = CardSlot.builtin(cardID)
        guard let index = cardOrder.firstIndex(of: target), index != 0 else { return }
        withAnimation(.spring(duration: 0.35)) {
            cardOrder.move(fromOffsets: IndexSet(integer: index), toOffset: 0)
        }
        saveCardOrder()
    }

    // MARK: - Achievement Badges

    private var badgesSection: some View {
        let earned = AchievementBadge.earned(streak: store.currentStreak, entry: sel, store: store)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Spacer()

                Button {
                    showBadges = true
                } label: {
                    Text("View All")
                        .font(.system(.caption, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(earned.prefix(6)) { badge in
                        badgePill(badge)
                    }
                }
            }
        }
    }

    private func badgePill(_ badge: AchievementBadge) -> some View {
        HStack(spacing: 6) {
            Image(systemName: badge.icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(badge.color)
            Text(badge.title)
                .font(.system(.caption2, design: .rounded).bold())
                .foregroundStyle(NibiTheme.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(badge.color.opacity(0.1))
        .clipShape(Capsule())
    }

    private var nibiReactiveMood: MoodType {
        let score = sel.wellnessScore
        switch score {
        case 80...100: return .great
        case 60..<80: return .good
        case 40..<60: return .okay
        case 20..<40: return .low
        default: return sel.moodType ?? .okay
        }
    }

    private var floatingNibiButton: some View {
        NibiAvatarView(size: 56, mood: nibiReactiveMood, animated: false)
            .shadow(color: NibiTheme.primary.opacity(0.3), radius: 12, x: 0, y: 4)
            .scaleEffect(isDraggingNibi ? 1.15 : 1.0)
            .opacity(isDraggingNibi ? 0.85 : 1.0)
            .onTapGesture {
                showChat = true
            }
            .gesture(
                LongPressGesture(minimumDuration: 0.3)
                    .sequenced(before: DragGesture())
                    .onChanged { value in
                        switch value {
                        case .second(true, let drag):
                            if !isDraggingNibi {
                                withAnimation(.spring(duration: 0.2)) { isDraggingNibi = true }
                            }
                            nibiDragOffset = drag?.translation ?? .zero
                        default:
                            break
                        }
                    }
                    .onEnded { value in
                        if case .second(true, let drag) = value, let d = drag {
                            nibiOffset = CGSize(
                                width: nibiOffset.width + d.translation.width,
                                height: nibiOffset.height + d.translation.height
                            )
                        }
                        nibiDragOffset = .zero
                        withAnimation(.spring(duration: 0.2)) { isDraggingNibi = false }
                    }
            )
            .sensoryFeedback(.impact(flexibility: .soft), trigger: isDraggingNibi)
    }

    private static let selectedDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d, yyyy"
        return f
    }()

    private var selectedDateString: String {
        Self.selectedDateFormatter.string(from: store.selectedDate)
    }

    // MARK: - Wellness Summary (Mood + Score)

    private var wellnessSummaryCard: some View {
        HStack(spacing: 18) {
            if sel.wellnessScore > 0 {
                WellnessRing(score: sel.wellnessScore, size: 86)
            }

            VStack(alignment: .leading, spacing: 6) {
                if let mood = sel.moodType {
                    Text("Feeling \(mood.label.lowercased()) \(dayLabel)")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                } else if sel.wellnessScore > 0 {
                    Text("Wellness \(dayLabel)")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                }

                if sel.wellnessScore > 0 {
                    HStack(spacing: 8) {
                        Text(sel.scoreLabel + " — \(sel.wellnessScore)/100")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(summaryAccentColor)
                        if let delta = scoreDelta {
                            scoreDeltaBadge(delta)
                        }
                    }
                }

                if store.isSelectedDateToday {
                    completionProgressBadge
                }

                if let mood = sel.moodType {
                    Text(mood.encouragement)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                        .lineLimit(2)
                }
            }

            Spacer()
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [
                    summaryAccentColor.opacity(0.12),
                    summaryAccentColor.opacity(0.03)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
    }

    /// Wellness score for the most recent prior day that has any data (typically yesterday).
    /// Returns nil when no scored day exists before the selected date.
    private var previousDayScore: Int? {
        let _ = store.dataVersion
        let calendar = Calendar.current
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: store.selectedDate) else { return nil }
        let entry = store.entry(for: yesterday)
        return entry.wellnessScore > 0 ? entry.wellnessScore : nil
    }

    private var scoreDelta: Int? {
        guard sel.wellnessScore > 0, let prior = previousDayScore else { return nil }
        return sel.wellnessScore - prior
    }

    private func scoreDeltaBadge(_ delta: Int) -> some View {
        let color: Color = delta > 0
            ? NibiTheme.accent
            : (delta < 0 ? Color(hex: "EF6461") : NibiTheme.textSecondary)
        let icon: String = delta > 0 ? "arrow.up" : (delta < 0 ? "arrow.down" : "minus")
        let label: String = delta == 0 ? "same" : "\(abs(delta))"
        return HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
            Text(label)
                .font(.system(.caption2, design: .rounded).bold())
        }
        .foregroundStyle(color)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
        .accessibilityLabel(delta == 0 ? "Same score as yesterday" : "\(delta > 0 ? "Plus" : "Minus") \(abs(delta)) versus yesterday")
    }

    // Number of core wellness metrics logged for the selected day (0-5).
    private var loggedCoreCount: Int {
        let _ = store.dataVersion
        var n = 0
        if sel.sleepHours > 0 { n += 1 }
        if sel.waterGlasses > 0 { n += 1 }
        if sel.movementMinutes > 0 { n += 1 }
        if sel.mealsLogged > 0 { n += 1 }
        if sel.stressLevel > 0 { n += 1 }
        return n
    }

    private var completionProgressBadge: some View {
        let count = loggedCoreCount
        let isComplete = count == 5
        return HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { idx in
                Circle()
                    .fill(idx < count ? summaryAccentColor : NibiTheme.textSecondary.opacity(0.15))
                    .frame(width: 6, height: 6)
            }
            Text(isComplete ? "All 5 logged" : "\(count) of 5 logged")
                .font(.system(.caption2, design: .rounded).bold())
                .foregroundStyle(isComplete ? summaryAccentColor : NibiTheme.textSecondary)
        }
    }

    private var summaryAccentColor: Color {
        if sel.wellnessScore > 0 {
            return scoreColor(for: sel.wellnessScore)
        }
        return sel.moodType?.color ?? NibiTheme.primary
    }

    private func scoreColor(for score: Int) -> Color {
        switch score {
        case 85...100: return Color(hex: "6DD5B8")
        case 70..<85: return Color(hex: "A8E6CF")
        case 55..<70: return NibiTheme.moodColor
        case 40..<55: return Color(hex: "FF9A8B")
        default: return Color(hex: "EF6461")
        }
    }

    private static let shortDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    private var dayLabel: String {
        if store.isSelectedDateToday { return "today" }
        let calendar = Calendar.current
        if calendar.isDateInYesterday(store.selectedDate) { return "yesterday" }
        if calendar.isDateInTomorrow(store.selectedDate) { return "tomorrow" }
        return "on \(Self.shortDateFormatter.string(from: store.selectedDate))"
    }

    // MARK: - Mood Prompt

    private var checkInPrompt: some View {
        VStack(spacing: 16) {
            Text("How are you feeling today?")
                .font(.system(.title3, design: .rounded).bold())
                .foregroundStyle(NibiTheme.textPrimary)

            HStack(spacing: 8) {
                ForEach(MoodType.allCases) { mood in
                    Button {
                        withAnimation(.spring(duration: 0.3)) {
                            store.updateMood(mood)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            NibiMoodFace(mood: mood, size: 40)
                            Text(mood.label)
                                .font(.system(.caption2, design: .rounded).bold())
                                .foregroundStyle(NibiTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.selection, trigger: sel.moodType == mood)
                }
            }
        }
        .padding(20)
        .background(NibiTheme.warmGradient.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
    }

    // MARK: - Catch-Up Pill

    private var missedDaysCount: Int {
        let _ = store.dataVersion
        return missedCheckInDays(store: store)
    }

    private var catchUpPill: some View {
        Button {
            showCatchUp = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(NibiTheme.primary)
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(missedDaysCount) missed \(missedDaysCount == 1 ? "day" : "days")")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textPrimary)
                    Text("Tap to catch up")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(NibiTheme.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(NibiTheme.primary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Quick Log Pill (inline in wellness grid header)

    private var quickLogPill: some View {
        Button {
            showQuickLog = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10, weight: .bold))
                Text("Quick Log")
                    .font(.system(.caption, design: .rounded).bold())
            }
            .foregroundStyle(NibiTheme.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(NibiTheme.primary.opacity(0.12))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: showQuickLog)
    }

    // MARK: - Weight Section

    private var weightSection: some View {
        let _ = store.dataVersion
        let unit = WeightUnit.current
        let todayKg = sel.weightKg
        let startEntry = store.startingWeightEntry()
        let history = store.weightHistory(days: 14)
        let programDay = currentProgramDay
        let lastLogDate = store.lastWeightLogDate(before: store.selectedDate)

        return Button {
            showWeightLog = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "scalemass.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(NibiTheme.primary)
                    Text("Weight")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textPrimary)
                    if let programDay {
                        Text("Day \(programDay) / 21")
                            .font(.system(.caption2, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.primary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(NibiTheme.primary.opacity(0.12))
                            .clipShape(Capsule())
                    }
                    Spacer()
                    if let todayKg {
                        Text(String(format: "%.1f %@", unit.display(todayKg), unit.label))
                            .font(.system(.title3, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)
                    } else {
                        Text("Tap to log")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.primary)
                    }
                }

                if let todayKg, let startEntry, let startingKg = startEntry.weightKg, abs(todayKg - startingKg) > 0.05 {
                    let deltaKg = todayKg - startingKg
                    let deltaDisplay = unit.display(abs(deltaKg))
                    let days = daysBetween(startEntry.date, store.selectedDate)
                    let timeFragment = days <= 0 ? "today" : (days == 1 ? "in 1 day" : "in \(days) days")
                    HStack(spacing: 6) {
                        Image(systemName: deltaKg < 0 ? "arrow.down" : "arrow.up")
                            .font(.system(size: 11, weight: .bold))
                        Text(String(format: "%.1f %@ %@", deltaDisplay, unit.label, timeFragment))
                            .font(.system(.caption, design: .rounded).bold())
                    }
                    .foregroundStyle(deltaKg < 0 ? NibiTheme.accent : Color(hex: "EF6461"))
                }

                if todayKg == nil, let lastLogDate {
                    Text("Last logged \(Self.lastLoggedFormatter.string(from: lastLogDate))")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }

                if history.count >= 2 {
                    WeightSparkline(points: history.map(\.kg), color: NibiTheme.primary)
                        .frame(height: 36)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(NibiTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var currentProgramDay: Int? {
        guard let start = store.programStartDate() else { return nil }
        let days = daysBetween(start, store.selectedDate) + 1
        guard days >= 1 && days <= 21 else { return nil }
        return days
    }

    private func daysBetween(_ start: Date, _ end: Date) -> Int {
        let calendar = Calendar.current
        let s = calendar.startOfDay(for: start)
        let e = calendar.startOfDay(for: end)
        return calendar.dateComponents([.day], from: s, to: e).day ?? 0
    }

    private static let lastLoggedFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f
    }()

    // MARK: - More Wellness Section

    private var moreWellnessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    moreWellnessExpanded.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Text("More Wellness")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(NibiTheme.textSecondary)
                        .rotationEffect(.degrees(moreWellnessExpanded ? 0 : -90))

                    Spacer()
                }
            }
            .buttonStyle(.plain)

            if moreWellnessExpanded {
                VStack(spacing: 12) {
                    bonusHabitChips(
                        icon: "wind",
                        label: "Meditation",
                        current: sel.meditationMinutes,
                        color: NibiTheme.meditation,
                        choices: Self.shortMinuteChoices
                    ) { store.setMeditation($0) }

                    bonusHabitChips(
                        icon: "figure.flexibility",
                        label: "Stretching",
                        current: sel.stretchMinutes,
                        color: NibiTheme.stretching,
                        choices: Self.shortMinuteChoices
                    ) { store.setStretching($0) }

                    bonusHabitChips(
                        icon: "book.fill",
                        label: "Reading",
                        current: sel.readingMinutes,
                        color: NibiTheme.reading,
                        choices: Self.longMinuteChoices
                    ) { store.setReading($0) }

                    bonusHabitChips(
                        icon: "eye.fill",
                        label: "Screen breaks",
                        current: sel.screenBreaks,
                        color: NibiTheme.screenBreak,
                        choices: Self.screenBreakChoices
                    ) { store.setScreenBreaks($0) }
                }
            }
        }
        .animation(.spring(duration: 0.3), value: moreWellnessExpanded)
    }

    private func bonusHabitChips(
        icon: String,
        label: String,
        current: Int,
        color: Color,
        choices: [(label: String, value: Int)],
        onSelect: @escaping (Int) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                NibiIcon(name: icon, color: color, size: 18)
                    .frame(width: 24)
                Text(label)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
            }

            HStack(spacing: 6) {
                ForEach(choices, id: \.value) { choice in
                    CompactChip(
                        label: choice.label,
                        color: color,
                        isSelected: current == choice.value
                    ) {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            onSelect(choice.value)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    private static let shortMinuteChoices: [(label: String, value: Int)] = [
        ("None", 0),
        ("5m", 5),
        ("10m", 10),
        ("15m", 15),
        ("20m+", 20)
    ]

    private static let longMinuteChoices: [(label: String, value: Int)] = [
        ("None", 0),
        ("10m", 10),
        ("20m", 20),
        ("30m", 30),
        ("45m+", 45)
    ]

    private static let screenBreakChoices: [(label: String, value: Int)] = [
        ("None", 0),
        ("1-2", 2),
        ("3-4", 4),
        ("5+", 5)
    ]

    // MARK: - Heart Rate Banner

    private var heartRateBanner: some View {
        HStack(spacing: 16) {
            HeartBeatIcon()
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("\(heartRateService.latestBPM ?? 0)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(NibiTheme.heartRate)

                    Text("BPM")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.heartRate.opacity(0.7))
                }

                HStack(spacing: 12) {
                    Text(heartRateService.heartRateZone.label)
                        .font(.caption)
                        .foregroundStyle(NibiTheme.textSecondary)

                    if let resting = heartRateService.restingBPM {
                        Text("Resting: \(resting)")
                            .font(.caption)
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                }
            }

            Spacer()

            if let min = heartRateService.todayMinBPM, let max = heartRateService.todayMaxBPM {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Today")
                        .font(.caption2)
                        .foregroundStyle(NibiTheme.textSecondary)
                    Text("\(min)–\(max)")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textPrimary)
                }
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [NibiTheme.heartRate.opacity(0.1), NibiTheme.heartRate.opacity(0.04)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
    }

    // MARK: - Wellness Grid

    private var wellnessGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        wellnessGridExpanded.toggle()
                        UserDefaults.standard.set(wellnessGridExpanded, forKey: "nibi_wellness_expanded")
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(store.isSelectedDateToday ? "Today's Wellness" : "Wellness")
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(NibiTheme.textPrimary)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(NibiTheme.textSecondary)
                            .rotationEffect(.degrees(wellnessGridExpanded ? 0 : -90))
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                if wellnessGridExpanded && store.isSelectedDateToday && !isEditingGrid {
                    quickLogPill
                }

                if wellnessGridExpanded {
                    Button {
                        withAnimation(.spring(duration: 0.3)) {
                            draggingCard = nil
                            isEditingGrid.toggle()
                        }
                    } label: {
                        Text(isEditingGrid ? "Done" : "Edit")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.primary)
                    }
                }
            }

            if wellnessGridExpanded {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(cardOrder) { slot in
                    ZStack(alignment: .topTrailing) {
                        wellnessCard(for: slot)

                        if isEditingGrid, case .custom(let uuid) = slot {
                            Button {
                                withAnimation(.spring(duration: 0.3)) {
                                    customCardStore.removeCard(id: uuid)
                                    cardOrder.removeAll { $0 == slot }
                                    saveCardOrder()
                                }
                            } label: {
                                ZStack {
                                    Circle().fill(.white).frame(width: 22, height: 22)
                                    Circle().fill(Color.red).frame(width: 18, height: 18)
                                    Image(systemName: "xmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                            .offset(x: 6, y: -6)
                            .buttonStyle(.plain)
                        }
                    }
                    .opacity(draggingCard == slot ? 0.4 : 1.0)
                    .animation(.none, value: draggingCard)
                    .scaleEffect(isEditingGrid ? 0.97 : 1.0)
                    .overlay(
                        RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous)
                            .stroke(isEditingGrid ? NibiTheme.primary.opacity(0.3) : .clear, lineWidth: 1.5)
                    )
                    .wiggling(isEditingGrid)
                    .if(isEditingGrid) { view in
                        view
                            .onDrag {
                                draggingCard = slot
                                let provider = NSItemProvider(object: slot.dragString as NSString)
                                objc_setAssociatedObject(provider, &kDragDetectorKey, DragEndDetector(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                                return provider
                            }
                            .onDrop(of: [.text], delegate: CardDropDelegate(
                                item: slot,
                                items: $cardOrder,
                                draggingItem: $draggingCard,
                                onReorder: { saveCardOrder() }
                            ))
                    }
                }

                addCardButton
            }
            .animation(.spring(duration: 0.3), value: cardOrder)
            .onDrop(of: [.text], isTargeted: nil) { _ in
                withAnimation(.easeOut(duration: 0.2)) { draggingCard = nil }
                saveCardOrder()
                return true
            }

                syncHeartRateButton
            }
        }
        .animation(.spring(duration: 0.3), value: wellnessGridExpanded)
        .sheet(isPresented: $showAddCard) {
            AddWellnessCardSheet { newCard in
                customCardStore.addCard(newCard)
                let slot = CardSlot.custom(newCard.id)
                cardOrder.append(slot)
                saveCardOrder()
            }
        }
        .onChange(of: customCardStore.dataVersion) { _, _ in
            syncCardOrder()
        }
    }

    private var addCardButton: some View {
        Button { showAddCard = true } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Spacer()
                    ZStack {
                        Circle()
                            .stroke(NibiTheme.primary.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                            .frame(width: 36, height: 36)
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(NibiTheme.primary)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Add Block")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(NibiTheme.primary.opacity(0.6))
                    Text("Customize")
                        .font(.caption)
                        .foregroundStyle(NibiTheme.textSecondary)
                }

                Text("Tap to add")
                    .font(.caption2)
                    .foregroundStyle(NibiTheme.primary.opacity(0.6))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(NibiTheme.primary.opacity(0.06))
                    .clipShape(Capsule())
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(NibiTheme.primary.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous)
                    .stroke(NibiTheme.primary.opacity(0.15), style: StrokeStyle(lineWidth: 1.5, dash: [8, 6]))
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func wellnessCard(for slot: CardSlot) -> some View {
        switch slot {
        case .builtin(let id):
            builtinCard(for: id)
        case .custom(let uuid):
            if let card = customCardStore.cards.first(where: { $0.id == uuid }) {
                let _ = customCardStore.dataVersion
                let val = customCardStore.value(for: uuid, on: store.selectedDate)
                let prog = customCardStore.progress(for: card, on: store.selectedDate)
                WellnessCardView(
                    title: card.title,
                    value: val > 0 ? "\(val) \(card.unit)" : "Not logged",
                    goal: "Goal: \(card.goal) \(card.unit)",
                    progress: prog,
                    color: card.color,
                    icon: card.iconName,
                    isEmpty: val == 0,
                    onMinus: { withAnimation(.spring(duration: 0.25)) { customCardStore.logValue(cardID: card.id, date: store.selectedDate, delta: -card.step) } },
                    onPlus: { withAnimation(.spring(duration: 0.25)) { customCardStore.logValue(cardID: card.id, date: store.selectedDate, delta: card.step) } }
                )
            }
        }
    }

    @ViewBuilder
    private func builtinCard(for id: WellnessCardID) -> some View {
        switch id {
        case .hydration:
            WellnessCardView(
                title: "Hydration",
                value: sel.waterGlasses > 0 ? "\(sel.waterGlasses) glasses" : "No water yet",
                goal: "Goal: \(WellnessEntry.waterGoal)",
                progress: sel.waterProgress,
                color: NibiTheme.hydration,
                icon: "drop.fill",
                isEmpty: sel.waterGlasses == 0,
                onMinus: { withAnimation(.spring(duration: 0.25)) { store.updateWater(-1) } },
                onPlus: { withAnimation(.spring(duration: 0.25)) { store.updateWater(1) } }
            )
        case .movement:
            WellnessCardView(
                title: "Movement",
                value: sel.movementMinutes > 0 ? "\(sel.movementMinutes) min" : "No activity",
                goal: "Goal: \(WellnessEntry.movementGoal) min",
                progress: sel.movementProgress,
                color: NibiTheme.movement,
                icon: "figure.walk",
                isEmpty: sel.movementMinutes == 0,
                onMinus: { withAnimation(.spring(duration: 0.25)) { store.updateMovement(-10) } },
                onPlus: { withAnimation(.spring(duration: 0.25)) { store.updateMovement(10) } }
            )
        case .sleep:
            WellnessCardView(
                title: "Sleep",
                value: sel.sleepHours > 0 ? String(format: "%.1fh", sel.sleepHours) : "Not logged",
                goal: "Goal: \(Int(WellnessEntry.sleepGoal))h",
                progress: sel.sleepProgress,
                color: NibiTheme.sleep,
                icon: "moon.fill",
                isEmpty: sel.sleepHours == 0,
                onMinus: { withAnimation(.spring(duration: 0.25)) { store.updateSleep(-0.5) } },
                onPlus: { withAnimation(.spring(duration: 0.25)) { store.updateSleep(0.5) } }
            )
        case .stress:
            WellnessCardView(
                title: "Stress",
                value: sel.stressLevel > 0 ? "\(Int(sel.stressLevel))/10" : "Not logged",
                goal: sel.stressLevel > 0
                    ? (sel.stressLevel <= 4 ? "Looking calm" : "Take a breath")
                    : "Tap to log",
                progress: sel.stressLevel > 0 ? (1.0 - sel.stressNormalized) : 0,
                color: NibiTheme.stress,
                icon: "brain.head.profile",
                isEmpty: sel.stressLevel == 0,
                onMinus: { withAnimation(.spring(duration: 0.25)) { store.updateStress(sel.stressLevel - 1) } },
                onPlus: { withAnimation(.spring(duration: 0.25)) { store.updateStress(sel.stressLevel + 1) } }
            )
        case .nutrition:
            WellnessCardView(
                title: "Nutrition",
                value: sel.mealsLogged > 0 ? "\(sel.mealsLogged) meals" : "No meals yet",
                goal: "Goal: \(WellnessEntry.mealsGoal)",
                progress: sel.mealsProgress,
                color: NibiTheme.nutrition,
                icon: "fork.knife",
                isEmpty: sel.mealsLogged == 0,
                onMinus: { withAnimation(.spring(duration: 0.25)) { store.updateMeals(-1) } },
                onPlus: { withAnimation(.spring(duration: 0.25)) { store.updateMeals(1) } }
            )
        }
    }

    // MARK: - Card Order Persistence

    private func saveCardOrder() {
        let strings = cardOrder.map(\.dragString)
        UserDefaults.standard.set(strings, forKey: "nibi_card_order_v2")
    }

    static func loadCardOrder() -> [CardSlot] {
        if let saved = UserDefaults.standard.stringArray(forKey: "nibi_card_order_v2") {
            let mapped = saved.compactMap { CardSlot(dragString: $0) }
            let builtins = Set(WellnessCardID.allCases.map { CardSlot.builtin($0) })
            let existing = Set(mapped.filter { if case .builtin = $0 { return true }; return false })
            let missing = builtins.subtracting(existing)
            if !missing.isEmpty {
                return mapped + missing.sorted { $0.id < $1.id }
            }
            return mapped
        }
        if let legacy = UserDefaults.standard.stringArray(forKey: "nibi_card_order") {
            let mapped = legacy.compactMap { WellnessCardID(rawValue: $0) }.map { CardSlot.builtin($0) }
            if mapped.count == WellnessCardID.allCases.count { return mapped }
        }
        return WellnessCardID.allCases.map { CardSlot.builtin($0) }
    }

    private func syncCardOrder() {
        let customIDs = Set(customCardStore.cards.map(\.id))
        cardOrder.removeAll { slot in
            if case .custom(let uuid) = slot { return !customIDs.contains(uuid) }
            return false
        }
    }

    // MARK: - Sync Heart Rate Button

    private var syncHeartRateButton: some View {
        Button {
            syncHeartRate()
        } label: {
            HStack(spacing: 8) {
                if isSyncingHR {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                } else {
                    NibiIcon(name: "heart.fill", color: .white, size: 16)
                }
                Text(isSyncingHR ? "Syncing..." : "Sync Heart Rate")
                    .font(.system(.subheadline, design: .rounded).bold())
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(NibiTheme.heartRate.opacity(isSyncingHR ? 0.5 : 0.85))
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(isSyncingHR)
    }

    // MARK: - Streak

    private var streakBanner: some View {
        let streak = store.currentStreak
        let milestone = StreakMilestone(streak: streak)
        let isDayOne = streak == 1

        return HStack(spacing: 12) {
            NibiIcon(name: "flame.fill", color: isDayOne ? Color(hex: "FFA94D") : .orange, size: 28)

            VStack(alignment: .leading, spacing: 2) {
                if isDayOne {
                    Text("Day 1 logged!")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                } else if let milestone {
                    Text(milestone.title)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                } else {
                    Text("\(streak)-day streak!")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                }

                Text(isDayOne
                     ? "Come back tomorrow to start a streak."
                     : (milestone?.subtitle ?? "Keep the momentum going"))
                    .font(.caption)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            Spacer()
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: milestone != nil
                    ? [Color.orange.opacity(0.18), Color.yellow.opacity(0.14)]
                    : [Color.orange.opacity(0.12), Color.yellow.opacity(0.08)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        .onAppear {
            checkStreakCelebration()
        }
    }

    private func checkStreakCelebration() {
        let streak = store.currentStreak
        guard let milestone = StreakMilestone(streak: streak) else { return }
        let key = milestone.celebratedKey
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        // Small delay so the dashboard finishes rendering first
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            celebratingMilestone = milestone
        }
    }

    // MARK: - Weekly Digest

    private var weeklyDigestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    digestExpanded.toggle()
                }
                if digestExpanded && weeklyDigest == nil && !isLoadingDigest {
                    loadDigest()
                }
            } label: {
                HStack(spacing: 10) {
                    NibiIcon(name: "sparkles", color: NibiTheme.primary, size: 22)

                    Text("Weekly Digest")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(NibiTheme.textSecondary)
                        .rotationEffect(.degrees(digestExpanded ? 90 : 0))
                }
            }

            if digestExpanded {
                if isLoadingDigest {
                    HStack(spacing: 8) {
                        ProgressView().scaleEffect(0.8)
                        Text("Nibi is reviewing your week...")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(.vertical, 4)
                } else if let digest = weeklyDigest {
                    Text(digest)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                        .lineSpacing(4)
                        .transition(.opacity.combined(with: .move(edge: .top)))

                    Button {
                        loadDigest()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.caption2)
                            Text("Refresh")
                                .font(.system(.caption, design: .rounded))
                        }
                        .foregroundStyle(NibiTheme.primary)
                    }
                } else if aiService.apiKey.isEmpty {
                    Text("Add an AI provider in Settings to unlock your weekly digest.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                } else {
                    Text("No data from this week yet. Check back after a few days of tracking.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }
            }
        }
        .padding(16)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        .shadow(color: Color("NibiCardShadow"), radius: 4, y: 2)
        .onAppear {
            loadCachedDigest()
        }
    }

    private func loadDigest() {
        let entries = store.recentEntries(days: 7)
        guard !entries.isEmpty else { return }

        isLoadingDigest = true
        Task {
            let result = await aiService.generateWeeklyDigest(entries: entries)
            isLoadingDigest = false
            if let result {
                weeklyDigest = result
                cacheDigest(result)
            }
        }
    }

    private func cacheDigest(_ text: String) {
        let weekKey = digestCacheKey()
        UserDefaults.standard.set(text, forKey: weekKey)
    }

    private func loadCachedDigest() {
        let weekKey = digestCacheKey()
        weeklyDigest = UserDefaults.standard.string(forKey: weekKey)
    }

    /// Cache key based on ISO week number so digest refreshes each week.
    private func digestCacheKey() -> String {
        let week = Calendar.current.component(.weekOfYear, from: Date())
        let year = Calendar.current.component(.yearForWeekOfYear, from: Date())
        return "nibi_digest_\(year)_w\(week)"
    }

    // MARK: - Wellness Resources

    private var wellnessResourcesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Learn & Listen")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)

            ForEach(WellnessResource.todaysPicks) { resource in
                Link(destination: resource.url) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(resource.color.opacity(0.12))
                                .frame(width: 44, height: 44)
                            Image(systemName: resource.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(resource.color)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(resource.badge)
                                    .font(.system(size: 9, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(resource.color, in: Capsule())

                                Text(resource.title)
                                    .font(.system(.subheadline, design: .rounded).bold())
                                    .foregroundStyle(NibiTheme.textPrimary)
                                    .lineLimit(1)
                            }

                            Text(resource.subtitle)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(NibiTheme.textSecondary)
                                .lineLimit(2)
                        }

                        Spacer()

                        Image(systemName: "arrow.up.right")
                            .font(.caption.bold())
                            .foregroundStyle(NibiTheme.textSecondary.opacity(0.5))
                    }
                    .padding(12)
                    .background(NibiTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: Color("NibiCardShadow"), radius: 2, y: 1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Weekly Score Chart

    private var weeklyScoreChart: some View {
        let data = weeklyData
        let hasAnyData = data.contains { $0.score > 0 }

        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Weekly Overview")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)

                Spacer()

                if let avg = weeklyAverage(data) {
                    Text("Avg: \(avg)")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }

            if hasAnyData {
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(data, id: \.dateKey) { day in
                        WeeklyBar(
                            day: day,
                            isSelected: Calendar.current.isDate(day.date, inSameDayAs: store.selectedDate)
                        )
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.25)) {
                                store.selectedDate = day.date
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 160)

                if let suggestion = improvementSuggestion {
                    HStack(spacing: 8) {
                        NibiAvatarView(size: 24, mood: nil, animated: false)
                        Text(suggestion)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(NibiTheme.primary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            } else {
                Text("Start logging to see your weekly trends")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            }
        }
        .padding(20)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        .shadow(color: NibiTheme.cardShadow, radius: 8, y: 2)
    }

    private var weeklyData: [DayScore] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset -> DayScore? in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let entry = store.entry(for: date)
            let score = entry.wellnessScore
            let key = WellnessEntry.keyFor(date)
            let dayName = dayAbbreviation(for: date)
            let hasData = store.hasEntry(for: date)
            return DayScore(date: date, dateKey: key, dayName: dayName, score: score, hasData: hasData)
        }
    }

    private func weeklyAverage(_ data: [DayScore]) -> Int? {
        let scored = data.filter { $0.score > 0 }
        guard !scored.isEmpty else { return nil }
        return scored.reduce(0) { $0 + $1.score } / scored.count
    }

    private static let dayAbbreviationFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    private func dayAbbreviation(for date: Date) -> String {
        String(Self.dayAbbreviationFormatter.string(from: date).prefix(3))
    }

    private var improvementSuggestion: String? {
        let recent = store.recentEntries(days: 7)
        guard !recent.isEmpty else { return nil }

        let avgWater = recent.map(\.waterProgress).reduce(0, +) / Double(recent.count)
        let avgMovement = recent.map(\.movementProgress).reduce(0, +) / Double(recent.count)
        let avgSleep = recent.map(\.sleepProgress).reduce(0, +) / Double(recent.count)
        let avgMeals = recent.map(\.mealsProgress).reduce(0, +) / Double(recent.count)

        let areas: [(String, Double)] = [
            ("hydration", avgWater),
            ("movement", avgMovement),
            ("sleep", avgSleep),
            ("nutrition", avgMeals)
        ]

        guard let weakest = areas.min(by: { $0.1 < $1.1 }), weakest.1 < 0.7 else { return nil }

        switch weakest.0 {
        case "hydration": return "Try to drink more water next week -- you averaged \(Int(avgWater * 100))% of your goal."
        case "movement": return "A bit more movement could help -- you hit \(Int(avgMovement * 100))% of your goal this week."
        case "sleep": return "Sleep could use attention -- you averaged \(Int(avgSleep * 100))% of your goal."
        case "nutrition": return "Try to log more meals -- you hit \(Int(avgMeals * 100))% of your goal this week."
        default: return nil
        }
    }
}

// DayScore, WeeklyBar, WellnessRing, HeartBeatIcon moved to DashboardHelpers.swift

struct WeightSparkline: View {
    let points: [Double]
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let normalized = normalize(points)
            ZStack {
                Path { path in
                    guard normalized.count >= 2 else { return }
                    let stepX = geo.size.width / CGFloat(normalized.count - 1)
                    for (idx, value) in normalized.enumerated() {
                        let x = CGFloat(idx) * stepX
                        let y = (1 - value) * geo.size.height
                        if idx == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

                if let last = normalized.last, normalized.count >= 1 {
                    let x = geo.size.width
                    let y = (1 - last) * geo.size.height
                    Circle()
                        .fill(color)
                        .frame(width: 6, height: 6)
                        .position(x: x, y: y)
                }
            }
        }
    }

    private func normalize(_ values: [Double]) -> [Double] {
        guard let minV = values.min(), let maxV = values.max(), maxV > minV else {
            return values.map { _ in 0.5 }
        }
        return values.map { ($0 - minV) / (maxV - minV) }
    }
}

struct ChatDrawerView: View {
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
    @State private var scrollTick = 0

    var body: some View {
        VStack(spacing: 0) {
            drawerHeader

            Divider().opacity(0.3)

            messagesArea

            if aiService.isProcessing {
                typingIndicator
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            drawerPresetStrip
                    .opacity(isInputFocused || aiService.isProcessing || revealingMessageID != nil ? 0 : 1)
                    .frame(height: isInputFocused || aiService.isProcessing || revealingMessageID != nil ? 0 : nil, alignment: .top)
                    .clipped()
                    .animation(.easeInOut(duration: 0.2), value: isInputFocused)
                    .animation(.easeInOut(duration: 0.2), value: aiService.isProcessing)
                    .animation(.easeInOut(duration: 0.2), value: revealingMessageID)

            inputBar
        }
        .background(NibiTheme.background)
        .ignoresSafeArea(.container, edges: .bottom)
    }

    private var drawerHeader: some View {
        HStack(spacing: 10) {
            NibiAvatarView(size: 32, mood: nil, animated: false)

            Text("Chat with Nibi")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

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
                    }
                    Color.clear.frame(height: 40).id("drawerBottom")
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
                        proxy.scrollTo("drawerBottom", anchor: .bottom)
                    }
                }
            }
            .onChange(of: scrollTick) {
                DispatchQueue.main.async {
                    proxy.scrollTo("drawerBottom", anchor: .bottom)
                }
            }
        }
    }

    private var typingIndicator: some View {
        ChatTypingIndicator(mood: nil)
    }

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
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private var drawerPresetStrip: some View {
        ChatPresetStrip { text in
            inputText = text
            sendMessage()
        }
    }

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

// Shared DrawerTypingDot, DrawerThinkingLabel, DrawerRevealState moved to ChatComponents.swift

// MARK: - Card Drop Delegate

private struct CardDropDelegate: DropDelegate {
    let item: CardSlot
    @Binding var items: [CardSlot]
    @Binding var draggingItem: CardSlot?
    var onReorder: () -> Void

    func performDrop(info: DropInfo) -> Bool {
        draggingItem = nil
        onReorder()
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let dragging = draggingItem, dragging != item else { return }
        guard let fromIndex = items.firstIndex(of: dragging),
              let toIndex = items.firstIndex(of: item) else { return }
        withAnimation(.spring(duration: 0.25)) {
            items.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func validateDrop(info: DropInfo) -> Bool {
        true
    }
}

// WiggleModifier and View extensions moved to DashboardHelpers.swift

#Preview {
    DashboardView()
        .environment(WellnessStore())
        .environment(AIService())
        .environment(HeartRateService())
        .environment(CustomCardStore())
        .environment(RoutineStore())
}
