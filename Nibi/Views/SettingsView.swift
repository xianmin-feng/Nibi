import SwiftUI

struct SettingsView: View {
    @Environment(AIService.self) private var aiService
    @Environment(WellnessStore.self) private var store
    @Environment(AppearanceManager.self) private var appearance
    @State private var checkInReminder = true
    @State private var hydrationNudges = true
    @State private var movementNudges = true
    @State private var breakNudges = true
    @State private var eveningWindDown = true
    @State private var showingAPIInfo = false
    @State private var isTesting = false
    @State private var testResult: String?
    @State private var testSuccess: Bool?
    @State private var exportFormat: ExportFormat = .csv
    @State private var exportRange: ExportRange = .week
    @State private var exportFileURL: URL?
    @State private var showShareSheet = false
    @State private var isExporting = false
    @State private var showAPIKey = false
    @State private var showAPIKeyEntry = false
    @State private var apiKeyDraft = ""
    @State private var testMilestone: StreakMilestone?
    @State private var testDigest = false
    @State private var testDigestResult: String?
    @State private var testDigestLoading = false

    var body: some View {
        @Bindable var ai = aiService

        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        NibiAvatarView(size: 56)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Nibi")
                                .font(.system(.title3, design: .rounded).bold())
                                .foregroundStyle(NibiTheme.textPrimary)

                            Text("Your wellness companion")
                                .font(.subheadline)
                                .foregroundStyle(NibiTheme.textSecondary)
                        }
                    }
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 8)
                }

                Section("AI Configuration") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Provider")
                                .font(.system(.subheadline, design: .rounded))
                            Spacer()
                            Picker("", selection: $ai.provider) {
                                ForEach(LLMProvider.allCases) { p in
                                    Text(p.rawValue).tag(p)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(NibiTheme.accent)
                        }
                    }
                    .padding(.vertical, 2)
                    .onChange(of: ai.provider) {
                        ai.loadKeyForCurrentProvider()
                        if !ai.provider.availableModels.contains(ai.selectedModel) {
                            ai.selectedModel = ai.provider.defaultModel
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("API Key")
                                .font(.system(.subheadline, design: .rounded))
                            Spacer()
                            Button {
                                showingAPIInfo = true
                            } label: {
                                Text("i")
                                    .font(.system(size: 14, weight: .bold, design: .serif))
                                    .foregroundStyle(NibiTheme.textSecondary)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Circle().stroke(NibiTheme.textSecondary, lineWidth: 1.5)
                                    )
                            }
                        }

                        HStack(spacing: 8) {
                            if showAPIKey {
                                TextEditor(text: $ai.apiKey)
                                    .font(.system(.body, design: .monospaced))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .scrollContentBackground(.hidden)
                                    .frame(height: 60)
                                    .padding(4)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(NibiTheme.textSecondary.opacity(0.3), lineWidth: 1)
                                    )
                                    .overlay(alignment: .topLeading) {
                                        if ai.apiKey.isEmpty {
                                            Text(ai.provider.placeholder)
                                                .font(.system(.body, design: .monospaced))
                                                .foregroundStyle(NibiTheme.textSecondary.opacity(0.5))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 12)
                                                .allowsHitTesting(false)
                                        }
                                    }
                            } else {
                                SecureField(ai.provider.placeholder, text: $ai.apiKey)
                                    .font(.system(.body, design: .monospaced))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .frame(height: 60)
                                    .padding(4)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(NibiTheme.textSecondary.opacity(0.3), lineWidth: 1)
                                    )
                            }

                            Button {
                                showAPIKey.toggle()
                            } label: {
                                Image(systemName: showAPIKey ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(NibiTheme.textSecondary)
                                    .frame(width: 30)
                            }
                        }

                        #if DEBUG
                        Button {
                            let home = NSHomeDirectory()
                            let filePath = "\(home)/Documents/nibi_api_key.txt"
                            if let key = try? String(contentsOfFile: filePath, encoding: .utf8)
                                .trimmingCharacters(in: .whitespacesAndNewlines),
                               !key.isEmpty {
                                ai.apiKey = key
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.text")
                                    .font(.caption)
                                Text("Load from file")
                                    .font(.system(.caption, design: .rounded))
                            }
                            .foregroundStyle(NibiTheme.primary)
                        }
                        #endif

                        HStack(spacing: 4) {
                            Circle()
                                .fill(ai.apiKey.isEmpty ? Color.gray : Color.green)
                                .frame(width: 6, height: 6)
                            Text(ai.apiKey.isEmpty
                                 ? "No key — Nibi uses built-in responses."
                                 : "Connected — using \(ai.provider.rawValue).")
                                .font(.caption)
                                .foregroundStyle(ai.apiKey.isEmpty ? NibiTheme.textSecondary : NibiTheme.accent)
                        }

                        HStack {
                            Text("Model")
                                .font(.caption)
                                .foregroundStyle(NibiTheme.textSecondary)
                            Spacer()
                            Picker("", selection: $ai.selectedModel) {
                                ForEach(ai.provider.availableModels, id: \.self) { model in
                                    Text(model).tag(model)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(NibiTheme.accent)
                        }

                        Button {
                            isTesting = true
                            testResult = nil
                            testSuccess = nil
                            Task {
                                let result = await ai.testConnection()
                                isTesting = false
                                testSuccess = result.success
                                testResult = result.message
                            }
                        } label: {
                            HStack(spacing: 6) {
                                if isTesting {
                                    ProgressView().scaleEffect(0.7)
                                } else {
                                    Image(systemName: "wifi")
                                        .font(.caption)
                                }
                                Text(isTesting ? "Testing..." : "Test Connection")
                                    .font(.system(.caption, design: .rounded).bold())
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(NibiTheme.primary, in: Capsule())
                        }
                        .disabled(ai.apiKey.isEmpty || isTesting)

                        if let result = testResult {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: testSuccess == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(testSuccess == true ? .green : .red)
                                Text(result)
                                    .font(.caption)
                                    .foregroundStyle(testSuccess == true ? .green : .red)
                                    .textSelection(.enabled)
                            }
                            .padding(8)
                            .background((testSuccess == true ? Color.green : Color.red).opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }

                        if let error = ai.lastError {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                                Text(error)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                                    .textSelection(.enabled)
                            }
                            .padding(8)
                            .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Appearance") {
                    @Bindable var ap = appearance
                    Picker("Theme", selection: $ap.mode) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(NibiTheme.primary)

                    if appearance.mode == .auto {
                        HStack(spacing: 8) {
                            Image(systemName: appearance.isEveningTime ? "moon.fill" : "sun.max.fill")
                                .foregroundStyle(appearance.isEveningTime ? NibiTheme.sleep : NibiTheme.moodColor)
                            Text(appearance.isEveningTime ? "Dark mode active (8 PM – 6 AM)" : "Light mode active (6 AM – 8 PM)")
                                .font(.caption)
                                .foregroundStyle(NibiTheme.textSecondary)
                        }
                    }
                }

                Section("Notifications") {
                    Toggle(isOn: $checkInReminder) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "flame.fill", color: .orange, size: 20)
                            VStack(alignment: .leading) {
                                Text("Morning Check-In")
                                Text("9:00 AM daily")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    Toggle(isOn: $hydrationNudges) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "drop.fill", color: NibiTheme.hydration, size: 20)
                            VStack(alignment: .leading) {
                                Text("Hydration Reminders")
                                Text("Every 2 hours, 9 AM – 7 PM")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    Toggle(isOn: $movementNudges) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "figure.walk", color: NibiTheme.movement, size: 20)
                            VStack(alignment: .leading) {
                                Text("Stand Up & Move")
                                Text("Every 2 hours, 9 AM – 7 PM")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    Toggle(isOn: $breakNudges) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "brain.head.profile", color: NibiTheme.stress, size: 20)
                            VStack(alignment: .leading) {
                                Text("5-Minute Break")
                                Text("Every 2 hours, 9 AM – 7 PM")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    Toggle(isOn: $eveningWindDown) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "moon.fill", color: NibiTheme.sleep, size: 20)
                            VStack(alignment: .leading) {
                                Text("Evening Wind-Down")
                                Text("9:30 PM daily")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }
                }
                .tint(NibiTheme.primary)
                .onChange(of: checkInReminder) { updateNudges() }
                .onChange(of: hydrationNudges) { updateNudges() }
                .onChange(of: movementNudges) { updateNudges() }
                .onChange(of: breakNudges) { updateNudges() }
                .onChange(of: eveningWindDown) { updateNudges() }

                Section {
                    Button {
                        NudgeManager.shared.sendTestReminder()
                    } label: {
                        HStack(spacing: 12) {
                            NibiIcon(name: "bell.badge.fill", color: NibiTheme.primary, size: 20)
                            VStack(alignment: .leading) {
                                Text("Send Test Reminder")
                                    .foregroundStyle(NibiTheme.textPrimary)
                                Text("Fires a hydration nudge in 3 seconds")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    #if DEBUG
                    Button {
                        testMilestone = .sevenDays
                    } label: {
                        HStack(spacing: 12) {
                            NibiIcon(name: "flame.fill", color: .orange, size: 20)
                            VStack(alignment: .leading) {
                                Text("Test Streak Celebration")
                                    .foregroundStyle(NibiTheme.textPrimary)
                                Text("Shows the 7-day milestone with confetti")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }

                    Button {
                        testDigest = true
                    } label: {
                        HStack(spacing: 12) {
                            NibiIcon(name: "sparkles", color: NibiTheme.primary, size: 20)
                            VStack(alignment: .leading) {
                                Text("Test Weekly Digest")
                                    .foregroundStyle(NibiTheme.textPrimary)
                                Text("Generates a digest from your recent data")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }
                    #endif
                } header: {
                    Text("Test")
                }

                Section("Data") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            NibiIcon(name: "square.and.arrow.up", color: NibiTheme.primary, size: 20)
                            Text("Export Wellness Data")
                                .font(.system(.subheadline, design: .rounded).bold())
                        }

                        Picker("Format", selection: $exportFormat) {
                            ForEach(ExportFormat.allCases) { fmt in
                                Text(fmt.rawValue).tag(fmt)
                            }
                        }
                        .pickerStyle(.segmented)

                        Picker("Date Range", selection: $exportRange) {
                            ForEach(ExportRange.allCases) { range in
                                Text(range.rawValue).tag(range)
                            }
                        }
                        .pickerStyle(.segmented)

                        Button {
                            performExport()
                        } label: {
                            HStack {
                                if isExporting {
                                    ProgressView().tint(.white).scaleEffect(0.8)
                                } else {
                                    Image(systemName: "arrow.down.doc.fill")
                                }
                                Text(isExporting ? "Exporting..." : "Export \(exportFormat.rawValue)")
                                    .font(.system(.subheadline, design: .rounded).bold())
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(NibiTheme.primary)
                            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
                        }
                        .disabled(isExporting)
                    }
                    .padding(.vertical, 4)
                }

                Section("Reset") {
                    Button(role: .destructive) {
                        UserDefaults.standard.set(false, forKey: "nibi_onboarding_complete")
                        NotificationCenter.default.post(name: .replayOnboarding, object: nil)
                    } label: {
                        HStack(spacing: 12) {
                            NibiIcon(name: "arrow.counterclockwise", color: .red, size: 20)
                            VStack(alignment: .leading) {
                                Text("Replay Onboarding")
                                    .foregroundStyle(.red)
                                Text("Show the welcome walkthrough again")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(NibiTheme.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("About Nibi")
                            .font(.system(.subheadline, design: .rounded).bold())

                        Text("Nibi is a lightweight AI companion that combines daily wellness support with natural, emotionally aware conversation. Track your hydration, movement, sleep, stress, and mood — and chat with a companion that genuinely cares.")
                            .font(.caption)
                            .foregroundStyle(NibiTheme.textSecondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)
                }
            }
            .alert("API Key", isPresented: $showingAPIInfo) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("To enable AI-powered conversations, add your \(aiService.provider.rawValue) API key. Get one at \(aiService.provider.signupURL).\n\nEach provider's key is saved separately. Without a key, Nibi uses thoughtful built-in responses.")
            }
            .onAppear {
                loadNotificationPrefs()
            }
            .overlay {
                if let milestone = testMilestone {
                    StreakCelebrationView(milestone: milestone) {
                        testMilestone = nil
                    }
                    .transition(.opacity)
                }
            }
            .sheet(isPresented: $testDigest) {
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            if testDigestLoading {
                                HStack(spacing: 8) {
                                    ProgressView().scaleEffect(0.8)
                                    Text("Nibi is reviewing your week...")
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundStyle(NibiTheme.textSecondary)
                                }
                                .padding(.top, 20)
                            } else if let result = testDigestResult {
                                Text(result)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(NibiTheme.textPrimary)
                                    .lineSpacing(4)
                            } else if aiService.apiKey.isEmpty {
                                Text("No API key configured. Add one in AI Configuration above.")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                        .padding()
                    }
                    .navigationTitle("Weekly Digest")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Done") { testDigest = false }
                        }
                    }
                }
                .presentationDetents([.medium])
                .onAppear {
                    guard !aiService.apiKey.isEmpty else { return }
                    testDigestLoading = true
                    testDigestResult = nil
                    Task {
                        let entries = store.recentEntries(days: 7)
                        let result = await aiService.generateWeeklyDigest(entries: entries)
                        testDigestLoading = false
                        testDigestResult = result ?? "Could not generate digest. Check your API connection."
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = exportFileURL {
                    ShareSheet(activityItems: [url])
                }
            }
            .sheet(isPresented: $showAPIKeyEntry) {
                NavigationStack {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Paste or type your \(aiService.provider.rawValue) API key below:")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(NibiTheme.textSecondary)
                            .padding(.horizontal)

                        SecureField("Paste your API key", text: $apiKeyDraft)
                            .font(.system(.body, design: .monospaced))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .frame(minHeight: 44)
                            .padding(4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(NibiTheme.textSecondary.opacity(0.3), lineWidth: 1)
                            )
                            .padding(.horizontal)

                        Spacer()
                    }
                    .padding(.top)
                    .navigationTitle("API Key")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                showAPIKeyEntry = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                let trimmed = apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty {
                                    aiService.apiKey = trimmed
                                }
                                showAPIKeyEntry = false
                            }
                            .bold()
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func performExport() {
        isExporting = true
        DispatchQueue.global(qos: .userInitiated).async {
            let entries: [WellnessEntry]
            let calendar = Calendar.current
            let now = Date()

            switch exportRange {
            case .week:
                let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now))!
                entries = store.fetchEntries(from: start, to: now)
            case .month:
                let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now))!
                entries = store.fetchEntries(from: start, to: now)
            case .all:
                entries = store.fetchAllEntries()
            }

            let url: URL?
            switch exportFormat {
            case .csv:
                url = DataExportService.exportCSV(entries: entries)
            case .pdf:
                url = DataExportService.exportPDF(entries: entries)
            }

            DispatchQueue.main.async {
                isExporting = false
                if let url {
                    exportFileURL = url
                    showShareSheet = true
                }
            }
        }
    }

    private func updateNudges() {
        saveNotificationPrefs()
        NudgeManager.shared.scheduleAllNudges(
            checkInEnabled: checkInReminder,
            hydrationEnabled: hydrationNudges,
            movementEnabled: movementNudges,
            breakEnabled: breakNudges,
            eveningEnabled: eveningWindDown
        )
    }

    private func saveNotificationPrefs() {
        let defaults = UserDefaults.standard
        defaults.set(checkInReminder, forKey: "nibi_notif_checkin")
        defaults.set(hydrationNudges, forKey: "nibi_notif_hydration")
        defaults.set(movementNudges, forKey: "nibi_notif_movement")
        defaults.set(breakNudges, forKey: "nibi_notif_break")
        defaults.set(eveningWindDown, forKey: "nibi_notif_evening")
    }

    private func loadNotificationPrefs() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "nibi_notif_checkin") != nil {
            checkInReminder = defaults.bool(forKey: "nibi_notif_checkin")
            hydrationNudges = defaults.bool(forKey: "nibi_notif_hydration")
            movementNudges = defaults.bool(forKey: "nibi_notif_movement")
            breakNudges = defaults.bool(forKey: "nibi_notif_break")
            eveningWindDown = defaults.bool(forKey: "nibi_notif_evening")
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
        .environment(AIService())
        .environment(WellnessStore())
        .environment(AppearanceManager())
}
