## GridMaster

GridMaster is an offline numeric workspace built for precision data entry across a 10-page, 100×200 worksheet. Each page stores only the non-empty integers, searches are exact-match only, and every edit persists without the need for a network connection.

### Highlights
- **Immediate editing** – tap a cell and start typing; changes appear and persist right away.
- **Precision search** – six search slots, with slot 6 scoped to every sixth column (6,12,18,…).
- **Persistent settings** – theme mode and onboarding flag survive restarts via shared preferences.
- **Layered architecture** – clean data, domain, storage, and Riverpod state layers keep the UI responsive and testable.
- **Grid-first UI** – a virtualized 2D viewport built on `two_dimensional_scrollables` renders only visible cells for smooth scrolling.

### Structure
```
lib/
├── app/             # App bootstrap, routing
├── core/
│   ├── design_system # Theme/colors
│   ├── presentation # Settings controller/providers
│   └── storage       # Shared prefs helper
├── modules/
│   └── grid/         # Feature layers: data, domain, storage, state, ui
└── main.dart
```

### Quick Start
1. `flutter pub get`
2. `flutter analyze`
3. `flutter run`

### Goal
Replace template scaffolding with a single dedicated workspace: local storage + precise search + spreadsheet-like editing that scales from Phase 1 bootstrapping through incremental domain, storage, and UI improvements.
