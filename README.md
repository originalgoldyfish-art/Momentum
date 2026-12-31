# Momentum

A clean, minimal habit tracker for iOS, built with **SwiftUI**. Track the routines you want to keep, build streaks, and watch your consistency grow.

<p align="center">
  <img src="docs/screenshot.png" alt="Momentum habit list showing three habits with streaks and weekly progress" width="320">
</p>

## Features

- **Habit list** with per-habit weekly progress and live streak counters
- **One-tap toggle** to mark a habit done for today
- **Detail view** with current/best streak, all-time completion, and a tappable 4-week completion heatmap
- **Customize each habit** — name, SF Symbol icon, accent color, and the days of the week it's scheduled for
- **Local-first** — all data is stored on-device in `UserDefaults` (no account, no server)

## Architecture

```
Momentum/
├── App/
│   └── MomentumApp.swift        # @main entry point, injects the store
├── Models/
│   ├── Habit.swift              # Habit model (Codable + Hashable)
│   ├── HabitColor.swift         # Named accent-color palette
│   └── HabitStore.swift        # ObservableObject: CRUD, stats, persistence
├── Views/
│   ├── HabitListView.swift     # Main screen (NavigationStack + List)
│   ├── AddHabitView.swift      # Modal sheet: create a habit
│   ├── HabitDetailView.swift  # Stats + heatmap
│   └── Components/
│       ├── HabitRow.swift
│       ├── HabitHeatmap.swift
│       └── EmptyStateView.swift
└── Resources/
    └── Assets.xcassets
```

- **State** lives in a single `HabitStore` (`ObservableObject`) exposed through the environment.
- **Persistence** is a JSON blob in `UserDefaults` — simple, dependency-free, and easy to swap for Core Data or SwiftData later.
- **Pure SwiftUI** — no third-party dependencies.

## Requirements

- Xcode 15+ (tested with Xcode 27.3 / Swift 6.4)
- iOS 17.0+ deployment target

## Getting started

### Option A — open the generated project

```bash
open Momentum.xcodeproj
```

### Option B — regenerate the project from the XcodeGen spec

The `.xcodeproj` is generated from [`project.yml`](project.yml) with [XcodeGen](https://github.com/yonaskulb/XcodeGen):

```bash
brew install xcodegen
xcodegen generate
```

Then open `Momentum.xcodeproj` in Xcode, or build from the command line:

```bash
xcodebuild -project Momentum.xcodeproj -scheme Momentum -sdk iphonesimulator -configuration Debug build
```

## Roadmap ideas

- Daily/weekly reminder notifications (`UserNotifications`)
- iCloud sync / widgets / App Intents
- SwiftData or Core Data backend
- Habit archiving and history export

## License

No license specified yet — add a `LICENSE` file before making the repo public if you want to license it.