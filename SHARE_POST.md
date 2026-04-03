# I Built an AI Wellness Companion App — Here's Why

Hey everyone, I wanted to share something I've been working on called **Nibi** — a lightweight AI companion app for daily wellness.

---

## The Story Behind It

It started with a simple frustration. I'd begin each week with good intentions — drink more water, sleep better, manage stress, take breaks from the screen. By midweek, I'd already forgotten half of them. I tried habit trackers, but they felt cold and transactional. I tried journaling apps, but they couldn't remind me to stand up or drink a glass of water. Nothing really *talked* to me about how I was doing.

So I decided to build something myself.

I wanted an app that felt less like a spreadsheet and more like a conversation. Something that could track my habits, understand my patterns, and gently nudge me — without being preachy or overwhelming. An app that notices when I haven't had water in hours, knows I slept poorly last night, and responds with warmth instead of a red warning icon.

That became **Nibi**.

---

## How I Built It

Here's the wild part: **I built this entire app in a single day, using my spare time.**

The entire app was developed using **Cursor** as my IDE, paired with **Anthropic's Claude** model as the AI coding assistant. The workflow was highly conversational — I'd describe what I wanted, iterate on the design and logic in real time, and refine features through back-and-forth with Claude. Features that would normally take days or even weeks to spec, build, and polish came together in hours.

For the iOS side, I used **Xcode** for project configuration, building, and testing on the **iOS Simulator**. The codebase is pure **SwiftUI** targeting iOS 17+, with **SwiftData** for persistence and **WidgetKit** for the home screen widget. Project generation is handled by **XcodeGen** from a `project.yml` spec.

The combination of Cursor + Claude for rapid development and Xcode + Simulator for validation turned out to be an incredibly efficient loop. What would have been a multi-week side project became a one-day build. That's the kind of leverage AI-assisted development gives you.

---

## What Is Nibi?

Nibi is an iOS app that combines **daily wellness tracking** with an **AI companion** that actually knows your context. It's not a fitness app. It's not a therapy app. It sits in between — a lightweight, emotionally aware companion designed for everyday well-being.

The name "Nibi" comes from the Japanese word for "you" — because the app is entirely about you. Your habits, your mood, your pace.

---

## What It Does

**Daily Check-In** — Each day, Nibi walks you through a quick check-in (~2 min): mood, sleep, hydration, meals, activity, stress, heart rate, and a space for free notes. It becomes a grounding ritual.

**Wellness Dashboard** — A single score (0–100) that combines everything into one number. At a glance, you know if it's an "Excellent" day or one that needs attention. Interactive cards let you tap left/right to quickly adjust water, sleep, movement, and more — even for past dates. A weekly bar chart shows your score trend across the last 7 days so you can spot patterns.

**Daily Intention** — A prompt at the top of the dashboard: "Today I want to focus on..." Set it each morning — either type your own or pick from presets like "Stay hydrated", "Be present & mindful", or "Take breaks & breathe." It resets daily.

**AI Chat** — Tap the floating Nibi avatar (which you can drag anywhere on the screen) and a chat drawer slides up. Unlike generic chatbots, Nibi knows your wellness context — your sleep, your stress, your streak, your mood. Ask it anything: "How am I doing this week?", "I have a headache, what should I do?", "Help me with a breathing exercise." The responses are personal and warm, never clinical.

**Guided Breathing** — A built-in 4-7-8 breathing session with an animated breathing ball, countdown timer, and ambient meditation sounds. Perfect for a quick reset during the day.

**My Routine** — Track your weekly fitness classes and daily supplements with a tappable checklist. Plan your week and see a compact schedule at a glance.

**Achievement Badges** — Unlock milestones like "7-Day Streak", "Hydration Champion" (100 glasses), "Zen Master" (first meditation), and more.

**Nibi Reactions** — The floating Nibi avatar actually changes its expression based on your wellness score. High score? Nibi is happy. Low score? Nibi looks concerned. It's a small detail but it makes the experience feel alive.

**Heart Rate Tracking** — Syncs with Apple HealthKit to pull your heart rate data, or you can log it manually. Nibi tracks your daily average and uses it in both your wellness score and AI conversations.

**Streaks** — Nibi tracks consecutive check-in days and celebrates your consistency. Streaks also feed into achievement badges.

**Smart Nudges** — Local notifications remind you to drink water, stand up, take 5-minute breaks, do your morning check-in, and wind down in the evening. All customizable.

**Dark Mode** — Four appearance options: System, Light, Dark, and Auto (switches to dark between 8 PM–6 AM automatically).

**Onboarding** — A beautiful first-launch walkthrough that sets your water and sleep goals, picks your preferred check-in time, and introduces Nibi's personality.

**Home Screen Widget** — An iOS widget showing today's wellness score with a quick "Drink Water" button — so you can log hydration without even opening the app.

**Data Export** — Export your wellness history as CSV or PDF for personal records or sharing with a health professional.

---

## The AI Inside the App

Nibi's in-app AI companion supports multiple LLM providers:

- **OpenAI** (GPT-4o-mini) — the default
- **Meta Llama** (via Llama API)
- **Groq** (fast inference)
- **Together AI**

You bring your own API key (stored securely in Keychain, not in plain text). Without a key, Nibi still works — it falls back to thoughtful built-in responses for common wellness topics like stress relief, sleep tips, and hydration reminders.

What makes Nibi's AI different from a generic chatbot is **context**. Every message Nibi sends is informed by your actual data — your mood today, how many hours you slept, your stress level, your hydration, your streak. It's not guessing. It knows.

---

## Tech Stack & Development Tools

**Development environment:**

| Tool | Role |
|---|---|
| Cursor | Primary IDE — all coding and iteration |
| Claude (Anthropic) | AI coding assistant — architecture, implementation, debugging |
| Xcode | Project config, building, and signing |
| iOS Simulator | Testing and UI validation |
| XcodeGen | Project generation from `project.yml` |

**App tech stack** — native iOS, zero third-party dependencies:

| Layer | Technology |
|---|---|
| UI | SwiftUI (iOS 17+) |
| In-app AI | Multi-provider (OpenAI, Meta Llama, Groq, Together AI) |
| Data | SwiftData |
| Health | Apple HealthKit |
| Audio | AVFoundation (procedural ambient sounds) |
| Notifications | UserNotifications |
| Security | Keychain Services |
| Widget | WidgetKit + AppIntents |

Every icon in the app is hand-drawn as a custom SwiftUI `Shape` — no SF Symbol dependencies — ensuring a consistent visual experience everywhere.

---

## Why I'm Sharing This

The more I used Nibi, the more I realized it solved a problem that a lot of people probably have. We're all trying to be healthier, more mindful, more intentional — but the tools we have are either too complex or too impersonal.

Nibi is an attempt at something in between: a companion that's smart enough to be useful, simple enough to use every day, and warm enough that you actually want to come back to it.

I also found the development process itself worth sharing. The fact that this went from zero to a fully featured app — with AI chat, dark mode, onboarding, widgets, breathing exercises, achievement badges, and more — in just one day of spare time still surprises me. Using Cursor with Claude as a coding partner was a genuinely different experience from traditional development. It changed how I think about what's possible when you pair a clear idea with the right tools.

If you're interested in trying Nibi out or curious about the Cursor + Claude workflow, feel free to reach out. Always happy to chat about it.

---

## Privacy Note

All wellness data stays on your device (SwiftData). Nothing is sent to any server except AI chat messages when you've connected your own API key. No accounts, no sign-ups, no data collection.

---

*Thanks for reading. Happy to answer any questions about the app, the tech, or the development process.*
