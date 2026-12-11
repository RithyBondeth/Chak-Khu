# Chak-Khu mobile app

Flutter application shell for Chak-Khu (ចក្ខុ), an early-stage offline accessibility project. It uses feature-based clean architecture and currently includes accessible Currency, Medicine, and History sections. Camera recognition, OCR, persistence, and offline speech are not implemented yet.

## Requirements

Use the Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`. The iOS target requires macOS with Xcode.

## Run

```bash
flutter pub get
flutter run
```

See [`lib/ARCHITECTURE.md`](lib/ARCHITECTURE.md) for the layer boundaries and [`../docs/Chak-Khu-Technical-Specification.pdf`](../docs/Chak-Khu-Technical-Specification.pdf) for the planned product requirements.
