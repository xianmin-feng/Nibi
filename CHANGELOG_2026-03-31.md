# Nibi — Development Progress
## Monday, March 31, 2026

---

### Overview

Today's session focused on a comprehensive code audit that addressed 17 improvement areas across performance, architecture, features, accessibility, and UI polish. The app's tab navigation was also streamlined from 6 tabs to 5 by embedding the Trends view into the Home screen.

**Commit:** `86bb199` — refactor: code audit improvements, embed Trends in Home, UI polish

**Summary:** 20 files changed, 1,278 insertions, 712 deletions. 3 new files created.

---

### 1. Onboarding Goals Wired to Live Settings

**Before:** Water goal was hardcoded to 8 glasses and sleep goal to 8 hours in `WellnessEntry`.

**After:** Both goals now read dynamically from `UserDefaults` (keys: `nibi_goal_water`, `nibi_goal_sleep`), which are set during the onboarding flow. If no value is stored, the previous defaults are used as fallback.

**Files changed:** `WellnessEntry.swift`

---

### 2. Check-In Time Wired to NudgeManager

**Before:** The morning check-in notification was hardcoded to 9:00 AM.

**After:** `NudgeManager.scheduleMorningCheckIn()` now reads `nibi_checkin_hour` and `nibi_checkin_minute` from `UserDefaults`, set during onboarding. Falls back to 9:00 AM if not configured.

**Files changed:** `NudgeManager.swift`

---

### 3. Breathing Session Saves Meditation Minutes

**Before:** Completing a breathing session had no effect on wellness data.

**After:** `MeditationView` now has access to `WellnessStore` via `@Environment` and calls `store.updateMeditation(meditationMins)` when a session finishes. Duration is calculated as `max(1, elapsedTotal / 60)`.

**Files changed:** `MeditationView.swift`

---

### 4. Habits Check-In Step Enabled

**Before:** The daily check-in had 8 steps and no way to log bonus wellness activities.

**After:** Added a 9th step — "Bonus Wellness" — for logging meditation minutes, stretching minutes, reading minutes, and screen breaks. The `prefillForm()` and completion/summary views were updated to include these metrics.

**Files changed:** `DailyCheckInView.swift`

---

### 5. Enriched AI Context

**Before:** `WellnessStore.wellnessContext` provided basic wellness data to the AI.

**After:** Refactored into `buildContext(routineStore:customCardStore:)` which dynamically includes:
- Daily intention text
- User notes from the entry
- Fitness class schedule from `RoutineStore`
- Supplement tracking data and completion rate
- Custom card values from `CustomCardStore`

Both `ChatView` and `ChatDrawerView` now pass `RoutineStore` and `CustomCardStore` to this method.

**Files changed:** `WellnessStore.swift`, `ChatView.swift`, `DashboardView.swift`

---

### 6. Custom Card Data in Exports

**Before:** Custom wellness cards were not included in data exports.

**After:** Added `allValues(for:)` method to `CustomCardStore` that returns all card titles, values, goals, and units for a given date — ready for CSV/PDF export integration.

**Files changed:** `CustomCardStore.swift`

---

### 7. DateFormatter Caching

**Before:** `DateFormatter` instances were created inline on every call across 8+ locations, which is expensive.

**After:** Replaced with `private static let` cached formatters in:
- `WellnessEntry.swift` (dateKeyFormatter)
- `WellnessStore.swift` (timeContextFormatter)
- `ChatMessage.swift` (timeFormatter)
- `DashboardView.swift` (selectedDateFormatter, dayAbbreviationFormatter, shortDateFormatter)
- `DailyCheckInView.swift` (checkInDateFormatter)
- `DateStripView.swift` (dayOfWeekFormatter)
- `RoutineStore.swift` (dateStampFormatter)
- `DataExportService.swift` (dateStampFormatter)

**Files changed:** 8 files listed above

---

### 8. Streak Query Optimization

**Before:** `currentStreak` in `WellnessStore` issued individual fetches for each day going backwards (N+1 pattern).

**After:** Now uses a single `FetchDescriptor` to batch-fetch recent entries, then processes date keys in memory to determine the streak length.

**Files changed:** `WellnessStore.swift`

---

### 9. Chat Message Caching

**Before:** `chatMessages` re-fetched from SwiftData on every property access.

**After:** Introduced `_cachedMessages` with `invalidateMessageCache()`. The cache is cleared when messages are added or chat is cleared, avoiding redundant fetches during scroll and render.

**Files changed:** `WellnessStore.swift`

---

### 10. Trends Embedded in Home Screen

**Before:** Trends was a standalone tab (tab 4 of 6) with its own `NavigationStack`.

**After:** Renamed to `TrendsSectionView` and embedded as a collapsible section at the bottom of the Dashboard, below the Weekly Overview. Includes:
- Collapsible header with chevron (expanded by default)
- Range picker (7 / 14 / 30 days)
- Metric picker (Score, Sleep, Water, Movement, Stress, Meals, Meditation)
- Line chart with gradient fill and data points
- Summary stats grid (Average, Best, Lowest, Days Logged)

Collapse state persists in `UserDefaults` (key: `nibi_trends_expanded_v2`).

**Files changed:** `TrendsView.swift`, `DashboardView.swift`, `ContentView.swift`

---

### 11. Supplement History Tracking

**Before:** `RoutineStore.checkedSupplements` reset daily with no record of past completions.

**After:** Added `archiveSupplementHistory(date:)` and `loadSupplementHistory()` methods that persist check-off history in `UserDefaults` (key: `nibi_supplement_history`). History is archived before daily reset. Added `supplementCompletionRate(days:)` for calculating the 7-day completion rate.

**Files changed:** `RoutineStore.swift`

---

### 12. Custom Card Editing

**Before:** Changing a custom card's name, goal, color, or icon required deleting it and creating a new one.

**After:** Added `updateCard(id:title:unit:goal:iconName:colorHex:step:)` method to `CustomCardStore` for in-place property updates.

**Files changed:** `CustomCardStore.swift`

---

### 13. Avatar Mood Reactions

**Before:** `NibiAvatarView` accepted a `mood` parameter but rendered the same face regardless.

**After:** Eye height now varies by mood (taller when happy, shorter when stressed). A `MouthCurve` shape was added for mood-based expressions (smile, neutral, frown). The mouth was subsequently removed per user preference, keeping only the expressive eyes for a cleaner, cuter look.

**Files changed:** `NibiAvatarView.swift`

---

### 14. Chat Logic Deduplication

**Before:** `ChatView` and `ChatDrawerView` each had their own copies of typing dots, thinking label, preset strip, and reveal state logic.

**After:** Extracted shared components into a new `ChatComponents.swift`:
- `ChatTypingDot` — animated dot for typing indicator
- `ChatThinkingLabel` — "Nibi is thinking..." label
- `ChatRevealState` — character index tracking for typewriter effect
- `ChatPresetStrip` — horizontal scrollable preset topic buttons
- `ChatTypingIndicator` — combined avatar + dots typing indicator

Both `ChatView` and `ChatDrawerView` now use these shared components.

**New file:** `Nibi/Views/ChatComponents.swift`

---

### 15. Dashboard View Split

**Before:** `DashboardView.swift` contained many helper structs making it over 1,500 lines.

**After:** Extracted into `DashboardHelpers.swift`:
- `DayScore` — data struct for weekly chart
- `WeeklyBar` — individual bar in the weekly chart
- `WellnessRing` — circular progress indicator for wellness score
- `HeartBeatIcon` — animated heart rate icon
- `WiggleModifier` — edit mode wiggle animation
- `View` extensions for `.wiggling()` and `.if()` conditional modifier

**New file:** `Nibi/Views/DashboardHelpers.swift`

---

### 16. Accessibility Labels

Added `accessibilityElement`, `accessibilityLabel`, and `accessibilityHint` modifiers to key interactive elements:

| Component | Label |
|-----------|-------|
| `NibiAvatarView` | "Nibi avatar, feeling [mood]" |
| `WellnessCardView` | "[title], [value], [goal]" with interaction hints |
| `DateStripView` (DateCell) | "[weekday], [date]" with selected trait |
| `MeditationView` (breathing ball) | "Breathing ball, [phase], [seconds] remaining" |
| `WellnessRing` | "Wellness score: [score] out of 100" |

**Files changed:** `NibiAvatarView.swift`, `WellnessCardView.swift`, `DateStripView.swift`, `MeditationView.swift`, `DashboardHelpers.swift`

---

### 17. Dead Code Cleanup

Removed unused code:
- `clearMarch30()` — temporary debug function in `WellnessStore`
- `QuickActionButton` — unused struct in `DashboardView`
- `MoodBadge`, `MoodSmilePath`, `MoodFrownPath` — replaced by `NibiAvatarView` mood reactions
- Updated `checkInPrompt` from "Feeling great today" to "How are you today?" for neutrality

**Files changed:** `WellnessStore.swift`, `DashboardView.swift`

---

### Navigation Streamlining

**Before:** 6 tabs — Home, Chat, Check-In, Trends, Breathe, Settings (Breathe/Settings pushed to "More" overflow on some devices).

**After:** 5 tabs — Home, Chat, Check-In, Breathe, Settings. All visible directly in the tab bar. Trends content accessible from the Home screen.

**Files changed:** `ContentView.swift`

---

### Breathe Tab UI Fixes

- Reduced breathing ball from 320pt to 280pt (outer glow, inner rings, and core all scaled down proportionally)
- Replaced flexible top `Spacer()` with fixed 16pt spacing to prevent phase label from hiding behind the nav bar
- Moved Stop/Start button and cycle picker (2, 4, 6, 8) higher by replacing the bottom flexible `Spacer()` with a fixed 28pt gap
- Countdown text reduced from 42pt to 38pt

**Files changed:** `MeditationView.swift`

---

### Settings Header Fix

Added `.toolbarBackground(.visible, for: .navigationBar)` to `SettingsView` to prevent the first list section from scrolling behind a transparent navigation bar.

**Files changed:** `SettingsView.swift`

---

### Xcode Project Updates

Registered 3 new Swift files in `project.pbxproj` across all required sections (PBXBuildFile, PBXFileReference, PBXGroup, PBXSourcesBuildPhase):
- `TrendsView.swift`
- `ChatComponents.swift`
- `DashboardHelpers.swift`

**Files changed:** `Nibi.xcodeproj/project.pbxproj`
