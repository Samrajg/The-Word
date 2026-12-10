# The Word

A bilingual Tamil and English Bible mobile application built with Flutter and Dart.

## Technologies Used

- **Framework:** Flutter (Material 3)
- **Language:** Dart
- **Target Platform:** Android

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.47.x or compatible)
- Dart SDK (bundled with Flutter)
- Android Studio / Android SDK (with Android licenses accepted)
- VS Code with Flutter and Dart extensions (recommended)
- An Android Emulator or physical Android device with USB debugging enabled

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/Samrajg/The-Word.git
   cd The-Word
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```

## Running the Application

1. Check connected devices or available emulators:
   ```bash
   flutter devices
   flutter emulators
   ```
2. Launch an emulator (if needed):
   ```bash
   flutter emulators --launch <emulator_id>
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Running Tests & Static Analysis

- Run static analysis:
  ```bash
  flutter analyze
  ```
- Run unit and widget tests:
  ```bash
  flutter test
  ```
- Build a release APK:
  ```bash
  flutter build apk --release
  ```
