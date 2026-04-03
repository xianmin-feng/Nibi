# Nibi — Development Progress
## Thursday, March 27, 2026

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

### Summary of All Files Changed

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
