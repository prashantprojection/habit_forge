# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

Habit Forge is a Flutter-based habit tracking mobile application designed for individual users. The app focuses on building positive habits with local data storage, no sign-in required. It features habit management, progress tracking, achievements, and notifications.

## Essential Commands

### Development Setup
```bash
# Install dependencies
flutter pub get

# Generate app launcher icons
flutter packages pub run flutter_launcher_icons:main

# Run the app in debug mode
flutter run

# Run for release mode 
flutter run --release
```


### Code Quality
```bash
# Run static analysis
flutter analyze

# Format code
dart format lib/

# Check for outdated dependencies
flutter pub outdated

# Upgrade dependencies
flutter pub upgrade
```

### Testing
```bash
# Run all tests (none currently implemented)
flutter test

# Run widget tests with coverage
flutter test --coverage

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## Architecture Overview

### State Management
- **Primary Pattern**: Riverpod for reactive state management
- **Key Providers**:
  - `habitNotifierProvider`: Manages habits state and operations
  - `achievementNotifierProvider`: Handles achievement system
  - `themeNotifierProvider`: Controls light/dark theme switching
  - Service providers for storage, notifications, and home widgets

### Data Layer
- **Local Storage**: Uses `shared_preferences` for persistence
- **Data Models**: 
  - `Habit`: Core habit model with multiple types (daily, specific days, numeric counter, timed goal)
  - `Achievement`: Achievement tracking model
- **Services**:
  - `LocalStorageService`: Handles all local data persistence
  - `NotificationService`: Manages scheduled reminders with actions
  - `HomeWidgetService`: Updates home screen widgets

### Habit Types
The app supports four distinct habit types:
1. **Daily**: Simple daily completion habits
2. **Specific Days**: Habits scheduled for certain days of the week
3. **Numeric Counter**: Progress-based habits with targets (e.g., "8 glasses of water")
4. **Timed Goal**: Time-based habits with dedicated focus screen and timer

### Screen Structure
- **MainScreen**: Primary interface with habit list and progress overview
- **OnboardingScreen**: Initial user setup and introduction
- **AddEditHabitScreen**: Full-screen modal for habit creation/editing
- **ProgressScreen**: Individual habit statistics and heatmap visualization
- **TimedHabitFocusScreen**: Dedicated distraction-free timer for timed habits
- **AchievementsScreen**: Display earned achievements and progress

### Key Features
- **Pre-populated Habits**: App initializes with sample habits if none exist
- **Quick Actions**: App icon shortcuts for adding new habits
- **Notifications**: Daily reminders with "Mark Complete" and "Snooze" actions
- **Home Widgets**: System-level widgets showing habit progress
- **Progress Visualization**: Heatmap calendar using `flutter_heatmap_calendar`
- **Sharing**: Progress sharing functionality via `share_plus`
- **Showcase**: Interactive app tutorial using `showcaseview`

## Development Patterns

### Adding New Habit Types
1. Extend `HabitType` enum in `lib/models/habit.dart`
2. Update habit creation logic in `AddEditHabitScreen`
3. Modify display logic in `HabitCard` widget
4. Update progress calculation in `HabitNotifier`
5. Ensure serialization methods handle new type

### State Updates
- All habit state changes go through `HabitNotifier`
- Use `copyWith` pattern for immutable updates
- Always call `_saveHabits()` after state changes
- Update home widget after habit modifications

### Notification Scheduling
- Each habit gets unique notification ID using `habit.id.hashCode`
- Notifications support actionable buttons (mark complete, snooze)
- Daily reset logic clears numeric counter progress automatically

### Theme Management
- App supports light/dark themes with persistence
- Theme changes are reactive across the entire app
- Custom `AppTheme` class defines consistent styling

### Local Storage Keys
All storage keys are centralized in `LocalStorageService`:
- `habits`: Serialized habit list
- `achievements`: Achievement progress
- `onboardingCompleted`: First-run state
- `showcaseCompleted`: Tutorial completion
- `userName`: User's display name
- `lastResetDate`: Daily progress reset tracking
- `themeMode`: Current theme preference

## Testing Strategy

Currently no tests are implemented. When adding tests:
- Focus on `HabitNotifier` business logic
- Test habit type-specific behaviors
- Mock `LocalStorageService` for unit tests
- Use widget tests for UI components
- Integration tests for critical user flows

## Platform-Specific Notes

### Android
- Uses release key in `.android_keys/habit-forge-release-key.jks`
- Notification permissions required for reminders
- Home widget implementation via `home_widget` package

### Dependencies
- **Core**: `flutter_riverpod` for state management
- **Storage**: `shared_preferences` for persistence
- **UI**: `google_fonts`, `flutter_heatmap_calendar`, `showcaseview`
- **Features**: `flutter_local_notifications`, `home_widget`, `share_plus`, `quick_actions`
- **Utilities**: `uuid`, `intl`, `timezone`, `collection`

## File Organization

```
lib/
├── main.dart                    # App entry point and initialization
├── models/                      # Data models
│   ├── habit.dart              # Core habit model with all types
│   └── achievement.dart        # Achievement tracking model
├── providers/                   # Riverpod state providers
│   ├── habit_provider.dart     # Main habit state management
│   ├── achievement_provider.dart
│   ├── storage_provider.dart
│   └── theme_provider.dart
├── screens/                     # UI screens
│   ├── main_screen.dart        # Primary app interface
│   ├── onboarding_screen.dart  # First-run tutorial
│   ├── add_edit_habit_screen.dart  # Habit creation/editing
│   ├── progress_screen.dart    # Individual habit analytics
│   ├── timed_habit_focus_screen.dart  # Timer interface
│   └── achievements_screen.dart
├── services/                    # Business logic services
│   ├── local_storage_service.dart
│   ├── notification_service.dart
│   └── home_widget_service.dart
└── widgets/                     # Reusable UI components
    ├── habit_card.dart         # Main habit display component
    ├── cartoon_card.dart
    └── icon_picker_dialog.dart
```

This architecture promotes clear separation of concerns with reactive state management and comprehensive local storage for offline-first functionality.
