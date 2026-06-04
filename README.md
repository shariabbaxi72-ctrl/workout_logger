# 💪 Workout Logger

A professional Flutter fitness app to log and track gym workouts.

## Features
- 📋 Log workout sessions with exercises, sets, reps & weight
- 📊 Progress charts — weekly & monthly overview
- 🏆 Personal stats — total workouts, exercises, streaks
- 🌙 Dark / Light mode
- 💾 Offline local storage (Hive)
- 🔄 Real-time UI updates (Riverpod)

## Tech Stack
| Tech | Usage |
|------|-------|
| Flutter | UI Framework |
| Riverpod | State Management |
| Hive | Local Database |
| fl_chart | Data Visualization |

## Screenshots
coming soon

## Getting Started
```bash
https://github.com/shariabbaxi72-ctrl/workout_logger
cd workout_logger
flutter pub get
flutter run
```

## Architecture
```
lib/
├── models/       # Data models (Hive)
├── providers/    # Riverpod state management
├── screens/      # App screens
├── widgets/      # Reusable widgets
└── theme/        # App theming
```