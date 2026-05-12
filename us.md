# Dewy - Plant Water Reminder - iOS Development Guide

## Executive Summary

**Dewy** is a minimalist, offline-first plant watering reminder app for iOS that solves the core problem of forgetting to water houseplants. Unlike competitors that charge $20-30/year subscriptions, Dewy offers a free tier (up to 3 plants) with a one-time $2.99 Pro upgrade — no subscriptions, no accounts, no cloud dependency.

**Product Vision**: "Never kill a plant again" — Any core operation must complete within 3 seconds. Open app → see thirsty plants → one-tap water → close app.

**Target Markets**: US, UK, Germany

**Key Differentiators**:
- Completely offline — zero data upload, zero tracking, zero accounts
- One-time Pro purchase ($2.99) vs competitors' $20-30/year subscriptions
- Smart Schedule Engine that learns watering patterns and adjusts intervals
- Home Screen Widget for at-a-glance plant status
- 3-second rule: core operations complete in under 3 seconds
- Built-in plant database (200+ species) with recommended watering intervals

## Competitive Analysis

| App | Strengths | Weaknesses | Our Advantage |
|-----|-----------|------------|---------------|
| Planta | Excellent reminder system, light meter, weather-based adjustments, beginner-friendly | Premium required for full features ($7.99/mo or $35.99/yr), limited free plant slots, excessive reminders | Dewy Pro is $2.99 one-time vs Planta's $36/yr; no account required; offline-first |
| Blossom | Care guides, problem diagnosis, weather conditions, pet toxicity info | Paid plan required for identification and core care features ($3.99+ IAP) | Dewy free tier covers core watering reminders; no subscription wall |
| Flora | Gamification (badges, quests), community garden, detailed care guides | Watering reminders and unlimited diagnoses are paid features | Dewy focuses on simplicity — no gamification bloat, reminders are free |
| Plant Reminder | Smart adaptive watering, AI suggestions, cloud sync, no subscription | Requires cloud (Supabase), social features add complexity | Dewy is fully offline; simpler, privacy-first; no external dependencies |
| Plantin | Timely reminders, care guides, problem diagnosis | Subscription model, feature-heavy | Dewy's minimalist approach — only what matters: water reminders |

## Feature Inventory

### Primary Features

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 1 | Add Plant | 1. Tap + button → 2. Take/Select photo (optional) → 3. Search plant name in database → 4. Adjust watering interval → 5. Tap Done | Plant name, species, photo (optional), water interval days, light need | Search local JSON database for species match; auto-fill recommended interval; create Plant @Model | Plant appears in list sorted by nextWaterDate; notification scheduled; widget refreshed | SwiftData Plant @Model | Plant saved, notification scheduled, widget shows new plant |
| 2 | Water Plant (One-Tap) | 1. See plant in "Thirsty" section → 2. Tap Water button | Plant ID, current date | Create CareEvent(.water); update Plant.lastWateredDate; calculate nextWaterDate; cancel old notification; schedule new notification; trigger SmartSchedule analysis | Plant moves to "Happy" section; "Watered today" label shown; same-day lock prevents re-watering | SwiftData CareEvent @Model + Plant update | CareEvent created, Plant updated, notification rescheduled, widget refreshed |
| 3 | Water Plant (Notification Action) | 1. Receive notification → 2. Tap "Watered" button | Plant ID from notification userInfo | Same as Feature 2 but triggered from notification action; handled in background | Confirmation haptic; no app launch needed | Same as Feature 2 | Plant marked watered without opening app |
| 4 | Smart Schedule Suggestions | 1. After 5+ watering records → 2. View plant detail → 3. See suggestion → 4. Tap "Apply" or dismiss | Plant watering history (CareEvents), current interval, season | Calculate weighted average of actual intervals; apply seasonal factor; compute confidence score; if confidence > 0.7 auto-adjust, else show suggestion | Suggested interval with reason text; confidence score | Plant.waterIntervalDays updated if applied | After 5+ records, suggestion appears; applying changes interval and reschedules notification |
| 5 | Notification Scheduling | Automatic on plant add/water; configurable in Settings | Plant.nextWaterDate, user preference time (default 8:00 AM) | Schedule UNCalendarNotificationTrigger; aggregate same-day plants into one notification; include "Watered" and "Snooze" actions | Local notification delivered at scheduled time | UNUserNotificationCenter pending requests | Notifications fire at correct time; actions work; snooze reschedules in 4 hours |
| 6 | Home Screen Widget | 1. Add Dewy widget to Home Screen → 2. See thirsty plants at a glance | Plant data from SwiftData | Query plants where nextWaterDate <= now; map to ThirstyPlant structs | Widget shows thirsty plant count and names; "All plants happy!" when none thirsty | WidgetKit timeline with 4-hour refresh | Widget displays correct data; updates after watering; supports small and medium sizes |
| 7 | Plant Detail View | 1. Tap plant in list → 2. See detail with photo, schedule, history | Plant @Model with CareEvents | Display plant info; load care history; run SmartSchedule analysis | Plant photo, watering interval, light need, care history calendar, smart suggestions | Read from SwiftData | All plant data displayed; care history shows calendar; suggestions appear when eligible |
| 8 | Settings | 1. Tap Settings tab → 2. Configure notification time, view Pro upgrade | User preferences | Store notification time in UserDefaults/AppStorage; handle Pro purchase via StoreKit | Notification time preference; Pro status; app info | UserDefaults / StoreKit | Notification time change reschedules all notifications; Pro purchase unlocks features |
| 9 | Pro Upgrade (IAP) | 1. Tap Pro upgrade in Settings → 2. Confirm purchase → 3. Features unlocked | StoreKit product ID | Process StoreKit transaction; update Pro status; unlock unlimited plants, fertilize reminders, iCloud sync, etc. | Pro features enabled; purchase receipt stored | StoreKit / Keychain | One-time purchase of $2.99; all Pro features unlocked; persists across reinstalls |
| 10 | Fertilize Reminder (Pro) | 1. View plant detail → 2. Tap "Feed" button → 3. Set feed interval | Plant ID, feed interval days | Create CareEvent(.fertilize); update Plant.lastFedDate; schedule fertilize notification | Feed event recorded; next feed date calculated | SwiftData CareEvent + Plant update | Fertilize events tracked separately; notifications scheduled for feeding |
| 11 | iCloud Sync (Pro) | 1. Enable in Settings → 2. Data syncs across devices automatically | CloudKit private database | Sync Plant and CareEvent records via CloudKit; resolve conflicts by latest timestamp | Data available on all devices signed into same Apple ID | CloudKit Private Database | Data syncs when on WiFi; local data unaffected by sync failure |
| 12 | Data Export (Pro) | 1. Settings → 2. Tap Export → 3. Choose JSON or CSV | All Plant and CareEvent data | Serialize to JSON or CSV format; present share sheet | File exported via UIActivityViewController | File generation | Exported file contains all plants and care events; share sheet appears |
| 13 | Care History Calendar | 1. View plant detail → 2. Scroll to Care History section → 3. See monthly calendar | CareEvents for selected plant | Group events by month; display on calendar grid with water/fertilize icons | Calendar view with care event markers | Read from SwiftData | Calendar shows correct dates; water and fertilize events distinguished |
| 14 | Plant Database Search | 1. In Add Plant → 2. Type in search field → 3. Select from results | Search text | Filter local JSON database by name (case-insensitive, partial match); return matching species with recommended intervals | Search results list with species name and water interval | Local JSON bundle (plants.json) | Results appear as user types; selecting a species auto-fills interval |
| 15 | Welcome / Onboarding | 1. First launch → 2. See welcome screen → 3. Tap "Add Your First Plant" | None (first launch detection) | Check if plants count == 0; show welcome view with single CTA button | Welcome screen with "Add Your First Plant" button | UserDefaults (hasSeenWelcome) | Welcome shows only on first launch; tapping button opens AddPlantView |

### Sub-Features & Detail Interactions

| # | Parent Feature | Sub-Feature | Detail Description | Interaction Pattern |
|---|---------------|-------------|-------------------|--------------------|
| 1.1 | Add Plant | Photo capture | Take photo with camera or select from photo library; photo is optional (skip allowed) | Tap camera/photo button; UIImagePickerController or PhotosPicker |
| 1.2 | Add Plant | Custom plant name | If species not found in database, user can enter custom name and manual interval | Type in text field; toggle custom mode |
| 1.3 | Add Plant | Interval adjustment | Slider or stepper to adjust recommended watering interval (1-30 days) | Drag slider or tap +/- buttons |
| 2.1 | Water Plant | Same-day lock | If plant already watered today, Water button shows "Watered today" and is disabled | Visual: grayed out button with checkmark |
| 2.2 | Water Plant | Batch watering | Multiple thirsty plants shown with inline Water buttons; tap each to water individually | Tap each row's Water button |
| 3.1 | Notification Action | Snooze | "Remind Later" action reschedules notification 4 hours later | Tap "Remind Later" in notification |
| 5.1 | Notifications | Aggregated notifications | Multiple plants due same day → single notification listing all | Automatic; no user action needed |
| 5.2 | Notifications | Overdue compensation | On app launch, check for overdue plants and show immediate alert | Automatic on app foreground |
| 6.1 | Widget | Tap to open app | Tapping widget opens app to plant list | Tap widget |
| 7.1 | Plant Detail | Edit plant | Change name, species, interval, photo, room, notes | Tap edit button or inline fields |
| 7.2 | Plant Detail | Delete plant | Remove plant and all associated care events with confirmation | Swipe to delete or tap delete button |
| 8.1 | Settings | Notification permission status | Show current notification permission state; prompt to enable if denied | Visual indicator in settings |
| 9.1 | Pro Upgrade | Free tier limit | Show limit message when trying to add 4th plant on free tier | Alert with Pro upgrade CTA |

### Cross-Feature Dependencies

| Dependency | Source Feature | Target Feature | Data Passed | Trigger Condition |
|------------|---------------|----------------|-------------|-------------------|
| Add plant → appears in list | Add Plant | Plant List | New Plant object | Plant saved to SwiftData |
| Add plant → notification scheduled | Add Plant | Notification Scheduling | Plant.nextWaterDate | Plant created |
| Add plant → widget updated | Add Plant | Widget | Plant data | Plant saved |
| Water plant → notification rescheduled | Water Plant | Notification Scheduling | Updated nextWaterDate | CareEvent created |
| Water plant → widget updated | Water Plant | Widget | Updated Plant state | CareEvent created |
| Water plant → smart schedule triggered | Water Plant | Smart Schedule | CareEvent history | CareEvent count >= 5 |
| Notification action → plant watered | Notification Action | Water Plant | Plant ID from userInfo | User taps "Watered" |
| Pro upgrade → unlimited plants | Pro Upgrade | Add Plant | isPro status | Purchase completed |
| Pro upgrade → fertilize enabled | Pro Upgrade | Fertilize Reminder | isPro status | Purchase completed |
| Pro upgrade → iCloud sync | Pro Upgrade | iCloud Sync | isPro status | Purchase completed |
| Settings time change → reschedule all | Settings | Notification Scheduling | Preferred notification time | Time changed |

## Apple Design Guidelines Compliance

- **HIG Widgets**: Use StaticConfiguration for non-configurable widget; support systemSmall and systemMedium; use containerBackground; 4-hour timeline refresh policy; system font styles (headline, body, caption)
- **HIG Notifications**: Request authorization at appropriate time; use notification categories with actions; provide "Watered" and "Snooze" actions; aggregate same-day notifications; respect user's notification preferences
- **HIG Navigation**: Use NavigationStack with toolbar for primary navigation; sheet for modal flows (Add Plant); ContentUnavailableView for empty states
- **HIG Lists**: Use insetGrouped list style; Section headers with SF Symbols; swipe actions for delete; inline buttons for primary actions
- **HIG Data Entry**: Use PhotosPicker for image selection; search field with real-time filtering; stepper/slider for numeric input; avoid forced registration
- **HIG Privacy**: All data stored locally; no analytics tracking; no account creation; Keychain for sensitive data; iCloud sync only with explicit user consent (Pro)
- **HIG Accessibility**: Dynamic Type support; VoiceOver labels on interactive elements; sufficient color contrast; SF Symbols with accessibility labels
- **HIG Dark Mode**: Full dark mode support with semantic colors; asset catalog color variants; proper background and text color adaptation

## Technical Architecture

- **Language**: Swift 5.9+ (Swift 6 strict concurrency)
- **Framework**: SwiftUI (primary), no UIKit
- **Data**: SwiftData (@Model for Plant, CareEvent), UserDefaults for preferences
- **Notifications**: UserNotifications (local only, zero server)
- **Widget**: WidgetKit with StaticConfiguration
- **IAP**: StoreKit 2 for Pro upgrade
- **Sync**: CloudKit Private Database (Pro only)
- **Security**: Keychain for IAP receipt storage
- **Image**: PhotosUI (PhotosPicker), no third-party image libraries
- **Concurrency**: async/await, @MainActor, no completion handlers
- **Architecture**: MVVM + Service Layer

## Module Structure

```
Dewy/
├── DewyApp.swift                    # App entry, SwiftData container
├── Models/
│   ├── Plant.swift                  # @Model: Plant entity
│   ├── CareEvent.swift              # @Model: CareEvent entity
│   ├── PlantSpecies.swift           # Codable: species from JSON
│   └── Enums.swift                  # CareType, LightNeed, etc.
├── ViewModels/
│   ├── PlantListViewModel.swift     # @Observable @MainActor
│   ├── AddPlantViewModel.swift      # @Observable @MainActor
│   ├── PlantDetailViewModel.swift   # @Observable @MainActor
│   └── SettingsViewModel.swift      # @Observable @MainActor
├── Views/
│   ├── PlantListView.swift          # Main plant list
│   ├── AddPlantView.swift           # Add plant flow
│   ├── PlantDetailView.swift        # Plant detail + history
│   ├── SettingsView.swift           # Settings + Pro
│   ├── WelcomeView.swift            # First-launch onboarding
│   └── Components/
│       ├── PlantRowView.swift       # Plant list row
│       ├── WateringStatusBadge.swift # Thirsty/happy badge
│       ├── CareHistoryCalendar.swift # Monthly calendar
│       └── ProUpgradeView.swift     # Pro purchase sheet
├── Services/
│   ├── NotificationService.swift    # UNUserNotificationCenter wrapper
│   ├── SmartScheduleEngine.swift    # Watering pattern learning
│   ├── PlantDatabaseService.swift   # Local JSON plant database
│   ├── StoreKitService.swift        # IAP management
│   ├── CloudKitService.swift        # iCloud sync (Pro)
│   └── DataExportService.swift      # JSON/CSV export (Pro)
├── Utilities/
│   ├── DateFormatters.swift         # Shared date formatters
│   ├── Constants.swift              # App constants
│   └── Extensions.swift             # SwiftUI/Foundation extensions
├── Resources/
│   ├── plants.json                  # Built-in plant database (200+ species)
│   ├── Assets.xcassets              # App icons, colors, images
│   └── Info.plist                   # App configuration
└── DewyWidget/
    ├── DewyWidget.swift             # Widget bundle
    ├── DewyProvider.swift           # Timeline provider
    └── DewyWidgetEntryView.swift    # Widget UI
```

## Data Flow Diagram

### Feature 1: Add Plant
```
┌───────────────────────────────────────────────────────────┐
│  User Input                                                │
│  └── Plant name, optional photo, species selection         │
│       │                                                    │
│  ViewModel Processing                                      │
│  └── AddPlantViewModel → search database → validate       │
│       │                                                    │
│  Model/Persistence                                         │
│  └── Plant @Model → SwiftData save → CareEvent (none yet) │
│       │                                                    │
│  Service Calls                                             │
│  └── NotificationService.scheduleWateringReminder()        │
│  └── WidgetCenter.reloadAllTimelines()                     │
│       │                                                    │
│  Display Output                                            │
│  └── Plant appears in list sorted by nextWaterDate         │
│       │                                                    │
│  Cross-Feature Output                                      │
│  └── Notification scheduled, widget updated                │
└───────────────────────────────────────────────────────────┘
```

### Feature 2: Water Plant (One-Tap)
```
┌───────────────────────────────────────────────────────────┐
│  User Input                                                │
│  └── Tap Water button on PlantRowView                      │
│       │                                                    │
│  ViewModel Processing                                      │
│  └── PlantListViewModel → create CareEvent → update Plant │
│       │                                                    │
│  Model/Persistence                                         │
│  └── CareEvent(.water, date: now) → SwiftData save         │
│  └── Plant.lastWateredDate = now                           │
│  └── Plant.nextWaterDate = now + waterIntervalDays         │
│       │                                                    │
│  Service Calls                                             │
│  └── NotificationService.cancelReminder(plant)             │
│  └── NotificationService.scheduleWateringReminder(plant)   │
│  └── SmartScheduleEngine.analyzeWateringPattern(plant)     │
│  └── WidgetCenter.reloadAllTimelines()                     │
│       │                                                    │
│  Display Output                                            │
│  └── Plant moves to "Happy" section; "Watered today" shown │
│       │                                                    │
│  Cross-Feature Output                                      │
│  └── Notification rescheduled, smart analysis triggered    │
└───────────────────────────────────────────────────────────┘
```

### Feature 3: Notification Action
```
┌───────────────────────────────────────────────────────────┐
│  User Input                                                │
│  └── Tap "Watered" or "Snooze" in notification            │
│       │                                                    │
│  App Delegate Processing                                   │
│  └── UNUserNotificationCenter.delegate → handle action     │
│       │                                                    │
│  Model/Persistence                                         │
│  └── Same as Feature 2 (Water Plant)                       │
│       │                                                    │
│  Service Calls                                             │
│  └── If "Watered": same as Feature 2                       │
│  └── If "Snooze": reschedule notification +4 hours         │
│       │                                                    │
│  Display Output                                            │
│  └── No app launch needed for "Watered"; haptic feedback   │
│       │                                                    │
│  Cross-Feature Output                                      │
│  └── Widget updated on next timeline refresh               │
└───────────────────────────────────────────────────────────┘
```

### Feature 4: Smart Schedule
```
┌───────────────────────────────────────────────────────────┐
│  Trigger                                                   │
│  └── After each watering (CareEvent count >= 5)            │
│       │                                                    │
│  SmartScheduleEngine Processing                            │
│  └── Fetch last 30 water CareEvents for plant              │
│  └── Calculate intervals between consecutive waterings     │
│  └── Compute weighted moving average (recent weighted)     │
│  └── Apply seasonal factor (spring 0.9, summer 0.85,      │
│      fall 1.0, winter 1.15)                                │
│  └── Calculate confidence score                            │
│       │                                                    │
│  Decision                                                  │
│  └── confidence > 0.7 → auto-adjust interval               │
│  └── confidence <= 0.7 → show suggestion only              │
│       │                                                    │
│  Model/Persistence                                         │
│  └── If applied: Plant.waterIntervalDays = suggested       │
│  └── Reschedule notification with new interval             │
│       │                                                    │
│  Display Output                                            │
│  └── Plant detail shows "Smart Schedule" section with      │
│      suggestion text and "Apply" button                    │
└───────────────────────────────────────────────────────────┘
```

### Feature 5: Notification Scheduling
```
┌───────────────────────────────────────────────────────────┐
│  Input                                                     │
│  └── Plant.nextWaterDate + user preferred time (8:00 AM)   │
│       │                                                    │
│  NotificationService Processing                            │
│  └── Create UNMutableNotificationContent                   │
│  └── Set category "WATER_REMINDER" with actions            │
│  └── Create UNCalendarNotificationTrigger                  │
│  └── Aggregate same-day plants into one notification       │
│       │                                                    │
│  Persistence                                               │
│  └── UNUserNotificationCenter.add(request)                 │
│       │                                                    │
│  Delivery                                                  │
│  └── Notification fires at scheduled time                  │
│  └── Actions: "Watered" (foreground) + "Snooze" (4hr)     │
│       │                                                    │
│  Compensation                                              │
│  └── App launch: check overdue plants → immediate alert    │
│  └── Notification denied: in-app red banner                │
│  └── System reboot: reschedule all pending on app launch   │
└───────────────────────────────────────────────────────────┘
```

### Feature 6: Widget
```
┌───────────────────────────────────────────────────────────┐
│  Timeline Provider                                         │
│  └── DewyProvider.getTimeline()                            │
│  └── Load SwiftData ModelContainer                         │
│  └── Query plants where nextWaterDate <= now               │
│  └── Map to ThirstyPlant structs (id, name, isOverdue)     │
│       │                                                    │
│  Timeline                                                  │
│  └── Single entry with current data                        │
│  └── Refresh policy: .after(4 hours from now)              │
│       │                                                    │
│  Display                                                   │
│  └── Small: plant count + app name                         │
│  └── Medium: plant count + list of thirsty plants (max 3)  │
│  └── Empty state: "All plants happy!"                      │
│       │                                                    │
│  Interaction                                               │
│  └── Tap widget → open Dewy app to plant list              │
│  └── WidgetCenter.reloadAllTimelines() called on:          │
│      plant add, plant water, plant delete, app foreground  │
└───────────────────────────────────────────────────────────┘
```

## Implementation Flow

1. Create Xcode project with SwiftUI, iOS 17.0+, SwiftData
2. Define SwiftData models (Plant, CareEvent) with enums (CareType, LightNeed)
3. Build PlantDatabaseService with bundled plants.json (200+ species)
4. Implement NotificationService (request permission, schedule, cancel, reschedule)
5. Implement SmartScheduleEngine (pattern analysis, seasonal adjustment, confidence scoring)
6. Build PlantListView with Thirsty/Happy sections and inline Water buttons
7. Build AddPlantView with photo picker, database search, interval adjustment
8. Build PlantDetailView with care history calendar and smart suggestions
9. Build SettingsView with notification time, Pro upgrade, app info
10. Build WelcomeView for first-launch onboarding
11. Implement StoreKitService for Pro one-time purchase
12. Build DewyWidget (small + medium) with WidgetKit
13. Implement CloudKitService for iCloud sync (Pro)
14. Implement DataExportService for JSON/CSV export (Pro)
15. Add same-day lock, notification actions, overdue compensation
16. Test notification end-to-end, data persistence, widget interaction

## UI/UX Design Specifications

### Color Scheme
- **Dewy Blue** #2D9CDB (light) / #4FB4F7 (dark) — primary brand, water/freshness
- **Dewy Green** #27AE60 (light) / #4CD964 (dark) — plant health, completed states
- **Warm Yellow** #F2C94C — reminders, upcoming due
- **Alert Red** #EB5757 — overdue, urgent
- **Background** #FAFBFC (light) / #1C1C1E (dark)
- **Card Background** #FFFFFF (light) / #2C2C2E (dark)
- **Text Primary** #1A1A2E (light) / #FFFFFF (dark)
- **Text Secondary** #8E8E93

### Typography
- Apple SF Pro system font
- Large Title (.largeTitle, 34pt Bold) — brand name
- Title 1 (.title1, 28pt Bold) — section headers
- Title 2 (.title2, 22pt Bold) — plant names
- Title 3 (.title3, 20pt Medium) — sub-headers
- Body (.body, 17pt Regular) — descriptions
- Subheadline (.subheadline, 15pt Regular) — dates/status
- Caption (.caption, 12pt Regular) — auxiliary info

### Spacing
- xs: 4pt — icon-to-text
- sm: 8pt — same-group elements
- md: 16pt — standard padding/element spacing
- lg: 24pt — section spacing
- xl: 32pt — page margins

### Corner Radius
- sm: 8pt — small cards, buttons
- md: 12pt — plant cards, list rows
- lg: 16pt — modal sheets, large cards
- xl: 20pt — photo containers

### Layout Rules
- Inset grouped list style for plant list
- Two-section layout: Thirsty (top) + Happy (bottom)
- Inline Water button on thirsty plants
- Same-day lock: grayed "Watered today" on already-watered plants
- Empty state: ContentUnavailableView with leaf icon
- Modal sheet for Add Plant flow
- NavigationStack for primary navigation

### Animations
- Plant watering: subtle scale + opacity transition
- Section transitions: default SwiftUI list animations
- Widget: no custom animations (system-handled)

## Code Generation Rules

- One feature per module, high cohesion, low coupling
- MVVM + Service Layer architecture
- ViewModel: @Observable @MainActor
- SwiftData @Model for all persistent entities
- Swift 6 strict concurrency: async/await, no completion handlers
- SwiftUI only, no UIKit
- UserNotifications for local notifications, zero server
- SwiftData for persistence, externalStorage for photos
- Keychain for API keys and IAP receipts
- No comments in code unless asked
- Apple native first: prioritize SwiftUI/Swift frameworks
- Open source first: reference bn4t/plants and aquatag architectures
- String Catalog for localization (English primary, German secondary)
- Minimum iOS 17.0

## Build & Deployment Checklist

1. Verify Xcode project builds without errors
2. Test on iPhone simulator (iOS 17+)
3. Test on iPad simulator (iOS 17+)
4. Verify SwiftData schema migration
5. Test notification permissions and delivery
6. Test Widget functionality
7. Test StoreKit IAP flow (sandbox)
8. Test Pro feature gating
9. Verify offline functionality (airplane mode)
10. Test dark mode appearance
11. Test Dynamic Type scaling
12. Test VoiceOver accessibility
13. Generate App Store screenshots
14. Submit for App Store review
