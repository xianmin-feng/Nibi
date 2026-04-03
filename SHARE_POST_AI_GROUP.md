# From Idea to a Fully Featured iOS App in One Day — My Experience Building with Cursor + Claude

I want to share an experiment that turned into something I now would use every day.

I had an idea for a wellness app — not another calorie counter or fitness tracker, but something more human. A lightweight AI companion that checks in with you, understands your patterns, and nudges you gently through the day. I opened Cursor, connected Claude, and started building.

**One day later, I had a complete, polished iOS app.**

Not a prototype. Not a proof of concept. A fully working app with AI chat, onboarding, theme, a home screen widget, guided breathing, achievement badges, data export, and more. I'm calling it **Nibi**.

## What Is Nibi?

Nibi is an AI-powered daily wellness companion for iOS. It blends habit tracking with an emotionally aware AI that actually knows your context.

The core idea: most wellness apps collect data but never talk to you about it. And most AI chatbots are conversational but know nothing about your life. Nibi sits at the intersection — it tracks your mood, sleep, hydration, stress, movement, meals, and heart rate, then uses all of that as context when you chat with it.

Ask Nibi "How am I doing this week?" and it doesn't give you a generic motivational quote. It tells you that your sleep dipped on Tuesday, your hydration has been strong, and your stress crept up toward the end of the week. It responds with warmth, not clinical detachment.

The name comes from the Japanese word for "you" — because the app is entirely centered on the user.

---

## The Product Goal

**Help people be a little more intentional about their well-being — without adding complexity to their day.**

That means:
- A daily check-in that takes under 2 minutes, not 10
- A single wellness score (0–100) instead of 15 dashboards
- Notifications that feel like a friend reminding you, not an app demanding attention
- An AI that adapts to your data rather than giving one-size-fits-all advice
- An experience that people actually want to open each morning

Nibi isn't trying to replace a doctor, a therapist, or a fitness coach. It's the layer underneath — the daily awareness that helps you notice patterns before they become problems.

---

## How AI Helps People Inside the App

Nibi supports multiple LLM providers — OpenAI (GPT-4o-mini), Meta Llama, Groq, and Together AI. Users bring their own API key, stored securely in Keychain. Without a key, Nibi still works with thoughtful built-in responses.

What makes it different from a generic chatbot is the **wellness context injection**. Before every message, Nibi constructs a real-time context string from the user's data: today's mood, sleep hours, stress level, hydration count, streak length, heart rate, even the time of day. The AI doesn't guess — it knows.

This means conversations are genuinely personalized:
- "I have a migraine" → Nibi knows you only slept 4 hours and suggests hydration and rest, not generic advice
- "Help me relax" → Nibi offers a guided 4-7-8 breathing session because it knows your stress is at 8/10
- "What should I focus on tomorrow?" → Nibi looks at your week's data and suggests the area that needs the most attention

The AI becomes more useful the more you use the app, because the context gets richer over time.

---

## How I Built It — The Cursor + Claude Workflow

This is the part I think this group will find most interesting.

**My setup:**
- **Cursor** as the IDE
- **Claude (Anthropic)** as the AI coding assistant
- **Xcode** for building and signing
- **iOS Simulator** for testing

I had no starter template. I opened an empty project and started describing what I wanted in natural language. The workflow was entirely conversational:

1. **"Build me a SwiftUI wellness app with a check-in flow, dashboard, and AI chat."** → Claude scaffolded the entire project structure — models, services, views, theme system
2. **"Add a floating avatar that I can drag anywhere on the screen."** → Claude implemented gesture recognition, position persistence, and the tap-vs-long-press distinction in one pass
3. **"The stress card doesn't update when I tap it."** → Claude traced the data flow, identified the reactivity issue, and fixed it
4. **"Add dark mode with auto-switching based on time of day."** → Claude created an AppearanceManager, adaptive color assets, and updated every hardcoded color across the entire codebase

The pattern was consistent: describe the feature or the problem → Claude implements it → I test on the simulator → I refine with follow-up instructions. The feedback loop was measured in minutes, not hours.

**What surprised me most:**
- **Architecture decisions were solid from the start.** Claude set up `@Observable` patterns, SwiftData persistence, environment injection, and proper separation of concerns without being asked. I didn't have to refactor later.
- **Cross-file awareness was excellent.** When I asked for a new feature, Claude understood which existing files needed changes and how they connected. Adding a widget required touching the data layer, the store, the entitlements, the project config, and a new extension target — Claude handled all of it coherently.
- **UX iteration was fast.** I'd say "the flash color is too harsh" or "there's a hard line in the center, make it gradient" and Claude would make precisely the right adjustment. The polish phase — which usually takes the longest — went quickly because I could describe visual feedback in plain English.

---

## The Learning Process

I'm not an iOS developer by trade. Going into this, my SwiftUI knowledge was basic. Here's what I learned through the process:

- **SwiftData** — how `@Model` classes, `ModelContainer`, and `ModelContext` work together for on-device persistence
- **@Observable pattern** — the iOS 17 replacement for `@ObservableObject`, and how environment injection connects views to shared state
- **WidgetKit + AppIntents** — how to build interactive home screen widgets that share data with the main app through App Groups
- **HealthKit integration** — requesting authorization, querying heart rate samples, observing changes
- **AVFoundation** — procedural audio generation for meditation ambient sounds without bundling audio files
- **Gesture composition** — combining tap, long-press, and drag gestures on the same view without conflicts
- **Adaptive theming** — using asset catalog color sets with light/dark variants instead of hardcoded hex values

Claude didn't just write the code — it explained the patterns as it went. When I asked "why did you use `ensureEntry` instead of creating a new entry?", it walked me through the SwiftData upsert pattern. When a build failed, it diagnosed the error and explained the root cause. It was like pair programming with someone who has deep framework knowledge and infinite patience.

The result: I now understand the iOS stack far better than I did 24 hours ago, and I have a working app to show for it.

---

## UX Polish — Making It Feel Right

A functional app and a *good* app are very different things. Here's where I spent most of the iteration time:

**Reducing friction everywhere.** The check-in uses sliders instead of text input. The dashboard cards are interactive — tap the left half to decrease, right half to increase — with a gradient color flash for visual feedback. No modals, no extra taps.

**Making the AI companion feel alive.** Nibi's floating avatar blinks, looks around, and changes its expression based on your wellness score. When it's processing a response, three animated dots bounce to show it's "thinking." These are small details, but they make the difference between a tool and a companion.

**Onboarding that respects your time.** Five pages: Welcome → Meet Nibi → Set Goals → Pick Check-In Time → You're All Set. Animated transitions, per-page gradient backgrounds, and it saves your preferences so the app is personalized from the first screen.

**Information density without clutter.** The wellness score is one number. The cards show icon + value + goal + progress ring. The weekly chart is a compact bar graph. Everything is glanceable. If you want detail, you tap deeper. If you don't, the surface tells you enough.

**Dark mode that actually works.** Not just inverting colors — a carefully designed dark palette with adjusted shadows, translucent surfaces, and adaptive accent colors. The "Auto" mode switches at 8 PM so the app naturally transitions as your day winds down.

**Consistency.** Every icon is a custom SwiftUI Shape — hand-drawn vectors, no SF Symbols, no emoji. The same rounded design language runs through every screen. The same spring animations run through every interaction.

The UX polish was the most collaborative part of the Cursor + Claude workflow. I'd test on the simulator, notice something that felt off, describe it conversationally ("the blocks get stuck at 0.4 opacity after dragging"), and get a targeted fix within seconds. That tight loop is what made it possible to ship something polished in a single day.

---

## Feature Summary

| Feature | Description |
|---|---|
| Daily Check-In | 8-step flow: mood, sleep, water, meals, activity, stress, heart rate, notes |
| Wellness Score | 0–100 composite score with weekly trend chart |
| AI Chat | Context-aware companion (OpenAI, Llama, Groq, Together AI) |
| Daily Intention | Morning focus prompt with preset suggestions |
| Guided Breathing | 4-7-8 method with animated ball and ambient sounds |
| My Routine | Weekly fitness schedule + daily supplement checklist |
| Achievement Badges | 14 milestones including streaks, hydration, meditation |
| Nibi Avatar | Draggable, reactive expressions, animated eyes |
| Smart Nudges | Water, movement, break, and wind-down reminders |
| Dark Mode | System, Light, Dark, or Auto (time-based) |
| Onboarding | 5-page goal-setting walkthrough |
| Home Screen Widget | Score display + one-tap "Drink Water" |
| Heart Rate | HealthKit sync or manual entry |
| Data Export | CSV and PDF export |

**Tech:** SwiftUI, SwiftData, WidgetKit, HealthKit, AVFoundation, Keychain — zero third-party dependencies.

---

## Takeaway

The thing that stuck with me isn't that I built an app in a day. It's that the app is *good enough to use every day*. I open it every morning. I set my intention. I check in. I glance at my score. Nibi reminds me to drink water at 2 PM.

AI-assisted development isn't just about speed — it's about reach. Ideas that I would have filed under "too much work for a side project" are now buildable in a sitting. The gap between imagining something and holding it in your hand has never been smaller.

If you're thinking about building something — a tool, an app, a prototype — I'd encourage you to just start. Open Cursor, describe what you want, and see where it goes. You might surprise yourself.

---

*Happy to answer questions, demo the app, or talk through the workflow in more detail.*
