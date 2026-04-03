# Nibi — Development Progress
## Wednesday, April 2, 2026

---

### Overview

Today's session completed a full code audit (17 improvements), reorganized the app's navigation from 6 tabs to 5, and polished several UI issues across the Breathe, Settings, and Home tabs.

**Commit:** `86bb199` — 20 files changed, 1,278 insertions, 712 deletions. 3 new files created.

---

## Code Audit — 17 Improvements

### 1. Onboarding Goals Wired to Live Settings

Water goal and sleep goal in `WellnessEntry` now read dynamically from `UserDefaults` instead of being hardcoded to 8 glasses / 8 hours. Values are set during the onboarding flow.

### 2. Check-In Time Wired to NudgeManager

Morning check-in notification now reads the user's preferred hour and minute from `UserDefaults` (set in onboarding) instead of always firing at 9:00 AM.

### 3. Breathing Session Saves Meditation Minutes

`MeditationView` now records the completed session duration to `WellnessStore` via `store.updateMeditation()`, so breathing practice counts toward daily wellness data.

### 4. Habits Check-In Step Enabled

Added a 9th step to the daily check-in flow — "Bonus Wellness" — for logging meditation, stretching, reading, and screen break minutes. Pre-fill and summary views updated accordingly.

### 5. Enriched AI Context

Refactored `wellnessContext` into `buildContext(routineStore:customCardStore:)` which now includes daily intention, user notes, fitness class schedule, supplement tracking, and custom card values — giving Nibi much richer conversational awareness.

### 6. Custom Card Data in Exports

Added `allValues(for:)` to `CustomCardStore` so custom wellness card data can be included in CSV/PDF exports.

### 7. DateFormatter Caching

Replaced inline `DateFormatter` creation with `private static let` cached instances across 8 files: `WellnessEntry`, `WellnessStore`, `ChatMessage`, `DashboardView`, `DailyCheckInView`, `DateStripView`, `RoutineStore`, `DataExportService`.

### 8. Streak Query Optimization

`currentStreak` now uses a single batched fetch + in-memory processing instead of N+1 individual day queries.

### 9. Chat Message Caching

Added `_cachedMessages` with `invalidateMessageCache()` to avoid redundant SwiftData fetches on every scroll/render.

### 10. Trends Embedded in Home Screen

Converted standalone `TrendsView` tab into `TrendsSectionView` — a collapsible section at the bottom of the Dashboard. Includes range picker (7/14/30 days), metric picker, line chart, and summary stats. Expanded by default; state persists in `UserDefaults`.

### 11. Supplement History Tracking

`RoutineStore` now archives daily supplement check-offs to `UserDefaults` before resetting each morning. Added `supplementCompletionRate(days:)` for 7-day completion tracking.

### 12. Custom Card Editing

Added `updateCard(id:title:unit:goal:iconName:colorHex:step:)` for in-place property changes without deleting and recreating cards.

### 13. Avatar Mood Reactions

Nibi's eye height now adjusts based on mood — taller when happy, shorter when rough. Mouth was added with mood curves then removed per preference, keeping just expressive eyes for a cleaner look.

### 14. Chat Logic Deduplication

Extracted shared components into new `ChatComponents.swift`:
- `ChatTypingDot`, `ChatThinkingLabel`, `ChatRevealState`
- `ChatPresetStrip`, `ChatTypingIndicator`

Both `ChatView` and `ChatDrawerView` now use these shared components instead of maintaining separate copies.

### 15. Dashboard View Split

Extracted helper views into new `DashboardHelpers.swift`:
- `DayScore`, `WeeklyBar`, `WellnessRing`, `HeartBeatIcon`
- `WiggleModifier` and `View` extensions (`.wiggling()`, `.if()`)

### 16. Accessibility Labels

Added screen reader support to key interactive elements:
- **NibiAvatarView** — "Nibi avatar, feeling [mood]"
- **WellnessCardView** — "[title], [value], [goal]" with tap hints
- **DateStripView cells** — "[weekday], [date]" with selected trait
- **Breathing ball** — "Breathing ball, [phase], [seconds] remaining"
- **WellnessRing** — "Wellness score: [score] out of 100"

### 17. Dead Code Cleanup

Removed: `clearMarch30()`, `QuickActionButton`, `MoodBadge`, `MoodSmilePath`, `MoodFrownPath`, and other unused structs. Updated check-in prompt to neutral "How are you today?" phrasing.

---

## Navigation Reorganization

**Before:** 6 tabs — Home, Chat, Check-In, Trends, Breathe, Settings
(Breathe and Settings pushed to "More" overflow on some devices)

**After:** 5 tabs — Home, Chat, Check-In, Breathe, Settings
All tabs visible directly. Trends content accessible from the Home screen as a collapsible section.

---

## UI Polish

### Nibi Avatar
- Removed mouth — avatar now shows only expressive eyes for a cuter, cleaner look

### Trends Tab Icon
- Changed from `chart.line.uptrend.xyaxis` to `chart.bar.fill` before merging into Home

### Breathe Tab
- Reduced breathing ball from 320pt to 280pt (all three layers scaled proportionally)
- Countdown text reduced from 42pt to 38pt
- Replaced flexible top spacer with fixed 16pt to prevent phase label from hiding behind nav bar
- Moved Stop/Start button and cycle picker (2, 4, 6, 8) higher with fixed 28pt gap above controls
- Remaining flexible space now sits below the cycle picker

### Settings Tab
- Added `.toolbarBackground(.visible, for: .navigationBar)` to prevent list content from scrolling behind transparent nav bar header

---

## Build Fixes

Registered 3 new files in `project.pbxproj` (PBXBuildFile, PBXFileReference, PBXGroup, PBXSourcesBuildPhase) to resolve "Cannot find in scope" build errors:
- `Nibi/Views/TrendsView.swift`
- `Nibi/Views/ChatComponents.swift`
- `Nibi/Views/DashboardHelpers.swift`

Added missing `@Environment` objects (`RoutineStore`, `CustomCardStore`) to preview providers in `ChatView`, `DashboardView`, and `ContentView`.

---

## New Files

| File | Purpose |
|------|---------|
| `Nibi/Views/ChatComponents.swift` | Shared chat UI components (typing dots, thinking label, presets, reveal state) |
| `Nibi/Views/DashboardHelpers.swift` | Extracted dashboard helper views (DayScore, WeeklyBar, WellnessRing, etc.) |
| `Nibi/Views/TrendsView.swift` | TrendsSectionView — embeddable trends section with chart and stats |

---

## Files Changed (20 total)

| File | Changes |
|------|---------|
| `project.pbxproj` | Registered 3 new Swift files |
| `ContentView.swift` | Removed Trends tab, reordered to 5 tabs |
| `ChatMessage.swift` | Cached DateFormatter |
| `WellnessEntry.swift` | Dynamic water/sleep goals from UserDefaults |
| `CustomCardStore.swift` | allValues(), updateCard() |
| `DataExportService.swift` | Cached DateFormatter |
| `NudgeManager.swift` | Dynamic check-in time from UserDefaults |
| `RoutineStore.swift` | Supplement history archival, completion rate, cached formatter |
| `WellnessStore.swift` | buildContext(), message caching, streak optimization, dead code removal |
| `ChatView.swift` | Use shared ChatComponents, added environment objects |
| `DailyCheckInView.swift` | Added habits step, cached formatter, updated summaries |
| `DashboardView.swift` | Embedded TrendsSectionView, removed dead structs, split helpers |
| `DateStripView.swift` | Cached formatter, accessibility labels |
| `MeditationView.swift` | Saves meditation data, reduced ball size, adjusted layout |
| `NibiAvatarView.swift` | Mood-reactive eyes, removed mouth, accessibility |
| `SettingsView.swift` | Visible toolbar background |
| `WellnessCardView.swift` | Accessibility labels and hints |
