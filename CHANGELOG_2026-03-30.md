# Nibi — Development Progress
## Sunday, March 30, 2026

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

### Summary of Files Changed (12 files)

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
