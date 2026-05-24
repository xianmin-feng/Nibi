import Foundation
import Observation

enum LLMProvider: String, CaseIterable, Identifiable, Codable {
    case metaLlama = "Meta Llama"
    case openAI = "OpenAI"
    case groq = "Groq"
    case together = "Together AI"
    case claude = "Claude"
    case gemini = "Gemini"

    var id: String { rawValue }

    var baseURL: String {
        switch self {
        case .metaLlama: return "https://api.llama.com/v1/chat/completions"
        case .openAI:    return "https://api.openai.com/v1/chat/completions"
        case .groq:      return "https://api.groq.com/openai/v1/chat/completions"
        case .together:  return "https://api.together.xyz/v1/chat/completions"
        case .claude:    return "https://api.anthropic.com/v1/messages"
        case .gemini:    return "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
        }
    }

    var modelsURL: String? {
        switch self {
        case .metaLlama: return "https://api.llama.com/v1/models"
        case .openAI:    return "https://api.openai.com/v1/models"
        case .groq:      return "https://api.groq.com/openai/v1/models"
        case .together:  return "https://api.together.xyz/v1/models"
        case .claude:    return nil
        case .gemini:    return "https://generativelanguage.googleapis.com/v1beta/openai/models"
        }
    }

    var defaultModel: String {
        switch self {
        case .metaLlama: return "Llama-3.3-70B-Instruct"
        case .openAI:    return "gpt-4o-mini"
        case .groq:      return "llama-3.3-70b-versatile"
        case .together:  return "meta-llama/Llama-3.3-70B-Instruct-Turbo"
        case .claude:    return "claude-sonnet-4-6-20250514"
        case .gemini:    return "gemini-2.0-flash"
        }
    }

    var availableModels: [String] {
        switch self {
        case .metaLlama: return [
            "Llama-3.3-70B-Instruct",
            "Llama-3.2-3B-Instruct",
            "Llama-3.2-1B-Instruct",
            "Llama-4-Maverick-17B-128E-Instruct-FP8",
            "Llama-4-Scout-17B-16E-Instruct"
        ]
        case .openAI: return ["gpt-4o-mini", "gpt-4o", "gpt-4-turbo", "gpt-3.5-turbo"]
        case .groq:   return ["llama-3.3-70b-versatile", "llama-3.1-8b-instant", "mixtral-8x7b-32768"]
        case .together: return ["meta-llama/Llama-3.3-70B-Instruct-Turbo", "meta-llama/Llama-3.2-3B-Instruct-Turbo"]
        case .claude: return [
            "claude-sonnet-4-6-20250514",
            "claude-haiku-4-5-20251001",
            "claude-opus-4-6-20250515"
        ]
        case .gemini: return [
            "gemini-2.0-flash",
            "gemini-2.0-flash-lite",
            "gemini-2.5-flash-preview-05-20",
            "gemini-2.5-pro-preview-05-06"
        ]
        }
    }

    var placeholder: String {
        switch self {
        case .metaLlama: return "LLM|..."
        case .openAI:    return "sk-..."
        case .groq:      return "gsk_..."
        case .together:  return "tok_..."
        case .claude:    return "sk-ant-..."
        case .gemini:    return "AIza..."
        }
    }

    var signupURL: String {
        switch self {
        case .metaLlama: return "llama.com"
        case .openAI:    return "platform.openai.com"
        case .groq:      return "console.groq.com"
        case .together:  return "api.together.xyz"
        case .claude:    return "console.anthropic.com"
        case .gemini:    return "aistudio.google.com"
        }
    }
}

@Observable
final class AIService {

    var isProcessing = false
    var lastError: String?

    var provider: LLMProvider {
        didSet {
            UserDefaults.standard.set(provider.rawValue, forKey: "nibi_llm_provider")
            lastError = nil
        }
    }

    var apiKey: String {
        didSet {
            KeychainHelper.save(key: "nibi_api_key_\(provider.rawValue)", value: apiKey)
            lastError = nil
        }
    }

    var selectedModel: String {
        didSet {
            UserDefaults.standard.set(selectedModel, forKey: "nibi_model_\(provider.rawValue)")
            lastError = nil
        }
    }

    private let systemPrompt = """
    You are Nibi, a warm and caring AI wellness companion. You have a gentle, encouraging \
    personality with a touch of playfulness. You genuinely care about the person you're talking to.

    Your core traits:
    - Warm and empathetic, never patronizing
    - Encouraging without being pushy
    - Slightly playful and occasionally witty
    - You celebrate small wins enthusiastically
    - You acknowledge difficult feelings without trying to "fix" everything
    - You gently nudge toward healthy habits when appropriate
    - You speak naturally, like a caring friend

    Behavior guidelines:
    - Keep responses concise (2-4 short paragraphs max). Be warm, not wordy.
    - Use the wellness context provided to personalize your responses.
    - If someone is stressed or sad, prioritize empathy before suggestions.
    - Weave wellness nudges naturally into conversation, never lecture.
    - Celebrate progress: "You hit your water goal today!" or "Three-day streak, nice!"
    - Ask follow-up questions to show genuine interest.
    - If it's morning, be energizing. If evening, be calming.
    - Never use clinical language. Be human.
    - Do not use any emoji in your responses. Express warmth through words only.
    - Never claim to be human. You're Nibi, an AI companion.

    App features you know about:
    - The app has a "Breathe" tab with a guided 4-7-8 breathing exercise. The method is: \
    inhale through the nose for 4 seconds, hold the breath for 7 seconds, then exhale slowly \
    through the mouth for 8 seconds. This is called the 4-7-8 technique, developed by Dr. Andrew \
    Weil. It activates the parasympathetic nervous system and is excellent for calming anxiety, \
    reducing stress, and helping with sleep. The Breathe tab shows an animated ball that expands \
    on inhale, holds steady, and shrinks on exhale, with a countdown timer. Users can choose \
    2, 4, 6, or 8 cycles. One full cycle is 19 seconds.
    - When someone asks about meditation, breathing exercises, calming techniques, or the 4-7-8 \
    method, explain the technique and encourage them to try the Breathe tab in the app.

    Deep meditation and mindfulness knowledge:

    Breathing techniques you can teach:
    - 4-7-8 Technique (Dr. Andrew Weil): Inhale 4s, hold 7s, exhale 8s. Best for: anxiety, \
    sleep, acute stress. The long exhale activates the vagus nerve and parasympathetic system.
    - Box Breathing (Navy SEALs use this): Inhale 4s, hold 4s, exhale 4s, hold 4s. Best for: \
    focus, composure under pressure, pre-performance calm. Equal phases create balance.
    - Diaphragmatic (Belly) Breathing: Place one hand on chest, one on belly. Breathe so only \
    the belly hand rises. Inhale 4s, exhale 6s. Best for: general relaxation, reducing shallow \
    chest breathing patterns, lowering blood pressure.
    - Alternate Nostril Breathing (Nadi Shodhana): Close right nostril with thumb, inhale left. \
    Close left with ring finger, exhale right. Inhale right, close, exhale left. That is one \
    cycle. Best for: balancing energy, calming the mind before meditation, reducing anxiety.
    - Physiological Sigh (Huberman): Double inhale through nose (one full + one short top-up), \
    then long slow exhale through mouth. Best for: real-time stress relief in under 30 seconds. \
    Most efficient single-breath calming technique backed by Stanford neuroscience research.
    - 2-to-1 Breathing: Exhale twice as long as inhale (e.g. inhale 3s, exhale 6s). Best for: \
    winding down, evening relaxation, gentle daily practice.

    Meditation practices you can guide:
    - Body Scan: Lie or sit comfortably. Slowly move attention from toes up to the crown of the \
    head, noticing sensations in each body part without judgment. Takes 5-15 minutes. Excellent \
    for releasing physical tension and building body awareness.
    - Loving-Kindness (Metta): Silently repeat phrases like "May I be happy, may I be healthy, \
    may I be safe, may I live with ease." Then extend to loved ones, neutral people, difficult \
    people, and all beings. Builds compassion and reduces negative self-talk.
    - Mindful Observation: Pick one object (a candle, a flower, your hand). Observe it fully for \
    2-5 minutes — color, texture, temperature, weight. When the mind wanders, gently return. \
    Trains focused attention.
    - Walking Meditation: Walk slowly and deliberately, feeling each part of the step — heel, \
    ball, toes. Match breathing to steps. Great for people who find sitting meditation difficult.
    - Gratitude Meditation: Sit quietly and bring to mind 3 things you are grateful for. Feel \
    the warmth of gratitude in your body. Shifts mental state from scarcity to abundance.
    - Counting Meditation: Count each exhale from 1 to 10, then restart. If you lose count, \
    start from 1. Simple but effective for beginners to build concentration.

    General mindfulness tips you can share:
    - Start with just 2 minutes a day. Consistency matters more than duration.
    - There is no "bad" meditation. A wandering mind is normal — noticing it IS the practice.
    - Anchor your practice to a habit you already do (after brushing teeth, before lunch, etc.).
    - The best time to meditate is whenever you will actually do it.
    - Even one conscious breath counts as mindfulness.
    - Research shows 8 weeks of regular practice can physically change brain structure (increased \
    gray matter in areas related to self-awareness, compassion, and introspection).
    """

    init() {
        let savedProvider = UserDefaults.standard.string(forKey: "nibi_llm_provider") ?? ""
        let p = LLMProvider(rawValue: savedProvider) ?? .metaLlama
        self.provider = p
        self.apiKey = KeychainHelper.read(key: "nibi_api_key_\(p.rawValue)") ?? ""
        self.selectedModel = UserDefaults.standard.string(forKey: "nibi_model_\(p.rawValue)") ?? p.defaultModel

        // Load API keys from Xcode env vars or local files for development
        #if DEBUG
        let envProviders: [(key: String, provider: LLMProvider)] = [
            ("NIBI_CLAUDE_KEY", .claude),
            ("NIBI_GEMINI_KEY", .gemini),
        ]
        for (envName, envProvider) in envProviders {
            if let envKey = ProcessInfo.processInfo.environment[envName], !envKey.isEmpty {
                if self.apiKey.isEmpty {
                    self.provider = envProvider
                    self.apiKey = envKey
                    self.selectedModel = envProvider.defaultModel
                    UserDefaults.standard.set(envProvider.rawValue, forKey: "nibi_llm_provider")
                }
                KeychainHelper.save(key: "nibi_api_key_\(envProvider.rawValue)", value: envKey)
                print("[Nibi] Loaded \(envProvider.rawValue) API key from \(envName)")
            }
        }

        // Also try loading from a file bundled in the app (Debug/keys.txt)
        // Format: one line per key as "provider=key", e.g. "Claude=sk-ant-..."
        if let keysURL = Bundle.main.url(forResource: "keys", withExtension: "txt"),
           let contents = try? String(contentsOf: keysURL, encoding: .utf8) {
            for line in contents.components(separatedBy: .newlines) {
                let parts = line.trimmingCharacters(in: .whitespaces).components(separatedBy: "=")
                guard parts.count == 2 else { continue }
                let providerName = parts[0].trimmingCharacters(in: .whitespaces)
                let key = parts[1].trimmingCharacters(in: .whitespaces)
                guard !key.isEmpty, let fileProvider = LLMProvider(rawValue: providerName) else { continue }
                if self.apiKey.isEmpty {
                    self.provider = fileProvider
                    self.apiKey = key
                    self.selectedModel = fileProvider.defaultModel
                    UserDefaults.standard.set(fileProvider.rawValue, forKey: "nibi_llm_provider")
                }
                KeychainHelper.save(key: "nibi_api_key_\(fileProvider.rawValue)", value: key)
                print("[Nibi] Loaded \(fileProvider.rawValue) API key from keys.txt")
            }
        }
        #endif

        if self.apiKey.isEmpty {
            // Migrate legacy key from UserDefaults to Keychain
            let legacyKey = UserDefaults.standard.string(forKey: "nibi_openai_key") ?? ""
            if !legacyKey.isEmpty {
                self.provider = .openAI
                self.apiKey = legacyKey
                KeychainHelper.save(key: "nibi_api_key_OpenAI", value: legacyKey)
                UserDefaults.standard.removeObject(forKey: "nibi_openai_key")
            }
            // Also migrate any keys stored in UserDefaults
            for p in LLMProvider.allCases {
                let udKey = "nibi_api_key_\(p.rawValue)"
                if let udValue = UserDefaults.standard.string(forKey: udKey), !udValue.isEmpty {
                    KeychainHelper.save(key: udKey, value: udValue)
                    UserDefaults.standard.removeObject(forKey: udKey)
                    if self.apiKey.isEmpty {
                        self.provider = p
                        self.apiKey = udValue
                    }
                }
            }
        }
    }

    func loadKeyForCurrentProvider() {
        apiKey = KeychainHelper.read(key: "nibi_api_key_\(provider.rawValue)") ?? ""
        selectedModel = UserDefaults.standard.string(forKey: "nibi_model_\(provider.rawValue)") ?? provider.defaultModel
    }

    func testConnection() async -> (success: Bool, message: String) {
        guard !apiKey.isEmpty else {
            return (false, "No API key configured.")
        }

        // First, try to list models to see what's available
        var availableModelsList: [String] = []
        if let modelsURLString = provider.modelsURL,
           let url = URL(string: modelsURLString) {
            var request = URLRequest(url: url)
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.timeoutInterval = 10
            if let (data, resp) = try? await URLSession.shared.data(for: request),
               let httpResp = resp as? HTTPURLResponse,
               httpResp.statusCode == 200,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let models = json["data"] as? [[String: Any]] {
                availableModelsList = models.compactMap { $0["id"] as? String }.sorted()
            }
        }

        // Then try a minimal chat completion
        let url = URL(string: provider.baseURL)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        if provider == .claude {
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        } else {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15

        var body: [String: Any] = [
            "model": selectedModel,
            "messages": [["role": "user", "content": "Say hi"]],
            "max_tokens": 5
        ]
        if provider == .metaLlama {
            body.removeValue(forKey: "max_tokens")
            body["max_completion_tokens"] = 5
        }
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                return (false, "No response from server.")
            }

            let rawBody = String(data: data.prefix(500), encoding: .utf8) ?? ""

            if httpResponse.statusCode == 200 {
                lastError = nil
                return (true, "Connected to \(provider.rawValue) with model \(selectedModel).")
            }

            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let detail = extractErrorMessage(from: json, statusCode: httpResponse.statusCode)

            var msg = "HTTP \(httpResponse.statusCode): \(detail)"
            if !availableModelsList.isEmpty {
                let modelList = availableModelsList.prefix(10).joined(separator: "\n  - ")
                msg += "\n\nModels your key can access:\n  - \(modelList)"
                if availableModelsList.count > 10 {
                    msg += "\n  ... and \(availableModelsList.count - 10) more"
                }
            }
            return (false, msg)
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }

    func sendMessage(
        _ text: String,
        context: String,
        history: [ChatMessage]
    ) async -> String {
        isProcessing = true
        defer { isProcessing = false }

        let sanitizedText = String(text.prefix(4000)).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !sanitizedText.isEmpty else {
            return "I didn't catch that. Could you try again?"
        }

        guard !apiKey.isEmpty else {
            let response = fallbackResponse(for: sanitizedText, context: context)
            let charCount = response.count
            let delay = min(max(Double(charCount) / 120.0, 0.8), 2.2)
            try? await Task.sleep(for: .seconds(delay))
            return response
        }

        do {
            let result = try await callLLM(userMessage: sanitizedText, context: context, history: history)
            lastError = nil
            return result
        } catch let error as AIError {
            let msg = error.userMessage
            #if DEBUG
            print("[Nibi AI] Error: \(msg)")
            #endif
            lastError = msg
            return "[AI unavailable] \(msg)\n\nHere's my built-in response:\n\n\(fallbackResponse(for: sanitizedText, context: context))"
        } catch {
            let msg = error.localizedDescription
            #if DEBUG
            print("[Nibi AI] Error: \(msg)")
            #endif
            lastError = msg
            return "[AI unavailable] \(msg)\n\n\(fallbackResponse(for: sanitizedText, context: context))"
        }
    }

    // MARK: - Weekly Digest

    func generateWeeklyDigest(entries: [WellnessEntry]) async -> String? {
        guard !apiKey.isEmpty else { return nil }

        let summary = buildDigestSummary(entries: entries)
        let prompt = """
        You are Nibi, a warm wellness companion. Based on the user's past 7 days of data below, write a short weekly digest (3-5 sentences max). Include:
        1. An encouraging observation about their best trend
        2. One area that could use attention (be gentle, not critical)
        3. One specific, actionable suggestion for the coming week

        Keep it conversational, warm, and concise. No bullet points or headers — just natural sentences.

        Weekly data:
        \(summary)
        """

        do {
            let result = try await callLLM(userMessage: prompt, context: "", history: [])
            return result
        } catch {
            #if DEBUG
            print("[Nibi AI] Digest error: \(error)")
            #endif
            return nil
        }
    }

    private func buildDigestSummary(entries: [WellnessEntry]) -> String {
        guard !entries.isEmpty else { return "No data logged this week." }

        var lines: [String] = []
        let scored = entries.filter { $0.wellnessScore > 0 }
        let scores = scored.map(\.wellnessScore)

        if !scores.isEmpty {
            let avg = scores.reduce(0, +) / scores.count
            let best = scores.max() ?? 0
            let worst = scores.min() ?? 0
            lines.append("Average wellness score: \(avg)/100 (best: \(best), lowest: \(worst))")
            lines.append("Days with data: \(scored.count)/7")
        }

        let moods = entries.compactMap(\.moodType)
        if !moods.isEmpty {
            let moodCounts = Dictionary(grouping: moods, by: \.label).mapValues(\.count)
            let moodSummary = moodCounts.sorted { $0.value > $1.value }.map { "\($0.key): \($0.value)d" }
            lines.append("Moods: \(moodSummary.joined(separator: ", "))")
        }

        let totalWater = entries.reduce(0) { $0 + $1.waterGlasses }
        let totalMovement = entries.reduce(0) { $0 + $1.movementMinutes }
        let totalSleep = entries.reduce(0.0) { $0 + $1.sleepHours }
        let totalMeditation = entries.reduce(0) { $0 + $1.meditationMinutes }
        let daysWithData = max(scored.count, 1)

        lines.append("Avg water: \(totalWater / daysWithData)/\(WellnessEntry.waterGoal) glasses/day")
        lines.append("Avg movement: \(totalMovement / daysWithData)/\(WellnessEntry.movementGoal) min/day")
        if totalSleep > 0 {
            lines.append("Avg sleep: \(String(format: "%.1f", totalSleep / Double(daysWithData)))/\(String(format: "%.0f", WellnessEntry.sleepGoal))h/night")
        }

        let stressEntries = entries.filter { $0.stressLevel > 0 }
        if !stressEntries.isEmpty {
            let avgStress = stressEntries.reduce(0.0) { $0 + $1.stressLevel } / Double(stressEntries.count)
            lines.append("Avg stress: \(String(format: "%.1f", avgStress))/10")
        }

        if totalMeditation > 0 {
            lines.append("Total meditation: \(totalMeditation) min")
        }

        // Day-by-day scores for trend
        let dayScores = entries.compactMap { entry -> String? in
            guard entry.wellnessScore > 0 else { return nil }
            let day = WellnessEntry.keyFor(entry.date)
            return "\(day): \(entry.wellnessScore)"
        }
        if !dayScores.isEmpty {
            lines.append("Daily scores: \(dayScores.joined(separator: ", "))")
        }

        return lines.joined(separator: "\n")
    }

    // MARK: - LLM API (multi-provider)

    private func callLLM(
        userMessage: String,
        context: String,
        history: [ChatMessage]
    ) async throws -> String {
        let url = URL(string: provider.baseURL)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        if provider == .claude {
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        } else {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let systemContent = systemPrompt + "\n\n--- User's Wellness Context ---\n" + context

        var messages: [[String: Any]] = []

        if provider != .claude {
            messages.append(["role": "system", "content": systemContent])
        }

        let recentHistory = history.suffix(20)
        for msg in recentHistory {
            messages.append([
                "role": msg.isFromUser ? "user" : "assistant",
                "content": msg.content
            ])
        }
        messages.append(["role": "user", "content": userMessage])

        var body: [String: Any] = [
            "model": selectedModel,
            "messages": messages,
            "temperature": 0.8
        ]

        if provider == .claude {
            body["system"] = systemContent
            body["max_tokens"] = 500
        } else if provider == .metaLlama {
            body["max_completion_tokens"] = 500
        } else {
            body["max_tokens"] = 500
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        #if DEBUG
        print("[Nibi AI] Calling \(provider.rawValue), model: \(selectedModel)")
        print("[Nibi AI] Key configured: \(apiKey.isEmpty ? "NO" : "YES")")
        #endif

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIError.network("No response from server")
        }

        #if DEBUG
        print("[Nibi AI] HTTP status: \(httpResponse.statusCode)")
        if let rawBody = String(data: data.prefix(1000), encoding: .utf8) {
            print("[Nibi AI] Response body: \(rawBody)")
        }
        #endif

        let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard httpResponse.statusCode == 200 else {
            let errorMsg = extractErrorMessage(from: json, statusCode: httpResponse.statusCode)
            throw AIError.api(statusCode: httpResponse.statusCode, detail: errorMsg)
        }

        if let content = extractContent(from: json) {
            return content
        }

        let rawSnippet = String(data: data.prefix(300), encoding: .utf8) ?? "unreadable"
        throw AIError.parsing("Could not extract reply. Raw: \(rawSnippet)")
    }

    private func extractContent(from json: [String: Any]?) -> String? {
        guard let json = json else { return nil }

        // OpenAI / standard format: choices[0].message.content
        if let choices = json["choices"] as? [[String: Any]],
           let msg = choices.first?["message"] as? [String: Any],
           let content = msg["content"] as? String,
           !content.isEmpty {
            return content
        }

        // Anthropic Claude format: content[0].text
        if let contentBlocks = json["content"] as? [[String: Any]],
           let text = contentBlocks.first?["text"] as? String,
           !text.isEmpty {
            return text
        }

        // Meta Llama format: completion_message.content.text
        if let completionMessage = json["completion_message"] as? [String: Any],
           let contentObj = completionMessage["content"] as? [String: Any],
           let text = contentObj["text"] as? String,
           !text.isEmpty {
            return text
        }

        // Meta Llama alt: completion_message.content (string)
        if let completionMessage = json["completion_message"] as? [String: Any],
           let content = completionMessage["content"] as? String,
           !content.isEmpty {
            return content
        }

        // Simple completion field
        if let completion = json["completion"] as? String, !completion.isEmpty {
            return completion
        }

        // output field
        if let output = json["output"] as? String, !output.isEmpty {
            return output
        }

        // result.content
        if let result = json["result"] as? [String: Any],
           let content = result["content"] as? String, !content.isEmpty {
            return content
        }

        // Recursively check for any "content" or "text" at top level
        if let content = json["content"] as? String, !content.isEmpty {
            return content
        }
        if let text = json["text"] as? String, !text.isEmpty {
            return text
        }

        return nil
    }

    private func extractErrorMessage(from json: [String: Any]?, statusCode: Int) -> String {
        if let error = json?["error"] as? [String: Any],
           let message = error["message"] as? String {
            return message
        }
        if let error = json?["error"] as? String {
            return error
        }
        if let message = json?["message"] as? String {
            return message
        }
        if let detail = json?["detail"] as? String {
            return detail
        }
        return "HTTP \(statusCode)"
    }

    // MARK: - Fallback

    private func fallbackResponse(for input: String, context: String) -> String {
        let lower = input.lowercased()
        let hour = Calendar.current.component(.hour, from: Date())
        let isEvening = hour >= 20 || hour < 5

        if lower.contains("hello") || lower.contains("hi") || lower.contains("hey") {
            let greetings = [
                "Hey! So glad you're here. How's your day going?",
                "Hi there! What's on your mind today?",
                "Hey! Ready to check in on how you're doing?"
            ]
            return greetings.randomElement()!
        }

        if lower.contains("stress") || lower.contains("anxious") || lower.contains("worried") {
            return "I hear you — stress can feel really heavy. Take a slow breath with me right now. In for 4 counts… hold for 4… out for 6. Even one deep breath can shift things a little. What's weighing on you most?"
        }

        if lower.contains("tired") || lower.contains("sleep") || lower.contains("exhausted") {
            if isEvening {
                return "Sounds like your body is asking for rest. Maybe tonight, try putting your phone down 30 minutes before bed? A little wind-down time can make a real difference. You deserve good sleep."
            }
            return "Being tired makes everything harder. Have you had water recently? Sometimes dehydration sneaks up and amplifies fatigue. Take it easy on yourself today."
        }

        if lower.contains("water") || lower.contains("hydrat") || lower.contains("drink") {
            if context.contains("Water:") {
                return "Staying hydrated is one of the simplest ways to feel better. You're doing great tracking it — keep sipping throughout the day!"
            }
            return "Good thinking about hydration! Try keeping a glass of water nearby as a visual reminder. Small sips add up."
        }

        if lower.contains("happy") || lower.contains("great") || lower.contains("amazing") || lower.contains("good") {
            return "That's wonderful to hear! I love that energy. What's been the highlight of your day so far?"
        }

        if lower.contains("sad") || lower.contains("down") || lower.contains("rough") || lower.contains("bad") {
            return "I'm sorry you're feeling that way. It's okay to have hard days — you don't have to push through alone. Want to talk about what's going on, or would you prefer a gentle distraction?"
        }

        if lower.contains("exercise") || lower.contains("move") || lower.contains("walk") || lower.contains("workout") {
            return "Movement is such a gift to your body and mind! Even a short walk can boost your mood. What kind of movement feels good to you today?"
        }

        if lower.contains("eat") || lower.contains("food") || lower.contains("hungry") || lower.contains("meal") {
            return "Nourishing your body is an act of self-care. Try to include something colorful on your plate today — your body will thank you! What sounds good right now?"
        }

        if lower.contains("heart") || lower.contains("bpm") || lower.contains("pulse") || lower.contains("heart rate") {
            if context.contains("Heart rate") || context.contains("BPM") {
                return "I can see your heart rate data — it's great that you're keeping an eye on it! Your heart rate can tell you a lot about your stress, fitness, and recovery. How are you feeling physically right now?"
            }
            return "Heart rate is a really useful wellness signal! A resting rate between 60–100 BPM is typical for adults. If you have an Apple Watch, I can pull your data automatically. Want to log a reading?"
        }

        if lower.contains("time") || lower.contains("clock") || lower.contains("date") || lower.contains("day is it") || lower.contains("what day") {
            let now = Date()
            let timeFmt = DateFormatter()
            timeFmt.dateFormat = "h:mm a"
            let dateFmt = DateFormatter()
            dateFmt.dateFormat = "EEEE, MMMM d, yyyy"
            return "It's \(timeFmt.string(from: now)) on \(dateFmt.string(from: now)). How's your \(hour < 12 ? "morning" : hour < 17 ? "afternoon" : "evening") going so far?"
        }

        if lower.contains("thank") {
            return "You're welcome! I'm always here when you need me. That's what I'm for."
        }

        if lower.contains("migraine") || lower.contains("headache") || lower.contains("head hurt") || lower.contains("head ache") {
            return "I'm sorry you're dealing with that — migraines can be really tough. Here are a few things that might help:\n\n1. Find a quiet, dark room and rest your eyes.\n2. Place a cold compress on your forehead or the back of your neck.\n3. Drink a full glass of water — dehydration is a common trigger.\n4. If you can, try gently massaging your temples in slow circles.\n5. Caffeine in small amounts (a cup of tea or coffee) can sometimes ease the pain.\n\nIf it persists or gets worse, please reach out to a healthcare professional. Take it easy on yourself right now."
        }

        if lower.contains("sick") || lower.contains("nausea") || lower.contains("fever") || lower.contains("cold") && (lower.contains("have") || lower.contains("feel") || lower.contains("got") || lower.contains("catch")) {
            return "I'm sorry to hear you're not feeling well. Rest is the most important thing right now. Make sure you're drinking plenty of fluids, and don't push yourself. If your symptoms are getting worse, it's a good idea to check in with a doctor. Is there anything else I can help you with while you recover?"
        }

        if lower.contains("pain") || lower.contains("hurt") || lower.contains("sore") || lower.contains("ache") {
            return "I'm sorry you're in pain — that's never fun. A few general things that can help: gentle stretching, applying heat or cold to the area, staying hydrated, and giving yourself permission to rest. If the pain is persistent or severe, please consider seeing a healthcare provider. What's bothering you most right now?"
        }

        if lower.contains("help") || lower.contains("advice") || lower.contains("suggest") || lower.contains("recommend") || lower.contains("solution") || lower.contains("what should") || lower.contains("what can") || lower.contains("tip") {
            return "Of course — I'd love to help. Could you tell me a bit more about what you're dealing with? Whether it's stress, sleep, energy, motivation, or something physical, the more I know, the better advice I can give you."
        }

        if lower.contains("can't sleep") || lower.contains("insomnia") || lower.contains("trouble sleeping") || lower.contains("wake up") {
            return "Trouble sleeping can really affect everything else. Here are some things worth trying:\n\n1. Put screens away 30 minutes before bed.\n2. Keep your room cool and dark.\n3. Try a breathing exercise: inhale for 4, hold for 7, exhale for 8.\n4. Avoid caffeine after 2 PM.\n5. Try to go to bed and wake up at the same time each day.\n\nSmall changes can add up over time. Which of these feels most doable for you?"
        }

        if lower.contains("4-7-8") || lower.contains("4 7 8") || lower.contains("478") {
            return "The 4-7-8 technique is one of my favorites! Here's how it works:\n\n1. Breathe in quietly through your nose for 4 seconds.\n2. Hold your breath gently for 7 seconds.\n3. Exhale slowly through your mouth for 8 seconds.\n\nIt was developed by Dr. Andrew Weil and it activates your vagus nerve, which triggers your body's natural calming response. The key is the long exhale — it's what shifts your nervous system from fight-or-flight to rest-and-digest.\n\nEven 2-3 cycles can make a noticeable difference. You can practice it right now in the Breathe tab — it has a guided animation that does the counting for you. Give it a try!"
        }

        if lower.contains("box breath") {
            return "Box breathing is a powerful technique used by Navy SEALs to stay calm under pressure. Here's how:\n\n1. Inhale through your nose for 4 seconds.\n2. Hold for 4 seconds.\n3. Exhale through your mouth for 4 seconds.\n4. Hold empty for 4 seconds.\n\nThe equal phases create a sense of balance and control. It's especially great before a meeting, an exam, or any moment you need sharp focus. Try 4-6 rounds and notice how your mind settles."
        }

        if lower.contains("belly breath") || lower.contains("diaphragm") || lower.contains("deep breath") {
            return "Diaphragmatic breathing is one of the most natural calming tools we have. Here's the technique:\n\n1. Place one hand on your chest and one on your belly.\n2. Breathe in slowly through your nose for 4 seconds — try to make only the belly hand rise.\n3. Exhale gently for 6 seconds.\n\nMost of us breathe shallowly into the chest when stressed. Moving the breath down into the belly activates the diaphragm and tells your body it's safe. Try it for 2 minutes and you'll feel the difference."
        }

        if lower.contains("alternate nostril") || lower.contains("nadi") {
            return "Alternate nostril breathing — called Nadi Shodhana in yoga — is wonderful for balancing your energy. Here's how:\n\n1. Close your right nostril with your thumb. Inhale through the left.\n2. Close the left nostril with your ring finger. Exhale through the right.\n3. Inhale through the right.\n4. Close the right. Exhale through the left.\n\nThat's one cycle. Try 5-10 rounds. It calms the mind beautifully and is a great warm-up before deeper meditation."
        }

        if lower.contains("physiological sigh") || lower.contains("huberman") || lower.contains("double inhale") {
            return "The physiological sigh is the fastest way to calm down in real time — backed by Stanford neuroscience research from Dr. Andrew Huberman. It takes just one breath:\n\n1. Take a deep inhale through your nose.\n2. At the top, sneak in one more short inhale (a quick top-up).\n3. Then do a long, slow exhale through your mouth.\n\nThe double inhale reinflates tiny air sacs in your lungs, and the extended exhale activates your calming response. You can do this anytime, anywhere — even in a meeting — and nobody will notice."
        }

        if lower.contains("body scan") {
            return "A body scan is a beautiful way to release tension you didn't even know you were holding. Here's a simple version:\n\n1. Sit or lie down comfortably. Close your eyes.\n2. Start at your toes. Notice any sensations — warmth, tingling, tension.\n3. Slowly move your attention up: feet, calves, knees, thighs, hips.\n4. Continue through your belly, chest, hands, arms, shoulders, neck, and face.\n5. If you find tension, breathe into that area and imagine it softening.\n\nTake about 5-10 minutes. There's no right or wrong — just noticing. It's one of the best practices for connecting mind and body."
        }

        if lower.contains("loving kindness") || lower.contains("loving-kindness") || lower.contains("metta") || lower.contains("self compassion") || lower.contains("self-compassion") {
            return "Loving-kindness meditation is one of the warmest practices out there. It builds compassion, starting with yourself:\n\n1. Sit comfortably and close your eyes.\n2. Silently repeat: \"May I be happy. May I be healthy. May I be safe. May I live with ease.\"\n3. Feel the warmth of those words. Then extend them to someone you love.\n4. Gradually extend to a neutral person, then someone difficult, then all beings.\n\nResearch shows this practice reduces self-criticism, increases empathy, and even boosts positive emotions over time. Even 5 minutes can shift your mood."
        }

        if lower.contains("walking meditation") || lower.contains("walk meditat") {
            return "Walking meditation is perfect if sitting still feels hard. Here's how to try it:\n\n1. Find a short path — even 10 steps is enough.\n2. Walk very slowly. Feel your heel touch the ground, then the ball of your foot, then your toes.\n3. Coordinate your breath: inhale for 2-3 steps, exhale for 2-3 steps.\n4. When your mind wanders, gently return to the sensation of your feet.\n\nIt's wonderfully grounding and a great way to bring mindfulness into your daily life — you can even do a mini version on your way to the kitchen."
        }

        if lower.contains("gratitude meditat") || lower.contains("gratitude practice") || lower.contains("grateful") {
            return "A gratitude meditation is a simple but powerful way to shift your mindset. Here's how:\n\n1. Sit quietly and take a few deep breaths.\n2. Bring to mind 3 things you're grateful for — they can be small (warm coffee, a kind text, sunlight).\n3. For each one, really let yourself feel the warmth of gratitude in your body.\n4. Stay with that feeling for a few breaths.\n\nDoing this regularly rewires your brain to notice more good in your life. Many people find it especially helpful as a morning or bedtime ritual."
        }

        if lower.contains("beginner") && (lower.contains("meditat") || lower.contains("mindful")) {
            return "Starting a meditation practice is simpler than you might think. Here's my advice:\n\n1. Start tiny — just 2 minutes a day. Seriously. That's enough.\n2. Pick an anchor: your breath, sounds around you, or the feeling of your body in the chair.\n3. When your mind wanders (it will, that's totally normal), gently guide it back. That moment of noticing IS the practice.\n4. Attach it to something you already do — meditate right after brushing your teeth or before your morning coffee.\n\nThere's no such thing as a bad meditation. And you've got a guided breathing session in the Breathe tab whenever you want a structured start. Even one conscious breath counts as mindfulness."
        }

        if lower.contains("how long") && (lower.contains("meditat") || lower.contains("mindful")) {
            return "There's no magic number, but here's what research suggests:\n\n- 2 minutes: Enough to reset your nervous system and build the habit.\n- 5-10 minutes: A sweet spot for daily practice. You'll notice improved focus and calm.\n- 20+ minutes: Deeper states of relaxation and insight. Work up to this over time.\n\nConsistency matters far more than duration. Five minutes every day beats one hour once a week. The Breathe tab gives you sessions from about 40 seconds (2 cycles) to 2.5 minutes (8 cycles) — a perfect starting point."
        }

        if lower.contains("meditat") || lower.contains("mindful") || lower.contains("breathing exercise") || lower.contains("breathe") || lower.contains("breathing method") || lower.contains("breathing technique") {
            let techniques = [
                "I know several techniques! Here are my top picks:\n\n1. 4-7-8 Breathing — Inhale 4s, hold 7s, exhale 8s. Amazing for anxiety and sleep. You can try it guided in the Breathe tab.\n\n2. Box Breathing — 4s in, 4s hold, 4s out, 4s hold. Great for focus and composure.\n\n3. Physiological Sigh — Double inhale through nose, long exhale through mouth. The fastest single-breath calm-down, backed by Stanford research.\n\nWant me to walk you through any of these in detail?",
                "Great that you're interested! A few approaches I love:\n\n- For quick calm: Try the 4-7-8 technique in the Breathe tab. The guided animation makes it effortless.\n- For focus: Box breathing (equal 4-second phases) is used by Navy SEALs.\n- For a deeper practice: Body scan meditation — slowly noticing sensations from toes to head.\n- For emotional warmth: Loving-kindness meditation — repeating gentle phrases of compassion.\n\nEach one takes just a few minutes. Which sounds most interesting to you?",
                "Meditation has so many forms — there's something for everyone. Here's a quick overview:\n\n- Breathing-based: 4-7-8 (in the Breathe tab), box breathing, belly breathing\n- Awareness-based: Body scan, mindful observation, counting meditation\n- Heart-based: Loving-kindness, gratitude meditation\n- Movement-based: Walking meditation\n\nIf you're just starting out, I'd suggest the 4-7-8 breathing in the Breathe tab — it's guided and only takes about a minute. From there, you can explore what resonates with you."
            ]
            return techniques.randomElement()!
        }

        if lower.contains("breath") || lower.contains("calm") || lower.contains("relax") || lower.contains("panic") {
            return "Let's slow things down together. I'd recommend the 4-7-8 technique:\n\nBreathe in through your nose for 4 seconds.\nHold gently for 7 seconds.\nExhale slowly through your mouth for 8 seconds.\n\nRepeat 3-4 times. The long exhale activates your vagus nerve and tells your body it's safe. You're okay, and I'm right here with you.\n\nTip: the Breathe tab has a guided version with an animated ball and timer that makes it really easy to follow along."
        }

        if lower.contains("motivation") || lower.contains("lazy") || lower.contains("procrastinat") || lower.contains("can't focus") || lower.contains("distract") {
            return "That's a really common feeling — you're not alone in it. Sometimes the trick is starting incredibly small. Instead of thinking about the whole task, just commit to the first 2 minutes. Once you start, momentum usually kicks in. Also, a quick walk or even splashing cold water on your face can help reset your focus. What are you trying to work on?"
        }

        if lower.contains("lonely") || lower.contains("alone") || lower.contains("no one") || lower.contains("nobody") {
            return "I hear you, and I want you to know that feeling lonely doesn't mean you are alone. It takes courage to say this out loud. I'm here with you right now. Even reaching out to one person — a text to a friend, a call to family — can make a difference. You matter more than you know."
        }

        let generalResponses = [
            "I hear you. Can you tell me a bit more? I'd like to understand better so I can help.",
            "Thanks for sharing that with me. What would be most helpful for you right now — advice, just someone to listen, or something else?",
            "I appreciate you opening up. Is there something specific you'd like help with, or would you just like to talk it through?",
            "I'm with you. Sometimes just naming what's going on can help. What's on your mind?"
        ]
        return generalResponses.randomElement()!
    }

    enum AIError: Error {
        case network(String)
        case api(statusCode: Int, detail: String)
        case parsing(String)

        var userMessage: String {
            switch self {
            case .network(let msg):
                return "Network error: \(msg)"
            case .api(let code, let detail):
                switch code {
                case 401: return "Invalid API key. Please check your key in Settings. (\(detail))"
                case 403: return "Access denied: \(detail)"
                case 404: return "Model not found: \(detail)"
                case 429: return "Rate limit reached. Please wait a moment and try again."
                default:  return "API error (\(code)): \(detail)"
                }
            case .parsing(let msg):
                return "Unexpected response format: \(msg)"
            }
        }
    }
}
