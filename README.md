# FitStreak

A Flutter fitness application for logging workouts and tracking lift progress.

## Features

- **Workout Logging**: Create and manage workout sessions with custom names and notes
- **Exercise Library**: Pre-loaded exercises organized by muscle groups (chest, back, legs, shoulders, arms)
- **Set Tracking**: Log weight and reps for each set of every exercise
- **Exercise History**: View your complete lift history and personal records
- **Progress Tracking**: Track max weight, max reps, and total sets per exercise
- **Local Storage**: All data stored locally using SQLite database

## Project Structure

```
lib/
├── models/              # Data models
│   ├── exercise.dart
│   ├── workout.dart
│   ├── workout_exercise.dart
│   └── workout_set.dart
├── services/            # Business logic and data management
│   ├── database_service.dart
│   └── workout_provider.dart
├── screens/             # UI screens
│   ├── home_screen.dart
│   ├── workout_detail_screen.dart
│   └── exercise_history_screen.dart
└── main.dart           # App entry point
```

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- An IDE (VS Code, Android Studio, or IntelliJ IDEA)

### Installation

1. Clone the repository:
```bash
git clone <your-repo-url>
cd Fitstreak-v3
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Usage

### Creating a Workout

1. On the home screen, tap the floating action button (+)
2. Enter a workout name (e.g., "Push Day", "Leg Day")
3. Optionally add notes
4. Tap "Create"

### Adding Exercises

1. Open a workout from the home screen
2. Tap the floating action button (+)
3. Search or filter exercises by category
4. Select an exercise to add it to your workout

### Logging Sets

1. In the workout detail screen, tap "Add Set" on any exercise
2. Enter the weight and number of reps
3. The previous set's values will be pre-filled for convenience
4. Tap "Add" to log the set

### Viewing Progress

1. Tap the "Progress" tab in the bottom navigation
2. Select an exercise from the dropdown
3. View your personal records (max weight, max reps, total sets)
4. Scroll through your complete history for that exercise

## Database Schema

### Exercises Table
- id (PRIMARY KEY)
- name
- category

### Workouts Table
- id (PRIMARY KEY)
- name
- date
- notes

### Workout Exercises Table
- id (PRIMARY KEY)
- workout_id (FOREIGN KEY)
- exercise_id (FOREIGN KEY)
- exercise_name

### Workout Sets Table
- id (PRIMARY KEY)
- workout_exercise_id (FOREIGN KEY)
- set_number
- weight
- reps
- notes

## Dependencies

- `flutter`: Flutter SDK
- `sqflite`: SQLite database for local storage
- `path_provider`: File system path access
- `intl`: Date formatting
- `provider`: State management

## Future Enhancements

- Export workout data to CSV
- Workout templates
- Rest timer between sets
- Exercise photos/videos
- Charts and graphs for progress visualization
- Body weight tracking
- Custom exercises
- Workout sharing

## License

This project is open source and available under the MIT License.
# fitstreak-v3-flutter
