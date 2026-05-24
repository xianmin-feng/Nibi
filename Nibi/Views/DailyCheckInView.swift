import SwiftUI

struct DailyCheckInView: View {
    @Environment(WellnessStore.self) private var store
    @Environment(HeartRateService.self) private var heartRateService
    @State private var currentStep = 0
    @State private var entry = WellnessEntry()
    @State private var showCompletion = false
    @State private var manualBPMText = ""
    @State private var forceNewCheckIn = false
    @State private var showCatchUp = false

    private let totalSteps = 9

    private var checkInDate: Date { store.selectedDate }

    private var alreadyCheckedIn: Bool {
        let _ = store.dataVersion
        return store.hasCheckedIn(for: checkInDate) && !forceNewCheckIn
    }

    private static let checkInDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f
    }()

    private var checkInDateLabel: String {
        if Calendar.current.isDateInToday(checkInDate) { return "Today" }
        if Calendar.current.isDateInYesterday(checkInDate) { return "Yesterday" }
        return Self.checkInDateFormatter.string(from: checkInDate)
    }

    var body: some View {
        NavigationStack {
            if alreadyCheckedIn {
                alreadyCheckedInView
            } else {
                checkInForm
            }
        }
        .id(WellnessEntry.keyFor(store.selectedDate))
        .onChange(of: store.selectedDate) {
            forceNewCheckIn = false
            showCompletion = false
            resetForm()
        }
        .sheet(isPresented: $showCatchUp) {
            CatchUpSheet(store: store)
        }
    }

    private var checkInForm: some View {
        VStack(spacing: 0) {
            progressBar

            TabView(selection: $currentStep) {
                moodStep.tag(0)
                sleepStep.tag(1)
                hydrationStep.tag(2)
                mealStep.tag(3)
                movementStep.tag(4)
                stressStep.tag(5)
                habitsStep.tag(6)
                heartRateStep.tag(7)
                notesStep.tag(8)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: currentStep)

            navigationButtons
        }
        .background(NibiTheme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text("Daily Check-In")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                    Text(checkInDateLabel)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                let missed = missedDaysCount
                if missed > 0 {
                    Button {
                        showCatchUp = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar.badge.clock")
                                .font(.caption)
                            Text("\(missed)")
                                .font(.system(.caption, design: .rounded).bold())
                        }
                        .foregroundStyle(NibiTheme.primary)
                    }
                }
            }
        }
        .sheet(isPresented: $showCompletion) {
            completionView
        }
    }

    private var alreadyCheckedInView: some View {
        let sel = store.entry(for: checkInDate)
        return ScrollView {
            VStack(spacing: 24) {
                Spacer().frame(height: 20)

                NibiAvatarView(size: 80, mood: sel.moodType)

                VStack(spacing: 8) {
                    Text("You've checked in!")
                        .font(.system(.title2, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textPrimary)

                    Text(checkInDateLabel)
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)

                    if let mood = sel.moodType {
                        Text(mood.encouragement)
                            .font(.subheadline)
                            .foregroundStyle(NibiTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    if let mood = sel.moodType {
                        summaryRow(icon: "heart.fill", text: "Mood: \(mood.label)", color: mood.color)
                    }
                    if sel.sleepHours > 0 {
                        summaryRow(icon: "moon.fill", text: String(format: "%.1f hours of sleep", sel.sleepHours), color: NibiTheme.sleep)
                    }
                    if sel.waterGlasses > 0 {
                        summaryRow(icon: "drop.fill", text: "\(sel.waterGlasses) glasses of water", color: NibiTheme.hydration)
                    }
                    if sel.mealsLogged > 0 {
                        summaryRow(icon: "fork.knife", text: "\(sel.mealsLogged) meals", color: NibiTheme.nutrition)
                    }
                    if sel.movementMinutes > 0 {
                        summaryRow(icon: "figure.walk", text: "\(sel.movementMinutes) min activity", color: NibiTheme.movement)
                    }
                    if sel.stressLevel > 0 {
                        summaryRow(icon: "brain.head.profile", text: "Stress: \(Int(sel.stressLevel))/10", color: NibiTheme.stress)
                    }
                    if let hr = sel.heartRateBPM {
                        summaryRow(icon: "heart.fill", text: "\(hr) BPM", color: NibiTheme.heartRate)
                    }
                    if sel.meditationMinutes > 0 {
                        summaryRow(icon: "wind", text: "\(sel.meditationMinutes) min meditation", color: NibiTheme.meditation)
                    }
                    if sel.stretchMinutes > 0 {
                        summaryRow(icon: "figure.flexibility", text: "\(sel.stretchMinutes) min stretching", color: NibiTheme.stretching)
                    }
                    if sel.readingMinutes > 0 {
                        summaryRow(icon: "book.fill", text: "\(sel.readingMinutes) min reading", color: NibiTheme.reading)
                    }
                    if sel.screenBreaks > 0 {
                        summaryRow(icon: "eye.fill", text: "\(sel.screenBreaks) screen breaks", color: NibiTheme.screenBreak)
                    }
                }
                .padding(20)
                .nibiCard()
                .padding(.horizontal, 24)

                Button {
                    forceNewCheckIn = true
                    prefillForm()
                } label: {
                    Text("Redo Check-In")
                        .font(.system(.body, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(NibiTheme.primary.opacity(0.1))
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .background(NibiTheme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text("Daily Check-In")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                    Text(checkInDateLabel)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(NibiTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Capsule()
                    .fill(step <= currentStep ? NibiTheme.primary : NibiTheme.primary.opacity(0.15))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }

    // MARK: - Step 1: Mood

    private var moodStep: some View {
        VStack(spacing: 32) {
            Spacer()

            NibiAvatarView(size: 80, mood: entry.moodType)

            VStack(spacing: 8) {
                Text("How are you feeling?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("There's no wrong answer — just be honest with yourself.")
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)

            HStack(spacing: 12) {
                ForEach(MoodType.allCases) { mood in
                    Button {
                        withAnimation(.spring(duration: 0.3)) {
                            entry.moodType = mood
                        }
                    } label: {
                        VStack(spacing: 8) {
                            NibiMoodFace(mood: mood, size: 42)
                                .scaleEffect(entry.moodType == mood ? 1.15 : 1.0)

                            Text(mood.label)
                                .font(.system(.caption, design: .rounded).bold())
                                .foregroundStyle(entry.moodType == mood ? mood.color : NibiTheme.textSecondary)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(entry.moodType == mood ? mood.color.opacity(0.15) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(entry.moodType == mood ? mood.color.opacity(0.5) : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.selection, trigger: entry.moodType)
                }
            }
            .padding(.horizontal, 16)

            Spacer()
            Spacer()
        }
    }

    // MARK: - Step 2: Sleep

    private var sleepStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.sleep) { NibiMoonShape().fill(.white) }

            VStack(spacing: 8) {
                Text("How did you sleep?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(sleepMessage)
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            VStack(spacing: 16) {
                Text(String(format: "%.1f hours", entry.sleepHours))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.sleep)

                Slider(value: $entry.sleepHours, in: 0...14, step: 0.5)
                    .tint(NibiTheme.sleep)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    private var sleepMessage: String {
        switch entry.sleepHours {
        case 0: return "Slide to log your sleep hours"
        case 0.1..<5: return "That's quite little — rest is important."
        case 5..<7: return "Not bad, but your body might want more."
        case 7..<9: return "That's a solid night of rest!"
        default: return "Wow, you really recharged!"
        }
    }

    // MARK: - Step 3: Hydration

    private var hydrationStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.hydration) { NibiDropShape().fill(.white) }

            VStack(spacing: 8) {
                Text("How much water today?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(hydrationMessage)
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            VStack(spacing: 16) {
                Text("\(entry.waterGlasses) glasses")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.hydration)

                Slider(value: Binding(
                    get: { Double(entry.waterGlasses) },
                    set: { entry.waterGlasses = Int($0) }
                ), in: 0...15, step: 1)
                    .tint(NibiTheme.hydration)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    private var hydrationMessage: String {
        switch entry.waterGlasses {
        case 0: return "Tap + to log your water intake"
        case 1...3: return "Good start — keep sipping!"
        case 4...6: return "Nice, you're staying hydrated."
        case 7...8: return "Right on target!"
        default: return "Hydration champion!"
        }
    }

    // MARK: - Step 4: Meals

    private var mealStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.nutrition) { NibiForkKnifeShape().fill(.white) }

            VStack(spacing: 8) {
                Text("How about meals?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(mealMessage)
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            VStack(spacing: 16) {
                Text("\(entry.mealsLogged) meals")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.nutrition)

                Slider(value: Binding(
                    get: { Double(entry.mealsLogged) },
                    set: { entry.mealsLogged = Int($0) }
                ), in: 0...6, step: 1)
                    .tint(NibiTheme.nutrition)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    private var mealMessage: String {
        switch entry.mealsLogged {
        case 0: return "Slide to log your meals today"
        case 1: return "That's a start — don't skip meals!"
        case 2: return "Almost there, one more to go."
        case 3: return "Three solid meals — well balanced!"
        default: return "Fueling up nicely!"
        }
    }

    // MARK: - Step 5: Movement

    private var movementStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.movement) { NibiPersonShape().fill(.white) }

            VStack(spacing: 8) {
                Text("Any movement today?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(movementMessage)
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            VStack(spacing: 16) {
                Text("\(entry.movementMinutes) min")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(NibiTheme.movement)

                Slider(value: Binding(
                    get: { Double(entry.movementMinutes) },
                    set: { entry.movementMinutes = Int($0) }
                ), in: 0...120, step: 5)
                    .tint(NibiTheme.movement)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    private var movementMessage: String {
        switch entry.movementMinutes {
        case 0: return "Slide to log your activity minutes"
        case 1...15: return "Every bit counts — nice start!"
        case 16...30: return "Great job getting moving!"
        case 31...60: return "Solid session — your body thanks you!"
        default: return "Incredible effort today!"
        }
    }

    // MARK: - Step 6: Stress

    private var stressStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: stressColor) { NibiWaveShape().fill(.white) }

            VStack(spacing: 8) {
                Text("How's your stress level?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(stressMessage)
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            VStack(spacing: 16) {
                Text("\(Int(entry.stressLevel))")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(stressColor)

                HStack {
                    Text("Calm")
                        .font(.caption)
                        .foregroundStyle(NibiTheme.textSecondary)
                    Spacer()
                    Text("Very stressed")
                        .font(.caption)
                        .foregroundStyle(NibiTheme.textSecondary)
                }
                .padding(.horizontal, 32)

                Slider(value: $entry.stressLevel, in: 1...10, step: 1)
                    .tint(stressColor)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    private var stressColor: Color {
        switch entry.stressLevel {
        case 1...3: return NibiTheme.accent
        case 4...6: return NibiTheme.moodColor
        case 7...8: return NibiTheme.secondary
        default: return Color(hex: "EF6461")
        }
    }

    private var stressMessage: String {
        switch entry.stressLevel {
        case 1...3: return "Feeling pretty relaxed — love that for you."
        case 4...6: return "Some tension, but you're managing."
        case 7...8: return "That's a lot to carry. Be gentle with yourself."
        default: return "I hear you. Let's take this one step at a time."
        }
    }

    // MARK: - Step 7: Heart Rate

    private var heartRateStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.heartRate) { NibiHeartShape().fill(.white) }

            VStack(spacing: 8) {
                Text("Heart Rate Check")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text(heartRateService.isAvailable
                     ? "Sync from Apple Health or enter manually."
                     : "Enter your heart rate manually.")
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if let bpm = entry.heartRateBPM {
                VStack(spacing: 4) {
                    Text("\(bpm)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(NibiTheme.heartRate)
                    Text("BPM")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.heartRate.opacity(0.7))
                    Text(heartRateMessage(bpm))
                        .font(.caption)
                        .foregroundStyle(NibiTheme.textSecondary)
                        .padding(.top, 4)
                }
            }

            VStack(spacing: 12) {
                if heartRateService.isAvailable {
                    Button {
                        Task {
                            await heartRateService.fetchLatestHeartRate()
                            if let bpm = heartRateService.latestBPM {
                                entry.heartRateBPM = bpm
                            }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            NibiHeartShape()
                                .fill(.white)
                                .frame(width: 16, height: 14)
                            Text(heartRateService.latestBPM != nil ? "Refresh from Health" : "Sync from Apple Health")
                        }
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(NibiTheme.heartRate)
                        .clipShape(Capsule())
                    }
                }

                HStack(spacing: 12) {
                    TextField("Enter BPM", text: $manualBPMText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .frame(width: 140)
                        .background(NibiTheme.heartRate.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .multilineTextAlignment(.center)

                    Button {
                        if let bpm = Int(manualBPMText), bpm > 30, bpm < 250 {
                            entry.heartRateBPM = bpm
                            manualBPMText = ""
                        }
                    } label: {
                        Text("Log")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.heartRate)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(NibiTheme.heartRate.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
            }

            Spacer()
            Spacer()
        }
    }

    private func heartRateMessage(_ bpm: Int) -> String {
        switch bpm {
        case ..<60: return "Nice and low — your heart is at ease."
        case 60..<80: return "Right in the sweet spot. Looking good!"
        case 80..<100: return "Normal range. Everything looks fine."
        case 100..<120: return "A bit elevated. Been active or feeling stressed?"
        default: return "That's high — take it easy and breathe."
        }
    }

    // MARK: - Step 7: Habits (Bonus Activities)

    private var habitsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer().frame(height: 16)

                StepIcon(color: NibiTheme.meditation) {
                    Image(systemName: "leaf.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white)
                }

                VStack(spacing: 8) {
                    Text("Bonus Wellness")
                        .font(.system(.title2, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textPrimary)

                    Text("Track extra activities — these boost your score!")
                        .font(.subheadline)
                        .foregroundStyle(NibiTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 16) {
                    habitCounter(
                        icon: "wind",
                        label: "Meditation (min)",
                        value: $entry.meditationMinutes,
                        color: NibiTheme.meditation,
                        max: 120,
                        step: 5
                    )

                    habitCounter(
                        icon: "figure.flexibility",
                        label: "Stretching (min)",
                        value: $entry.stretchMinutes,
                        color: NibiTheme.stretching,
                        max: 120,
                        step: 5
                    )

                    habitCounter(
                        icon: "book.fill",
                        label: "Reading (min)",
                        value: $entry.readingMinutes,
                        color: NibiTheme.reading,
                        max: 180,
                        step: 5
                    )

                    habitCounter(
                        icon: "eye.fill",
                        label: "Screen breaks",
                        value: $entry.screenBreaks,
                        color: NibiTheme.screenBreak,
                        max: 20
                    )
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 16)
            }
        }
    }

    private func habitCounter(
        icon: String,
        label: String,
        value: Binding<Int>,
        color: Color,
        max: Int,
        step: Int = 1
    ) -> some View {
        HStack(spacing: 16) {
            NibiIcon(name: icon, color: color, size: 22)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(NibiTheme.textPrimary)
            }

            Spacer()

            HStack(spacing: 16) {
                Button {
                    if value.wrappedValue > 0 {
                        value.wrappedValue -= step
                    }
                } label: {
                    CircleButton(isPlus: false, color: value.wrappedValue > 0 ? color : color.opacity(0.3))
                }

                Text("\(value.wrappedValue)")
                    .font(.system(.title3, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                    .frame(minWidth: 36)

                Button {
                    if value.wrappedValue < max {
                        value.wrappedValue += step
                    }
                } label: {
                    CircleButton(isPlus: true, color: value.wrappedValue < max ? color : color.opacity(0.3))
                }
            }
        }
        .padding(16)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    // MARK: - Step 8: Notes

    private var notesStep: some View {
        VStack(spacing: 32) {
            Spacer()

            StepIcon(color: NibiTheme.primary) { NibiPencilShape().fill(.white) }

            VStack(spacing: 8) {
                Text("Anything on your mind?")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                Text("Optional — jot down thoughts, gratitude, or anything you want to remember.")
                    .font(.subheadline)
                    .foregroundStyle(NibiTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
            }

            TextEditor(text: $entry.notes)
                .frame(height: 140)
                .padding(12)
                .scrollContentBackground(.hidden)
                .background(NibiTheme.primary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
                .padding(.horizontal, 24)

            Spacer()
            Spacer()
        }
    }

    // MARK: - Navigation

    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep > 0 {
                Button {
                    withAnimation { currentStep -= 1 }
                } label: {
                    HStack(spacing: 6) {
                        NibiChevronShape(pointsRight: false)
                            .stroke(NibiTheme.textSecondary, lineWidth: 2.5)
                            .frame(width: 10, height: 16)
                        Text("Back")
                    }
                    .font(.system(.body, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 24)
                }
            }

            Spacer()

            Button {
                if currentStep < totalSteps - 1 {
                    withAnimation { currentStep += 1 }
                } else {
                    saveCheckIn()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(currentStep < totalSteps - 1 ? "Next" : "Save Check-In")
                    if currentStep < totalSteps - 1 {
                        NibiChevronShape(pointsRight: true)
                            .stroke(.white, lineWidth: 2.5)
                            .frame(width: 10, height: 16)
                    } else {
                        NibiCheckShape()
                            .stroke(.white, lineWidth: 2.5)
                            .frame(width: 16, height: 12)
                    }
                }
                .font(.system(.body, design: .rounded).bold())
                .foregroundStyle(.white)
                .padding(.vertical, 14)
                .padding(.horizontal, 24)
                .background(NibiTheme.nibiGradient)
                .clipShape(Capsule())
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: currentStep)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }

    // MARK: - Completion

    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()

            NibiAvatarView(size: 100, mood: entry.moodType)

            VStack(spacing: 8) {
                Text("Check-in complete!")
                    .font(.system(.title2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)

                if let mood = entry.moodType {
                    Text(mood.encouragement)
                        .font(.subheadline)
                        .foregroundStyle(NibiTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                if entry.sleepHours > 0 {
                    summaryRow(icon: "moon.fill", text: String(format: "%.1f hours of sleep", entry.sleepHours), color: NibiTheme.sleep)
                }
                if entry.waterGlasses > 0 {
                    summaryRow(icon: "drop.fill", text: "\(entry.waterGlasses) glasses of water", color: NibiTheme.hydration)
                }
                if entry.mealsLogged > 0 {
                    summaryRow(icon: "fork.knife", text: "\(entry.mealsLogged) meals", color: NibiTheme.nutrition)
                }
                if entry.movementMinutes > 0 {
                    summaryRow(icon: "figure.walk", text: "\(entry.movementMinutes) min activity", color: NibiTheme.movement)
                }
                if entry.stressLevel > 0 {
                    summaryRow(icon: "brain.head.profile", text: "Stress: \(Int(entry.stressLevel))/10", color: NibiTheme.stress)
                }
                if let hr = entry.heartRateBPM {
                    summaryRow(icon: "heart.fill", text: "\(hr) BPM", color: NibiTheme.heartRate)
                }
                if entry.meditationMinutes > 0 {
                    summaryRow(icon: "wind", text: "\(entry.meditationMinutes) min meditation", color: NibiTheme.meditation)
                }
                if entry.stretchMinutes > 0 {
                    summaryRow(icon: "figure.flexibility", text: "\(entry.stretchMinutes) min stretching", color: NibiTheme.stretching)
                }
                if entry.readingMinutes > 0 {
                    summaryRow(icon: "book.fill", text: "\(entry.readingMinutes) min reading", color: NibiTheme.reading)
                }
                if entry.screenBreaks > 0 {
                    summaryRow(icon: "eye.fill", text: "\(entry.screenBreaks) screen breaks", color: NibiTheme.screenBreak)
                }
            }
            .padding(20)
            .nibiCard()
            .padding(.horizontal, 24)

            Spacer()

            Button {
                showCompletion = false
                forceNewCheckIn = false
                resetForm()
            } label: {
                Text("Done")
                    .font(.system(.body, design: .rounded).bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(NibiTheme.nibiGradient)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .background(NibiTheme.background)
        .presentationDetents([.large])
    }

    private func summaryRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            NibiIcon(name: icon, color: color, size: 16)
                .frame(width: 24)
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)
        }
    }

    private func saveCheckIn() {
        entry.date = checkInDate
        entry.dateKey = WellnessEntry.keyFor(checkInDate)
        if entry.heartRateBPM == nil, let bpm = heartRateService.latestBPM {
            entry.heartRateBPM = bpm
        }
        if let bpm = entry.heartRateBPM {
            entry.heartRateReadings.append(bpm)
        }
        store.saveCheckIn(entry)
        showCompletion = true
    }

    private var missedDaysCount: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var count = 0
        for i in 1...14 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            if !store.hasCheckedIn(for: date) { count += 1 }
        }
        return count
    }

    private func resetForm() {
        currentStep = 0
        entry = WellnessEntry()
    }

    private func prefillForm() {
        let existing = store.entry(for: checkInDate)
        currentStep = 0
        var prefilled = WellnessEntry()
        prefilled.moodType = existing.moodType
        prefilled.sleepHours = existing.sleepHours
        prefilled.waterGlasses = existing.waterGlasses
        prefilled.mealsLogged = existing.mealsLogged
        prefilled.movementMinutes = existing.movementMinutes
        prefilled.stressLevel = existing.stressLevel
        prefilled.heartRateBPM = existing.heartRateBPM
        prefilled.meditationMinutes = existing.meditationMinutes
        prefilled.stretchMinutes = existing.stretchMinutes
        prefilled.readingMinutes = existing.readingMinutes
        prefilled.screenBreaks = existing.screenBreaks
        prefilled.notes = existing.notes
        entry = prefilled
    }
}

// MARK: - Custom Drawn Icons

private struct StepIcon<Content: View>: View {
    let color: Color
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)

            content
                .frame(width: 32, height: 32)
        }
    }
}

private struct CircleButton: View {
    let isPlus: Bool
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 28, height: 28)

            RoundedRectangle(cornerRadius: 1)
                .fill(.white)
                .frame(width: 12, height: 2.5)

            if isPlus {
                RoundedRectangle(cornerRadius: 1)
                    .fill(.white)
                    .frame(width: 2.5, height: 12)
            }
        }
    }
}

// MARK: - Check-In Presets

enum CheckInPreset: String, CaseIterable, Identifiable {
    case greatDay = "Great Day"
    case okayDay = "Okay Day"
    case roughDay = "Rough Day"
    case restDay = "Rest Day"
    case activeDay = "Active Day"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .greatDay: "sun.max.fill"
        case .okayDay: "cloud.sun.fill"
        case .roughDay: "cloud.rain.fill"
        case .restDay: "bed.double.fill"
        case .activeDay: "figure.run"
        }
    }

    var color: Color {
        switch self {
        case .greatDay: Color(hex: "6DD5B8")
        case .okayDay: Color(hex: "FFD166")
        case .roughDay: Color(hex: "EF6461")
        case .restDay: Color(hex: "A78BFA")
        case .activeDay: Color(hex: "5BB8F5")
        }
    }

    var subtitle: String {
        switch self {
        case .greatDay: "Good mood, slept well, stayed active"
        case .okayDay: "Average day, nothing special"
        case .roughDay: "Low energy, stressed, not great"
        case .restDay: "Lots of sleep, light day, recovery"
        case .activeDay: "Big workout, good food, high energy"
        }
    }

    func apply(to entry: inout WellnessEntry) {
        switch self {
        case .greatDay:
            entry.moodType = .great
            entry.sleepHours = 8
            entry.waterGlasses = 8
            entry.mealsLogged = 3
            entry.movementMinutes = 30
            entry.stressLevel = 2
        case .okayDay:
            entry.moodType = .okay
            entry.sleepHours = 7
            entry.waterGlasses = 5
            entry.mealsLogged = 3
            entry.movementMinutes = 15
            entry.stressLevel = 5
        case .roughDay:
            entry.moodType = .rough
            entry.sleepHours = 5.5
            entry.waterGlasses = 3
            entry.mealsLogged = 2
            entry.movementMinutes = 0
            entry.stressLevel = 8
        case .restDay:
            entry.moodType = .good
            entry.sleepHours = 9.5
            entry.waterGlasses = 6
            entry.mealsLogged = 3
            entry.movementMinutes = 10
            entry.stressLevel = 2
        case .activeDay:
            entry.moodType = .great
            entry.sleepHours = 7.5
            entry.waterGlasses = 10
            entry.mealsLogged = 4
            entry.movementMinutes = 60
            entry.stressLevel = 3
        }
    }
}

// MARK: - Catch-Up Sheet

struct CatchUpSheet: View {
    let store: WellnessStore
    @Environment(\.dismiss) private var dismiss
    @State private var missedDays: [Date] = []
    @State private var selectedPresets: [String: CheckInPreset] = [:]
    @State private var savedCount = 0

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f
    }()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Catch Up on Missed Days")
                            .font(.system(.title3, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)

                        Text("Pick a preset for each day, or skip the ones you don't remember. You can always go back and edit from the dashboard.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(.horizontal)

                    // Preset legend
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(CheckInPreset.allCases) { preset in
                                HStack(spacing: 4) {
                                    Image(systemName: preset.icon)
                                        .font(.caption2)
                                        .foregroundStyle(preset.color)
                                    Text(preset.rawValue)
                                        .font(.system(.caption2, design: .rounded).bold())
                                        .foregroundStyle(NibiTheme.textSecondary)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(preset.color.opacity(0.1), in: Capsule())
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Day list
                    VStack(spacing: 10) {
                        ForEach(missedDays, id: \.self) { date in
                            let key = WellnessEntry.keyFor(date)
                            let selected = selectedPresets[key]

                            VStack(spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(Self.dayFormatter.string(from: date))
                                            .font(.system(.subheadline, design: .rounded).bold())
                                            .foregroundStyle(NibiTheme.textPrimary)

                                        if let preset = selected {
                                            Text(preset.subtitle)
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundStyle(preset.color)
                                        } else {
                                            Text("No preset selected")
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundStyle(NibiTheme.textSecondary)
                                        }
                                    }

                                    Spacer()

                                    if selected != nil {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(NibiTheme.primary)
                                    }
                                }

                                // Preset buttons
                                HStack(spacing: 6) {
                                    ForEach(CheckInPreset.allCases) { preset in
                                        Button {
                                            if selectedPresets[key] == preset {
                                                selectedPresets.removeValue(forKey: key)
                                            } else {
                                                selectedPresets[key] = preset
                                            }
                                        } label: {
                                            VStack(spacing: 3) {
                                                Image(systemName: preset.icon)
                                                    .font(.system(size: 16))
                                                Text(preset.rawValue.split(separator: " ").first ?? "")
                                                    .font(.system(size: 9, weight: .medium, design: .rounded))
                                            }
                                            .foregroundStyle(selected == preset ? .white : preset.color)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(
                                                selected == preset ? preset.color : preset.color.opacity(0.1),
                                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            )
                                        }
                                    }
                                }
                            }
                            .padding(12)
                            .background(NibiTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    .padding(.horizontal)

                    // Save button
                    if !selectedPresets.isEmpty {
                        Button {
                            saveCatchUp()
                        } label: {
                            Text("Save \(selectedPresets.count) \(selectedPresets.count == 1 ? "Day" : "Days")")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NibiTheme.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(NibiTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .overlay {
                if savedCount > 0 {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(NibiTheme.primary)
                        Text("Caught up \(savedCount) \(savedCount == 1 ? "day" : "days")!")
                            .font(.system(.title3, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)
                    }
                    .padding(32)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    .transition(.scale.combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
                }
            }
            .onAppear {
                loadMissedDays()
            }
        }
    }

    private func loadMissedDays() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var days: [Date] = []
        for i in 1...14 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            if !store.hasCheckedIn(for: date) {
                days.append(date)
            }
        }
        missedDays = days
    }

    private func saveCatchUp() {
        for (key, preset) in selectedPresets {
            guard let date = missedDays.first(where: { WellnessEntry.keyFor($0) == key }) else { continue }
            var entry = WellnessEntry(date: date)
            preset.apply(to: &entry)
            entry.dateKey = key
            store.saveCheckIn(entry)
        }
        withAnimation(.spring(duration: 0.4)) {
            savedCount = selectedPresets.count
        }
    }
}

#Preview {
    DailyCheckInView()
        .environment(WellnessStore())
        .environment(HeartRateService())
}
