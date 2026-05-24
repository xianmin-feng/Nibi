# Nibi — Changelog

---

# Thursday, March 26, 2026

## Summary

Seven updates were shipped today covering data visualization, weather integration, icon redesigns, emoji fixes, and UI polish.

---

## 1. Weekly Score Bar Chart

**Files changed:** `DashboardView.swift`, `WellnessStore.swift` (existing methods used)

Added a "Weekly Overview" section at the bottom of the dashboard that visualizes the last 7 days of wellness scores as an animated bar chart.

- Each day is represented by a vertical bar whose height corresponds to the wellness score (0–100).
- The weekly average score is displayed in the top-right corner of the section header.
- Tapping a bar navigates to that day via `store.selectedDate`, integrating with the existing date strip.
- Today is marked with a small dot below the day label.
- An AI-powered improvement suggestion appears below the chart, analyzing the weakest metric across the week (hydration, movement, sleep, or nutrition) and giving a personalized nudge.
- Empty state message shown when no data is logged.

**New types introduced:**
- `DayScore` — lightweight struct holding date, score, and display metadata for each bar.
- `WeeklyBar` — private SwiftUI view for individual animated bars.
- `WellnessRing` — circular progress gauge (added in a prior session, used by the summary card).

---

## 2. Bar Chart Refinement — Narrower Bars + Blue Gradient

**Files changed:** `DashboardView.swift`

Refined the weekly bar chart based on feedback that the initial version looked too wide and visually heavy.

- Bar width reduced from flexible (full-width stretch) to a fixed **22pt** inside a **36pt** column.
- Parent `HStack` spacing increased from 8pt to 12pt for more breathing room.
- Replaced the per-score color coding (green/yellow/red) with a **soft blue gradient** palette:
  - Normal bars: `#5BB8F5` → `#A8D8FF` (top to bottom)
  - Selected bar: `#3A9FE8` → `#7EC8F8` with a subtle blue border
  - Empty days (score 0): faint gray placeholder
- Score labels and day names use the blue accent when selected, neutral gray otherwise.

---

## 3. Water Drop Icon Redesign

**Files changed:** `CustomIcons.swift`

Replaced the `NibiDropShape` with a cleaner water droplet that is immediately recognizable.

- New shape uses a pointed tip at the top with `addQuadCurve` and a full, round belly at the bottom with `addCurve`.
- The previous version had ambiguous proportions that made it hard to read at small icon sizes.

---

## 4. Full Icon Redesign — All Dashboard Icons

**Files changed:** `CustomIcons.swift`

Redesigned all six custom icon shapes used across the dashboard and check-in screens:

| Icon | Shape | Change |
|------|-------|--------|
| **Heart** (`NibiHeartShape`) | Filled | Smoother, more symmetrical curves using 4 bezier segments |
| **Moon** (`NibiMoonShape`) | Filled | Cleaner crescent with better-proportioned cutout offset |
| **Stress/Brain** (`NibiWaveShape`) | Filled (was stroked) | Replaced abstract wavy line with a head/mind silhouette — round cranium with a small notch and neck line |
| **Movement/Person** (`NibiPersonShape`) | Stroked (was filled) | Replaced blocky rectangles with a clean stick figure: round head, body line, outstretched arms, spread legs. Uses rounded stroke caps |
| **Fork & Knife** (`NibiForkKnifeShape`) | Stroked | Three distinct fork tines with a curved base, proper handle, and knife with curved blade. Rounded stroke caps |
| **Flame** (`NibiFlameShape`) | Filled | Rounder, fuller teardrop with smooth symmetric curves |

Updated `NibiIcon` switch cases to match new fill/stroke rendering for each shape.

---

## 5. Chat Drawer Bottom Spacing Fix

**Files changed:** `DashboardView.swift` (`ChatDrawerView` section)

Fixed extra whitespace at the bottom of the chat drawer when opened.

- Removed `.padding(.bottom, 4)` that was adding explicit space below the content.
- Removed the `.clipShape(RoundedRectangle(...))` and the separate rounded background — the sheet's own `presentationCornerRadius(24)` already handles rounded corners.
- Added `.ignoresSafeArea(.container, edges: .bottom)` so the drawer extends to the bottom edge without system safe area padding.

---

## 6. Check-In Tab Emoji Replacement

**Files changed:** `CustomIcons.swift`, `DailyCheckInView.swift`

Replaced all broken emoji renders in the check-in tab with custom-drawn SwiftUI views.

### New `NibiMoodFace` view
A custom-drawn face icon for each of the 5 moods, rendered inside a tinted circle with a subtle border:

| Mood | Eyes | Mouth |
|------|------|-------|
| **Great** | Tall capsules | Wide upward curve (big smile) |
| **Good** | Round circles | Gentle upward curve |
| **Okay** | Round circles | Flat horizontal line |
| **Low** | Round circles | Slight downward curve |
| **Rough** | Squinted capsules | Deep downward curve (frown) |

### Supporting type: `MoodMouthShape`
A `Shape` that draws the mouth curve for each mood using quad curves and lines.

### Other emoji removals
- Removed "🎉" from the "Check-in complete!" text in the completion view.
- Updated the stress step icon from `.stroke` to `.fill` to match the redesigned `NibiWaveShape`.
- Removed heart rate zone emoji from the dashboard banner (`heartRateService.heartRateZone.emoji`), now showing only the text label.

---

## 7. Weather Widget

**Files created:** `WeatherService.swift`
**Files changed:** `DashboardView.swift`, `CustomIcons.swift`, `NibiApp.swift`, `project.pbxproj`

Added a weather widget to the dashboard showing current temperature, conditions, sunrise, and sunset.

### WeatherService (`@Observable`)
- Uses **CoreLocation** (`CLLocationManager`) to get the user's coordinates with "When In Use" permission.
- Fetches data from the **Open-Meteo API** (free, no API key required):
  - `temperature_2m` — current temperature
  - `apparent_temperature` — feels-like temperature
  - `weather_code` — mapped to human-readable descriptions (e.g., "Clear sky", "Partly cloudy", "Rainy")
  - `sunrise` / `sunset` — today's sun times
- Results are cached for 10 minutes to avoid redundant API calls.
- Implements `CLLocationManagerDelegate` for location updates and authorization changes.

### Dashboard widget
- Compact horizontal card placed below the date strip (only shown for today).
- Left side: large temperature, weather description, and "feels like" label.
- Right side: sunrise and sunset times with custom icons.
- Background gradient adapts to daytime (warm blue/yellow) vs. nighttime (subtle purple).
- Loading state shows a spinner while fetching.

### New custom icon shapes
- `NibiSunShape` — circle with 8 radiating rays
- `NibiSunriseShape` — half-sun above horizon with upward arrow
- `NibiSunsetShape` — half-sun above horizon with downward arrow
- `NibiThermometerShape` — bulb-and-tube thermometer outline

### Project configuration
- `WeatherService.swift` added to Xcode project (PBXFileReference, PBXBuildFile, Services group, Sources build phase).
- `NSLocationWhenInUseUsageDescription` added to both Debug and Release build settings.
- `WeatherService` injected as `@Environment` in `NibiApp.swift` and consumed in `DashboardView`.

---

## Files Modified (March 26)

| File | Status |
|------|--------|
| `Nibi/Services/WeatherService.swift` | **New** |
| `Nibi/Views/DashboardView.swift` | Modified |
| `Nibi/Views/CustomIcons.swift` | Modified |
| `Nibi/Views/DailyCheckInView.swift` | Modified |
| `Nibi/NibiApp.swift` | Modified |
| `Nibi.xcodeproj/project.pbxproj` | Modified |

---

---

# Thursday, March 27, 2026

---

### 1. Wellness Card Interactivity — All Dates

**Problem:** Wellness cards on the dashboard were only interactive (tap left/right to adjust values) when viewing today's date. Switching to any other date made the cards read-only.

**Fix:** Removed the `store.isSelectedDateToday` guard from all card `onMinus`/`onPlus` closures. Cards are now interactive on every date, so you can retroactively log or adjust data for past days.

**Files changed:** `DashboardView.swift`

---

### 2. Stress Card Fix

**Problem:** The Stress card depended on `checkedIn` (which requires a mood to be set via a full check-in) to display values. Even after tapping the card to adjust stress, it still showed "Not logged" because `checkedIn` remained false.

**Fix:** Changed the stress card to use `sel.stressLevel > 0` instead of `checkedIn` for determining display state. Goal text updated from "Check in to log" to "Tap to log".

**Files changed:** `DashboardView.swift`

---

### 3. Check-In Date Awareness

**Problem:** Two issues:
- When switching to a past date on the dashboard and then opening the Check-In tab, it would show "You've already checked in!" for that past date — confusing if you intended to check in for a different day.
- Check-in data was not properly linked to the date being viewed on the dashboard.

**Fix:**
- Check-in now respects `store.selectedDate` — navigate to Friday, check in, and the data saves to Friday.
- Added a **date label** to the Check-In toolbar and completion screen (e.g., "Today", "Yesterday", "Friday, Mar 20") so you always know which date you're checking in for.

**Files changed:** `DailyCheckInView.swift`

---

### 4. Meals & Activity Added to Check-In

**Problem:** The daily check-in only covered Mood, Sleep, Hydration, Stress, Heart Rate, and Notes. Users had no way to log meals or movement during check-in.

**Fix:** Added two new check-in steps (8 total now):
1. Mood
2. Sleep (slider 0–14h)
3. Hydration (slider 0–15 glasses)
4. **Meals** (new — slider 0–6 meals)
5. **Movement** (new — slider 0–120 min in 5-min increments)
6. Stress (slider 1–10)
7. Heart Rate (sync or manual)
8. Notes

Both the completion screen and "already checked in" summary now display meals and activity data. Data flows directly to the Nutrition and Movement wellness cards on the dashboard.

**Files changed:** `DailyCheckInView.swift`

---

### 5. Onboarding Flow (New Feature)

**Description:** A first-launch walkthrough that introduces Nibi and lets users configure their preferences before diving in.

**5 pages:**
1. **Welcome** — Nibi avatar with animated greeting
2. **Meet Nibi** — Feature overview (emotionally aware, nudges, tracking, breathing)
3. **Set Your Goals** — Sliders for daily water target and sleep goal
4. **Check-In Reminder** — Pick morning (9 AM), afternoon (12 PM), or evening (8 PM) reminder time
5. **You're All Set** — Summary of chosen settings

**Details:**
- Settings saved to `UserDefaults` (`nibi_goal_water`, `nibi_goal_sleep`, `nibi_checkin_hour`)
- "Replay Onboarding" button added to Settings for testing
- Smooth animated page transitions with per-page background gradients
- Page indicators with expanding capsule for active page

**Files added:** `OnboardingView.swift`
**Files changed:** `ContentView.swift`, `NibiApp.swift`, `SettingsView.swift`

---

### 6. Dark Mode (New Feature)

**Description:** Full dark mode support with four appearance modes, selectable in Settings > Appearance.

**Modes:**
- **System** — Follows iOS system setting
- **Light** — Always light
- **Dark** — Always dark
- **Auto (Time)** — Automatically switches to dark between 8 PM – 6 AM, light otherwise (checks every 60 seconds)

**Implementation:**
- Created `AppearanceManager` (`@Observable`) with `resolvedColorScheme` and UIKit `overrideUserInterfaceStyle` integration
- Created 5 adaptive color sets in `Assets.xcassets`:
  - `NibiBackground` — light: `#FAF8FF`, dark: `#171523`
  - `NibiSurface` — light: `#FFFFFF`, dark: `#221F31`
  - `NibiTextPrimary` — light: `#2D2B3D`, dark: `#F0EEF8`
  - `NibiTextSecondary` — light: `#8E8BA3`, dark: `#9E9BB5`
  - `NibiCardShadow` — light: `black 5%`, dark: `black 30%`
- Updated `NibiTheme` to use `Color("...")` adaptive references instead of hardcoded hex
- Fixed all hardcoded light-only background colors across the app:
  - Chat view: typing indicator, input field, message bubbles
  - Dashboard chat drawer: typing indicator, input field
  - Check-in: BPM text field, notes editor

**Files added:** `AppearanceManager.swift`, 5 color set `Contents.json` files
**Files changed:** `NibiTheme.swift`, `ContentView.swift`, `NibiApp.swift`, `SettingsView.swift`, `ChatView.swift`, `MessageBubbleView.swift`, `DashboardView.swift`, `DailyCheckInView.swift`

---

### 7. iOS Home Screen Widget (New Feature)

**Description:** An iOS widget showing today's wellness score with a quick "Drink Water" button.

**Widget sizes:**
- **Small** — Score number + label, water/sleep mini stats, "Water" button
- **Medium** — Nibi branding, large score, water/sleep/movement breakdown, "Drink Water" button

**Implementation:**
- Created `NibiWidgetExtension` target with `WidgetKit` and `AppIntents`
- `DrinkWaterIntent` (AppIntent) increments water via shared `UserDefaults` in App Group
- `WidgetData` (shared struct) syncs wellness data from main app to widget
- `WellnessStore.save()` automatically calls `syncWidgetData()` on every data change
- App Group `group.com.nibi.app` configured for data sharing between app and widget
- Updated `project.yml` with widget extension target and shared source group

**Files added:** `NibiShared/WidgetData.swift`, `NibiWidget/NibiWidgetBundle.swift`, `NibiWidget/NibiWellnessWidget.swift`, `NibiWidget/NibiWidget.entitlements`
**Files changed:** `project.yml`, `Nibi.entitlements`, `WellnessStore.swift`, `project.pbxproj`

---

### Summary of All Files Changed (March 27)

| File | Changes |
|---|---|
| `DashboardView.swift` | Card interactivity for all dates, stress card fix, dark mode colors in chat drawer |
| `DailyCheckInView.swift` | Date-aware check-in, meals & movement steps, dark mode colors |
| `DailyCheckInView.swift` | Fixed `NibiWalkShape` → `NibiPersonShape` build error |
| `ContentView.swift` | Onboarding gate, dark mode `preferredColorScheme`, removed hardcoded toolbar color schemes |
| `NibiApp.swift` | Added `AppearanceManager` environment |
| `NibiTheme.swift` | Adaptive color references for dark mode |
| `SettingsView.swift` | Appearance picker, replay onboarding button |
| `ChatView.swift` | Dark mode adaptive colors |
| `MessageBubbleView.swift` | Dark mode adaptive bubble background |
| `WellnessStore.swift` | Widget data sync, `updateSleep` method |
| `project.yml` | Widget extension target |
| `Nibi.entitlements` | App Group capability |

| New Files | Purpose |
|---|---|
| `OnboardingView.swift` | 5-page first-launch walkthrough |
| `AppearanceManager.swift` | Dark mode management with auto-switching |
| `NibiShared/WidgetData.swift` | Shared data layer for widget |
| `NibiWidget/NibiWellnessWidget.swift` | Widget UI and timeline provider |
| `NibiWidget/NibiWidgetBundle.swift` | Widget bundle entry point |
| `NibiWidget/NibiWidget.entitlements` | Widget App Group entitlement |
| 5× `Assets.xcassets/*.colorset/Contents.json` | Adaptive color definitions |

---

---

# Sunday, March 30, 2026

---

### 1. Stress Level Default Fix

**Problem:** New entries created for any date (including future dates) defaulted to `stressLevel: 1`, making it appear as though stress was logged when it wasn't. The wellness card showed "1/10" on days with no check-in.

**Fix:**
- Changed the default `stressLevel` from `1` to `0` in `WellnessEntry`, where `0` now means "not logged."
- Updated the wellness score calculation to only include stress when `stressLevel > 0`.
- Updated the AI wellness context to report stress when `> 0` (was `> 1`).
- Updated check-in summary views to conditionally display stress only when logged.
- Added a one-time migration (`migrateStressDefaults`) to reset `stressLevel` to `0` for all auto-created entries that were never checked in (mood is nil and stress was 1).

**Files changed:** `WellnessEntry.swift`, `WellnessStore.swift`, `DailyCheckInView.swift`

---

### 2. Date Strip Dot Indicator Accuracy

**Problem:** Dots appeared under dates on the calendar strip even when no meaningful data existed — just because an empty `WellnessEntry` row had been auto-created by `ensureEntry(for:)`.

**Fix:** Changed `hasEntry(for:)` from a simple row-existence check to a meaningful-data check. It now returns `true` only if at least one field (mood, sleep, water, movement, stress, meals, or heart rate) has been logged.

**Files changed:** `WellnessStore.swift`

---

### 3. Future Dates Disabled in Calendar

**Problem:** Future dates (tomorrow and beyond) were tappable and selectable in the date strip, even though users can't log data for future days.

**Fix:**
- Changed the date range from `-30...30` to `-30...0` (past 30 days up to today).
- Future dates are non-tappable with a faded appearance (35% opacity).
- Today is always the rightmost date in the strip.

**Files changed:** `DateStripView.swift`

---

### 4. Walking Added to Fitness Routine Presets

**Problem:** "Walking" was not available as a preset option when adding fitness classes in the My Routine section.

**Fix:** Added "Walking" with a `figure.walk` icon and soft green color (`#68D391`) to the `FitnessClass.presets` array.

**Files changed:** `RoutineStore.swift`

---

### 5. Chat Presets Visibility Fix

**Problem:** Preset topic buttons in the chat drawer sometimes didn't appear when the drawer opened, and disappeared permanently after sending a message.

**Root causes:**
1. Presets were wrapped in a conditional `if` block that removed them from the view hierarchy entirely — SwiftUI's sheet presentation animation would miss the initial render.
2. `sendMessage()` never dismissed the keyboard, so `isInputFocused` stayed `true` and presets remained hidden.

**Fix:**
- Changed presets from conditional `if` to always-present views with opacity/height animation — they hide smoothly when keyboard is up, AI is processing, or typewriter is active.
- Added `isInputFocused = false` at the start of `sendMessage()` in both `ChatView` and `ChatDrawerView` to dismiss the keyboard on send.

**Files changed:** `ChatView.swift`, `DashboardView.swift`

---

### 6. Wellness Card Drag Opacity Fix

**Problem:** When long-pressing a wellness card on the dashboard, the card's opacity dropped to 0.4 and stayed there even after releasing, due to animated state transitions and ARC timing of the `DragEndDetector`.

**Fix:**
- Disabled drag-and-drop entirely when not in edit mode — `.onDrag` and `.onDrop` are only attached when `isEditingGrid` is true (using a new `.if()` View extension).
- Removed `withAnimation` wrappers from drag-end handlers for instant opacity reset.
- Added `.animation(.none, value: draggingCard)` to prevent parent animations from affecting opacity.

**Files changed:** `DashboardView.swift`

---

### 7. Wellness Score Accuracy Overhaul

**Problem:** The old scoring used a dynamic denominator — only logged categories counted toward the total. This meant logging just one thing perfectly (e.g., 8 glasses of water) gave a score of 100, which was misleading.

**Fix:** Redesigned with a fixed-denominator system:

| Category | Max Points | Notes |
|---|---|---|
| Mood | 20 | Great=20, Good=16, Okay=12, Low=8, Rough=4 |
| Sleep | 25 | Bell curve — 7-9h scores 95-100%, gentle taper outside |
| Hydration | 15 | Linear to goal (8 glasses) |
| Movement | 10 | Linear to goal (30 min) |
| Nutrition | 5 | Linear to goal (3 meals) |
| Stress | 10 | Inverse — lower stress = higher score |
| Meditation | 4 | Bonus, only when logged |
| Stretch | 3 | Bonus, only when logged |
| Reading | 3 | Bonus, only when logged |
| Screen breaks | 3 | Bonus, only when logged |
| Heart rate | 2 | Resting 50-80 BPM = full bonus |

All core metrics always count in the denominator. Unlogged categories contribute 0 points, pulling the score down and encouraging complete tracking. Heart rate is now factored into the score for the first time.

**Files changed:** `WellnessEntry.swift`

---

### 8. Redo Check-In Data Accuracy

**Problem:** After redoing a check-in with lower values, the wellness cards didn't update — the old higher values were preserved because `saveCheckIn` used `max(old, new)` for most fields.

**Fix:** Changed `saveCheckIn` to directly write the new values instead of taking the maximum. Redo check-in now fully replaces the previous data.

**Files changed:** `WellnessStore.swift`

---

### 9. App Icon Restored

**Problem:** The `AppIcon.png` file was missing from the `AppIcon.appiconset` folder (only `Contents.json` existed), causing "AppIcon did not have any applicable content" build errors and no icon in notifications.

**Fix:** Generated and placed a proper 1024x1024 PNG app icon featuring the Nibi avatar (lavender circle with eyes and warm glow) in the correct asset catalog location.

**Files changed:** `Assets.xcassets/AppIcon.appiconset/AppIcon.png`

---

### 10. Data Cleanup Utility

**Added** a reusable `clearEntry(for:)` function to `WellnessStore` for deleting all data for a specific date. Used with a one-time migration to clean up stale auto-created entries for 3/30 and 3/31.

**Files changed:** `WellnessStore.swift`

---

### 11. Code Quality — Warning Reduction

**Problem:** Multiple compiler warnings from unused variables, captured mutable vars in timer closures, etc.

**Fixes:**
- Removed unused `scrollProxy` state variable from `ChatView`.
- Removed unused `targetVolume` and `_ = self` from `AmbientPlayer`.
- Replaced captured `var` counters in Timer closures with reference-type wrappers (`RevealState`, `DrawerRevealState`, `FadeCounter`) to eliminate concurrency warnings.

**Files changed:** `ChatView.swift`, `DashboardView.swift`, `AmbientPlayer.swift`

---

### Summary of Files Changed (March 30 — 12 files)

| File | Changes |
|---|---|
| `WellnessEntry.swift` | Stress default 1→0, new fixed-denominator scoring with HR |
| `WellnessStore.swift` | `hasEntry` accuracy, `clearEntry`, `saveCheckIn` direct write, stress migration, data cleanup |
| `DailyCheckInView.swift` | Conditional stress display in summaries |
| `DateStripView.swift` | Past-only range, future dates disabled and faded |
| `DashboardView.swift` | Drag disabled outside edit mode, presets always-present, reveal state wrappers |
| `ChatView.swift` | Presets always-present, keyboard dismiss on send, reveal state wrapper |
| `RoutineStore.swift` | Walking added to fitness presets |
| `AmbientPlayer.swift` | Removed unused vars, FadeCounter class for timer closures |
| `AppIcon.appiconset/AppIcon.png` | Restored missing app icon |

---

---

# Monday, March 31, 2026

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

---

---

# Wednesday, April 2, 2026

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

---

---

# Thursday, April 3, 2026

---

### Overview

Today's session added two new LLM providers (Claude and Gemini), improved the API key entry experience in Settings, and added development-time key loading via environment variables and bundled files.

---

## New LLM Providers

### Claude (Anthropic)

Added full support for the Anthropic Messages API, which uses a different protocol from the existing OpenAI-compatible providers:

- **Endpoint:** `https://api.anthropic.com/v1/messages`
- **Auth:** `x-api-key` header (not Bearer token) + `anthropic-version` header
- **Request format:** System prompt in top-level `system` field, not as a message
- **Response format:** `content[0].text` (array of content blocks)
- **Models:** claude-sonnet-4-6, claude-haiku-4-5, claude-opus-4-6
- **Default:** claude-sonnet-4-6-20250514

Both `callLLM()` and `testConnection()` handle Claude's distinct auth headers and body format.

### Gemini (Google)

Added via Google's OpenAI-compatible endpoint — no special request/response handling needed:

- **Endpoint:** `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions`
- **Auth:** Standard Bearer token
- **Models:** gemini-2.0-flash (default), gemini-2.0-flash-lite, gemini-2.5-flash-preview, gemini-2.5-pro-preview
- **Signup:** aistudio.google.com (free tier available)

---

## Settings UI Improvements

### API Key Entry

The API key field was replaced from `SecureField` to `TextEditor` to fix paste issues on iOS Simulator. Additional entry methods added:

- **TextEditor** with placeholder overlay for reliable Cmd+V paste support
- **"Load from file" button** (debug only) — reads key from the app's Documents directory

### Visibility Toggle

Added eye icon button to toggle between `SecureField` (hidden) and `TextField` (visible) for the API key — later replaced by `TextEditor` for better paste reliability.

---

## Developer Key Loading

### Environment Variables

Added support for loading API keys from Xcode scheme environment variables on launch:

- `NIBI_CLAUDE_KEY` — auto-selects Claude provider and saves to Keychain
- `NIBI_GEMINI_KEY` — auto-selects Gemini provider and saves to Keychain

Both keys can be set simultaneously; each is saved to Keychain independently.

### Bundled keys.txt

Added `keys.txt` file-based key loading for development:

- Location: `Nibi/Resources/keys.txt`
- Format: `Provider=key` (one per line, e.g. `Claude=sk-ant-...`)
- Loaded at init, saved to Keychain, auto-selects provider
- File added to `.gitignore` to prevent accidental commits

---

## Files Changed

| File | Changes |
|------|---------|
| `Nibi/Services/AIService.swift` | Added `claude` and `gemini` enum cases with all provider properties; Claude-specific auth headers and body format in `callLLM()` and `testConnection()`; Anthropic response parsing in `extractContent()`; env var and keys.txt loading in `init()` |
| `Nibi/Views/SettingsView.swift` | Replaced SecureField with TextEditor for API key input; added visibility toggle, clipboard paste button, manual entry sheet, and "Load from file" debug button |
| `Nibi/Resources/keys.txt` | New file — placeholder for development API keys |
| `.gitignore` | New file — excludes keys.txt from version control |
| `README.md` | Updated AI configuration section with all 6 providers, dev key loading instructions, and architecture description |
