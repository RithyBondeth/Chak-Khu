# Chak-Khu mobile app

Flutter application for Chak-Khu (ចក្ខុ), an early-stage offline accessibility project for blind and low-vision people in Cambodia.

The app opens in Currency and also has Medicine and History sections. It cannot recognise banknotes, read labels, or produce its own speech yet, because the currency model, OCR engine, and voices are not included. Each one sits behind an interface with a placeholder that reports itself as unavailable or does nothing. The app never guesses a result.

## What you will see today

- **Currency:** a camera preview, a flashlight button, and live scanning. Scanning stops at the first frame and says that the model is not installed. "Check banknote" takes a photo and reports the same.
- **Medicine:** "Scan Label" reports that the OCR engine is not installed. The page does not use the camera yet.
- **History:** scans and saved medicines are read from an on-device SQLite database. The lists stay empty until recognition works. Storage is not available on web.
- **Language:** the button at the top switches between Khmer and English, and the app remembers the choice. Until then it follows the phone's language, or uses Khmer if the phone is in neither.
- **Gestures:** swipe left or right to change section, double-tap to repeat the last announcement, and tap with three fingers for haptic-only mode. TalkBack and VoiceOver may intercept these gestures; this has not been tested on devices.

## Requirements

- Flutter 3.47 or later (Dart 3.14 or later)
- Xcode on macOS for the iOS target

## Run

```bash
flutter pub get
flutter run
```

Use a physical phone to try the camera.

## Test

```bash
flutter analyze
flutter test
```

The tests use fake cameras, models, and OCR results, so they do not cover real devices.

After changing the tables in `lib/core/database/app_database.dart`, regenerate the database code:

```bash
dart run build_runner build
```

## Before a release

The Android application ID is still `com.example.chak_khu_mobile`, and release builds are signed with the debug key. Both must change before publishing.

See [`lib/ARCHITECTURE.md`](lib/ARCHITECTURE.md) for the code structure and [`../docs/Chak-Khu-Technical-Specification.pdf`](../docs/Chak-Khu-Technical-Specification.pdf) for the planned product requirements.
