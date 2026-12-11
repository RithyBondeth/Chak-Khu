# Chak-Khu mobile app

Flutter application for Chak-Khu (ចក្ខុ), an early-stage offline accessibility project. It uses feature-based clean architecture and currently includes accessible Currency, Medicine, and History sections. Currency camera preview and one-shot capture are wired to a recognition use case; the on-device classifier is an explicit unavailable stub until a trained model is added. OCR, persistence, and offline speech remain future work.

## Requirements

Use the Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`. The iOS target requires macOS with Xcode.

## Run

```bash
flutter pub get
flutter run
```

See [`lib/ARCHITECTURE.md`](lib/ARCHITECTURE.md) for the layer boundaries and [`../docs/Chak-Khu-Technical-Specification.pdf`](../docs/Chak-Khu-Technical-Specification.pdf) for the planned product requirements.
