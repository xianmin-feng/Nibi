# Introducing Nibi — Your Personal AI Wellness Companion

*Built for the moments between doctor visits, gym sessions, and good intentions.*

---

We all know the feeling. You start the week wanting to drink more water, sleep better, stress less, and move more. By Wednesday, life gets in the way. You forget. You restart. You feel guilty.

**Nibi was built to change that.**

---

## What Is Nibi?

Nibi is a lightweight iOS app that blends an AI companion with daily wellness tracking. It is not a fitness tracker. It is not a therapy app. It sits somewhere in between — a warm, thoughtful presence that helps you pay attention to how you are actually doing each day.

Nibi's name comes from the idea of a companion that notices. Not one that judges or lectures, but one that checks in, remembers, and gently nudges you forward.

---

## The Problem Nibi Solves

Most wellness apps are built around data collection. They track everything but rarely *talk* to you about it. And most AI chat apps are conversational but have no idea about your habits, your sleep last night, or the fact that you haven't had a glass of water in four hours.

Nibi bridges that gap. It knows your wellness context and uses it to have meaningful, personalized conversations — not generic responses.

---

## What Nibi Does

### Daily Check-In
Every day, Nibi walks you through a short multi-step check-in:

- **Mood** — How are you feeling today? (Great, Good, Okay, Low, Rough)
- **Sleep** — How many hours did you sleep?
- **Stress** — Rate your stress level on a scale of 1 to 10
- **Heart Rate** — Sync from Apple Health or enter manually
- **Habits** — Log water glasses, movement minutes, and meals
- **Notes** — Anything on your mind? Write it down

The check-in takes under 2 minutes. It becomes a ritual that grounds your day.

### Wellness Dashboard
The home screen gives you a clear, beautiful overview of where you stand:

- **Wellness Score (0–100)** — A single circular gauge that combines mood, sleep, hydration, movement, nutrition, and stress into one number. At a glance, you know if today is an Excellent day (85+), a Great day (70+), or a day that needs attention.
- **Wellness Grid** — Six cards showing your progress on each metric with color-coded status indicators.
- **Quick Log** — Tap the +/− steppers to update water, movement, and meals in real time, without opening the full check-in.
- **Weekly Bar Chart** — See your wellness scores across the last 7 days. The chart highlights which day was your best and includes a personalized tip about which area to focus on next week.

### Date Navigation
Life does not happen in a single day. Nibi lets you scroll backwards and forwards through dates using a horizontal date strip at the top of the dashboard. Past check-ins are preserved and viewable anytime.

### AI Chat — Powered by GPT-4o-mini
Tap the Nibi avatar on the home screen and a chat drawer slides up from the bottom. This is where Nibi really comes alive.

Nibi knows:
- Your mood, sleep hours, and stress level today
- How hydrated and active you have been
- Your current streak and recent patterns
- The current time and date

Ask Nibi anything. "What time is it?" "How am I doing this week?" "I'm feeling really stressed today." "What should I focus on tomorrow?" The responses are warm, context-aware, and never clinical.

For richer AI responses, you can connect your own OpenAI API key in Settings. Without a key, Nibi still responds thoughtfully using built-in responses for common wellness topics.

### Weather Widget
Nibi fetches local weather using your device's location and the Open-Meteo API — no account or API key needed. The dashboard shows:

- Current temperature and "feels like" temperature
- Weather description (Clear sky, Partly cloudy, Rainy, etc.)
- Today's sunrise and sunset times

The card adapts its background gradient based on whether it is currently daytime or night.

### Heart Rate Tracking
Nibi integrates with Apple HealthKit to read your heart rate data directly. You can also log readings manually. Nibi tracks your daily average, minimum, and maximum, and uses them to inform AI conversations and your wellness score.

### Streaks and Nudges
Nibi tracks how many consecutive days you have checked in and celebrates your streaks. It also sends gentle local notifications at smart times — reminders to drink water, move, wind down for sleep, and start your check-in. All notifications are customizable in Settings.

---

## Who Is Nibi For?

Nibi is for anyone who wants to be a little more intentional about their daily well-being without the pressure of a full fitness or mental health platform.

- People who want a simple daily ritual that takes under 2 minutes
- Anyone who has tried habit apps but found them cold and data-heavy
- People curious about AI companions but wanting something with real utility
- Anyone who just wants to feel a little more in tune with themselves

---

## Technology

Nibi is a native iOS app built entirely without third-party libraries.

| Layer | Technology |
|-------|------------|
| UI | SwiftUI (iOS 17+) |
| AI | OpenAI GPT-4o-mini |
| Persistence | SwiftData |
| Health data | HealthKit |
| Location | CoreLocation |
| Weather | Open-Meteo API (free, no key) |
| Notifications | UserNotifications |

Every icon in the app is drawn as a custom SwiftUI `Shape` — no SF Symbols, no emoji dependencies — ensuring a consistent, reliable visual experience across all devices.

---

## Looking Ahead

Nibi is in active development. Areas being explored for future releases:

- Sleep quality trends and weekly reports
- Mindfulness and breathing exercise prompts
- Wearable integration beyond HealthKit
- Widget support for the iOS home screen
- Shared wellness goals with accountability partners

---

## A Note on Privacy

Nibi stores all wellness data locally on your device using SwiftData. No data is sent to any server except for AI chat messages, which are processed by OpenAI when you provide an API key. Weather data is fetched from the Open-Meteo API using only your approximate location coordinates. No personal data is stored on any external server.

---

*Nibi is a personal project built with care. Feedback and ideas are always welcome.*
