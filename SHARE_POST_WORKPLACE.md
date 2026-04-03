# Building Nibi — A Wellness AI Companion Built with Cursor + Claude in My Spare Time

A few days ago, I set out to answer a question: **what happens when you pair a clear product idea with an AI-powered development workflow?**

The result is **Nibi** — a fully featured iOS AI wellness companion that I built using Cursor + Claude, Xcode, and the iOS Simulator. Not a mockup. Not a prototype. A real app I now use every morning.

I want to share the journey because I think the process is just as interesting as the product.

---

## Why I Built This

We all know the pattern: start the week with good intentions — drink more water, sleep better, take breaks, manage stress. By Wednesday, half of it is forgotten. I've tried habit trackers, but they feel like spreadsheets. I've tried journaling apps, but they can't remind me to stand up. And generic chatbots know nothing about how my day is actually going.

I wanted something in between — a companion that tracks my wellness **and** understands it. Something that notices I only slept 5 hours, knows my stress is climbing, and responds with actual context instead of a motivational poster.

That's Nibi. The name comes from the Japanese word for "you" — because the app is entirely centered on the person using it.

---

## What Nibi Does

**At its core:** a 2-minute daily check-in, a single wellness score (0–100), and an AI companion that actually knows your data.

Here's what's inside:

- **Daily Check-In** — Mood, sleep, hydration, meals, activity, stress, heart rate, and notes. Slider-based inputs, pre-filled on redo. Takes under 2 minutes.
- **Wellness Score** — A single number that tells you how your day is going. Fixed-denominator scoring — every category always counts, so logging one thing doesn't inflate your score to 100. Heart rate, sleep quality (bell curve), stress inversion, and bonus activities all factor in.
- **AI Chat** — Tap the floating Nibi avatar and chat. Ask "How am I doing this week?" and Nibi doesn't guess — it pulls your actual mood, sleep, stress, hydration, and streak data into every response. Supports OpenAI, Meta Llama, Groq, and Together AI.
- **Guided Breathing** — 4-7-8 method with an animated breathing ball, countdown, and ambient meditation audio. Good for a midday reset.
- **My Routine** — Weekly fitness class schedule and daily supplement checklist. Walking, yoga, HIIT, or whatever your week looks like.
- **Smart Nudges** — Hydration reminders, stand-up prompts, 5-minute break nudges, and evening wind-down — spaced every 2 hours during the day.
- **Achievement Badges** — 7-day streak, 100 glasses of water, first meditation, and more.
- **Dark Mode** — System, Light, Dark, or Auto (switches at 8 PM). Carefully designed dark palette, not just inverted colors.
- **Onboarding** — Five-page walkthrough that sets goals, preferred check-in time, and introduces Nibi's personality.
- **Home Screen Widget** — Today's score + one-tap "Drink Water" button.
- **Data Export** — CSV and PDF for personal records.
- **Draggable Avatar** — Nibi's floating avatar is a character with blinking eyes, wandering gaze, and expressions that react to your wellness score. Long-press to move it anywhere.
- **Daily Intention** — "Today I want to focus on..." with presets like "Stay hydrated", "Be present & mindful", "Move my body." Resets each day.

**Zero third-party dependencies.** Pure SwiftUI, SwiftData, WidgetKit, HealthKit, AVFoundation, and Keychain Services.

---

## The Development Process

This is the part I think is worth highlighting.

**Tools:**
| Tool | Role |
|---|---|
| **Cursor** | Primary IDE — all coding and iteration |
| **Claude (Anthropic)** | AI coding assistant — architecture, features, debugging |
| **Xcode** | Building, signing, project configuration |
| **iOS Simulator** | Testing and validation |

**Timeline:** Built across a few days of spare time. The first version shipped in one sitting. Every iteration since has been the same workflow — describe what I want, test on the simulator, refine with follow-up instructions.

The feedback loop is what makes it work. The cycle of "describe → implement → test → refine" runs in minutes, not hours. I'd say things like:

- *"The stress card defaults to 1 on future dates"* → Claude traced it to the model default, fixed it, added a data migration, and updated the score calculation
- *"The presets disappear after I send a message"* → Claude identified that the keyboard wasn't dismissing, keeping the presets hidden
- *"Make the scoring more accurate"* → Claude redesigned the entire scoring system from dynamic to fixed-denominator, added heart rate as a factor, and implemented a bell curve for sleep

What surprised me most: the **architecture was solid from the start**. `@Observable` patterns, SwiftData persistence, environment injection, proper separation of concerns — all set up correctly without being explicitly asked. When I added the widget, Claude touched the data layer, the shared framework, entitlements, and the extension target coherently.

The UX polish phase — usually the slowest part of any project — went fast because I could describe visual feedback in plain English. "The card opacity gets stuck at 0.4 after dragging" or "there's a hard line in the center, make it gradient" — and get precisely the right fix.

---

## What I Learned

I'm not an iOS developer by trade. Through this process I picked up:

- **SwiftData** — `@Model`, `ModelContainer`, `ModelContext`, and the upsert pattern
- **@Observable** — iOS 17's replacement for `@ObservableObject` and how it connects to SwiftUI views
- **WidgetKit + AppIntents** — Interactive widgets with shared data through App Groups
- **HealthKit** — Heart rate queries, observer patterns, authorization flows
- **AVFoundation** — Audio playback for meditation sessions
- **Gesture composition** — Combining tap, long-press, and drag on the same view

Claude explained patterns as it implemented them. When something broke, it diagnosed the root cause, not just the symptom. It was like pair programming with a patient expert.

---

## Latest Polish (Today)

Some of the refinements from the most recent session:

- **Wellness score overhaul** — switched from a dynamic denominator (logging one thing perfectly = 100%) to a fixed system where all core metrics always count. Much more honest scoring.
- **Calendar cleanup** — future dates are no longer shown (you can't log tomorrow's wellness). Dots only appear under dates with real data.
- **Redo check-in accuracy** — previously used `max(old, new)`, so lowering a value on redo didn't stick. Now it fully replaces.
- **Chat presets always visible** — no more disappearing topic suggestions.
- **Drag-and-drop disabled outside edit mode** — fixes the persistent opacity bug on wellness cards.

Small things that add up to a much better daily experience.

---

## The Takeaway

The thing that stuck with me isn't the speed of development — it's that the result is **good enough to use every day**. I open Nibi each morning. I set my intention. I check in. I glance at my score. Nibi reminds me to drink water at 2 PM. It's become part of my routine.

AI-assisted development isn't just faster — it extends what's reachable. Ideas I would have filed under "too much effort for a side project" are now buildable in an evening. The distance between imagining something and holding it in your hand has never been shorter.

If you've been sitting on an idea — a tool, an app, a workflow — I'd encourage you to just open Cursor and start describing it. You might surprise yourself with what comes out the other end.

---

*Happy to demo the app, walk through the workflow, or answer any questions. Always up for a chat about it.*
