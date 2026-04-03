# Nibi Development Log — Thursday, March 26, 2026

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

## Files Modified (Complete List)

| File | Status |
|------|--------|
| `Nibi/Services/WeatherService.swift` | **New** |
| `Nibi/Views/DashboardView.swift` | Modified |
| `Nibi/Views/CustomIcons.swift` | Modified |
| `Nibi/Views/DailyCheckInView.swift` | Modified |
| `Nibi/NibiApp.swift` | Modified |
| `Nibi.xcodeproj/project.pbxproj` | Modified |
