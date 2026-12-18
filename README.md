# Habit Forge

Habit Forge is a Flutter-based mobile application designed to help you build and maintain positive habits. Track your progress, earn achievements, and stay motivated on your journey to self-improvement.

## Features

- **Create and Manage Habits:** Easily add, edit, and delete habits.
- **Track Your Progress:** Monitor your daily and long-term progress with a beautiful and intuitive interface.
- **Multiple Habit Types:** Supports various habit types, including simple yes/no, numeric counters, and timed goals.
- **Progress Visualization:**
  - **Daily Progress Bar:** See your daily accomplishments at a glance.
  - **Heatmap Calendar:** Visualize your consistency over time with a heatmap calendar.
  - **Achievements:** Unlock achievements as you build your habits and reach your goals.
- **Customizable Reminders:** Set daily reminders to help you stay on track.
- **Share Your Progress:** Motivate others by sharing your progress with friends and family.
- **Personalization:**
  - **Light and Dark Themes:** Choose between a light or dark theme to suit your preference.
  - **Personalized Greetings:** The app greets you by your name.
- **User-Friendly Onboarding:** A simple and intuitive onboarding process for new users, including a guided tour of the app's main features.
- **Home Screen Integration:**
  - **Quick Actions:** Add new habits directly from your home screen using app shortcuts.
  - **Home Screen Widgets:** Keep track of your habits without opening the app using home screen widgets.

## Screenshots

*(Add your screenshots here)*

| Light Theme | Dark Theme |
| :---: | :---: |
| *Screenshot 1* | *Screenshot 2* |
| *Screenshot 3* | *Screenshot 4* |

## Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

- Flutter SDK: [https://flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
- A code editor like Android Studio, IntelliJ, or VS Code with the Flutter plugin.

### Installation

1. Clone the repo
   ```sh
   git clone https://github.com/your_username/habit_forge.git
   ```
2. Install packages
   ```sh
   flutter pub get
   ```
3. Run the app
   ```sh
   flutter run
   ```

## Dependencies

This project uses several open-source packages:

- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) for state management.
- [google_fonts](https://pub.dev/packages/google_fonts) for custom fonts.
- [intl](https://pub.dev/packages/intl) for date formatting.
- [share_plus](https://pub.dev/packages/share_plus) for sharing content.
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) for local notifications and reminders.
- [shared_preferences](https://pub.dev/packages/shared_preferences) for simple local storage.
- [flutter_heatmap_calendar](https://pub.dev/packages/flutter_heatmap_calendar) for the heatmap progress view.
- [home_widget](https://pub.dev/packages/home_widget) for home screen widgets.
- [quick_actions](https://pub.dev/packages/quick_actions) for app shortcuts.
- [showcaseview](https://pub.dev/packages/showcaseview) for feature discovery and onboarding.