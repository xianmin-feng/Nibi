# I Built a Full iOS App in One Day Using Cursor + Claude — Here's What Came Out of It

I used my spare time to build **Nibi**, a lightweight AI wellness companion app for iOS. The entire thing — from zero to fully working — took a single day.

## Why

I wanted something that tracks my daily habits (water, sleep, stress, movement, meals) but doesn't feel like a spreadsheet. Something that actually *talks* to me about how I'm doing — with context, not generic responses.

## What It Does

- **Daily check-in** (~2 min) covering mood, sleep, hydration, meals, activity, stress, and heart rate
- **Wellness score** (0–100) combining all metrics into one number, with a weekly trend chart
- **AI chat companion** that knows your actual wellness data — powered by OpenAI, Meta Llama, Groq, or Together AI (bring your own key)
- **Daily intention** prompt with preset suggestions each morning
- **Guided 4-7-8 breathing** with animated visuals and ambient meditation sounds
- **Routine tracker** for weekly fitness classes and daily supplements
- **Achievement badges** for streaks, hydration milestones, first meditation, etc.
- **Reactive avatar** — Nibi's expression changes based on your wellness score
- **Smart nudges** — hydration, movement, break, and wind-down reminders
- **Dark mode** with auto-switching (dark after 8 PM)
- **First-launch onboarding** — 5-page walkthrough to set goals and preferences
- **Home screen widget** with wellness score and a quick "Drink Water" button
- **HealthKit integration** for heart rate sync
- **CSV/PDF data export**

## How I Built It

| Tool | Role |
|---|---|
| **Cursor** | Primary IDE |
| **Claude (Anthropic)** | AI coding assistant — architecture, code, debugging |
| **Xcode + iOS Simulator** | Building and testing |

The app is pure **SwiftUI** (iOS 17+), uses **SwiftData** for persistence, and has **zero third-party dependencies**. Every icon is a custom-drawn SwiftUI Shape.

The Cursor + Claude workflow was incredibly fast. I'd describe a feature, iterate in real time, and have it working within minutes. What would normally be a multi-week side project shipped in a day.

## Privacy

All data stays on device. No accounts, no servers, no data collection — only AI chat messages are sent externally when you connect your own API key.

---

Happy to demo it or answer questions about the Cursor + Claude workflow.
