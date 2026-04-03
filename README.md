# Nibi — Your AI Wellness Companion

Nibi is a lightweight iOS app that combines daily wellness support with natural, emotionally aware conversation. Built with SwiftUI for iOS 17+.

## Features

- **AI Chat Companion** — Warm, character-driven conversations powered by multiple LLM providers (with smart fallback responses)
- **Daily Check-In** — Step-by-step mood, sleep, stress, and habit tracking
- **Wellness Dashboard** — At-a-glance progress rings for hydration, movement, sleep, and stress
- **Quick Logging** — One-tap buttons for water, movement, and meals
- **Smart Nudges** — Gentle notification reminders for hydration, movement, check-ins, and wind-down
- **Streak Tracking** — Stay motivated with consecutive check-in streaks

## Getting Started

### Prerequisites

- Xcode 15+
- iOS 17+ device or simulator
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (for project generation)

### Setup

```bash
# Install XcodeGen if needed
brew install xcodegen

# Generate the Xcode project
cd Nibi
xcodegen generate

# Open in Xcode
open Nibi.xcodeproj
```

Build and run on a simulator or device.

### AI Configuration

Nibi works out of the box with thoughtful built-in responses. For AI-powered conversations, configure any supported provider in Settings:

| Provider | Get API Key | Key Format |
|----------|-------------|------------|
| Meta Llama | [llama.com](https://llama.com) | `LLM\|...` |
| OpenAI | [platform.openai.com](https://platform.openai.com) | `sk-...` |
| Groq | [console.groq.com](https://console.groq.com) | `gsk_...` |
| Together AI | [api.together.xyz](https://api.together.xyz) | `tok_...` |
| Claude | [console.anthropic.com](https://console.anthropic.com) | `sk-ant-...` |
| Gemini | [aistudio.google.com](https://aistudio.google.com) | `AIza...` |

**For development:** Add API keys to `Nibi/Resources/keys.txt` (one per line, format: `Provider=key`) or set `NIBI_CLAUDE_KEY` / `NIBI_GEMINI_KEY` environment variables in the Xcode scheme.

## Architecture

```
Nibi/
├── NibiApp.swift          # App entry point
├── ContentView.swift      # Tab navigation
├── Theme/
│   └── NibiTheme.swift    # Design system (colors, typography, components)
├── Models/
│   ├── ChatMessage.swift  # Chat message model
│   ├── MoodType.swift     # Mood enum with emoji, colors, encouragements
│   └── WellnessEntry.swift # Daily wellness data model
├── Services/
│   ├── AIService.swift    # Multi-provider LLM integration + fallback responses
│   ├── WellnessStore.swift # Data persistence and statistics
│   └── NudgeManager.swift # Local notification scheduling
└── Views/
    ├── DashboardView.swift    # Home screen with wellness overview
    ├── ChatView.swift         # Conversation interface
    ├── DailyCheckInView.swift # Step-by-step check-in flow
    ├── SettingsView.swift     # Configuration screen
    ├── NibiAvatarView.swift   # Animated character avatar
    ├── MessageBubbleView.swift # Chat bubble component
    └── WellnessCardView.swift # Dashboard card + progress ring
```

## Tech Stack

- **SwiftUI** with iOS 17 `@Observable` macro
- **Multi-provider LLM** (Claude, Gemini, OpenAI, Meta Llama, Groq, Together AI) for AI conversations
- **UserNotifications** for wellness nudges
- **JSON file persistence** (no external dependencies)
- Zero third-party dependencies
