# Learning by Building — Experimenting with Cursor + Claude on a Small iOS Project

I've been spending some spare time lately exploring AI-assisted development — specifically how far you can get with Cursor + Claude when you're not an expert in the platform you're building for.

As a learning exercise, I decided to try building a simple iOS app called **Nibi** — a lightweight wellness companion that combines habit tracking with conversational AI. I picked this idea because it touches a lot of different areas (data persistence, UI, notifications, AI integration, health data) and I wanted to see how the workflow felt end to end.

The starting point was a real frustration though: I'd begin each week planning to drink more water, sleep better, take breaks — and by Wednesday, most of it was forgotten. Habit trackers felt like spreadsheets. Chatbots knew nothing about my day. I figured, why not try to build something that actually connects the two?

---

## What I Ended Up With

Nibi tracks your mood, sleep, hydration, stress, movement, meals, and heart rate — then uses all of that as context when you chat with its built-in AI companion.

Ask it "How am I doing today?" and instead of a generic response, it knows you only slept 5 hours, your stress is at 7/10, and you've only had 2 glasses of water. The responses feel personal because they're grounded in your actual data — not guesses.

**What's inside:**

- **Daily Check-In** — Mood, sleep, water, meals, activity, stress, heart rate, notes. Slider-based inputs, under 2 minutes.
- **Wellness Score** — One number (0–100) summarizing your day, with a weekly trend chart. Every core metric always counts — logging just one thing won't inflate your score.
- **AI Chat** — Context-aware conversations via OpenAI, Meta Llama, Groq, or Together AI (bring your own key). The AI knows your mood, sleep, stress, hydration, streak, and heart rate before you say anything.
- **Guided Breathing** — 4-7-8 method with animated visuals and ambient meditation audio.
- **Daily Intention** — A morning prompt: "Today I want to focus on..." with presets like "Stay hydrated", "Be present & mindful", or "Move my body." Resets each day.
- **My Routine** — Weekly fitness class schedule and daily supplement checklist.
- **Smart Nudges** — Hydration, movement, break, and wind-down reminders spaced throughout the day.
- **Home Screen Widget** — Today's score + one-tap "Drink Water."
- **Nibi Avatar** — A floating, draggable companion with blinking eyes and expressions that react to your wellness score. Tap to chat, long-press to reposition.
- **Dark Mode** — System, Light, Dark, or Auto (switches at 8 PM based on time of day).
- **Onboarding, Badges, Data Export** — The small details that round it out.

All native — SwiftUI, SwiftData, WidgetKit, HealthKit, AVFoundation, Keychain. No third-party dependencies.

---

## What I Learned About the Workflow

This was the most interesting part for me. My SwiftUI knowledge going in was basic, and I've never shipped an iOS app before.

The workflow was entirely conversational:

- *"Build me a SwiftUI wellness app with a check-in flow, dashboard, and AI chat."* — Claude scaffolded the project structure.
- *"The stress card defaults to 1 on future dates."* — Claude traced it to the model default, fixed the data, added a migration, and updated the score calculation.
- *"Make the scoring more accurate."* — Claude redesigned the entire system from a dynamic denominator to a fixed one, added heart rate as a factor, and implemented a bell curve for sleep.
- *"Add dark mode with auto-switching based on time of day."* — Claude built a theme manager and updated colors across the entire codebase.

The describe → implement → test → refine loop ran in minutes. What surprised me was how well the architecture held up — `@Observable` patterns, SwiftData persistence, separation of concerns — without me having to specify any of that. Claude also explained patterns as it went, which made it genuinely educational.

The UX polish phase was especially effective. I'd test on the simulator, notice something that felt off, and describe it in plain English — *"the card opacity gets stuck at 0.4 after dragging"* or *"the chat presets disappear after I send a message"* — and get a precise, targeted fix. That tight feedback loop is what made it possible to go from functional to polished quickly.

I came out understanding SwiftData, WidgetKit, HealthKit, gesture composition, and the iOS theming system much better than when I started.

---

## Takeaway

Two things stuck with me:

**AI-assisted development is a great way to learn a new platform.** You get working code and explanations at the same time — like pair programming with someone who has deep framework knowledge and endless patience. I didn't just build an app; I understood *why* it works the way it does.

**The bar for "buildable projects" has dropped significantly.** Ideas I would have shelved as too much effort now feel reachable in an evening or a weekend. The gap between imagining something and holding it in your hand has never been smaller.

If anyone else is experimenting with similar workflows, or curious about trying Cursor + Claude for something, happy to share more about what worked and what didn't.

---

*Feel free to reach out if you'd like a demo or want to chat about the process.*
