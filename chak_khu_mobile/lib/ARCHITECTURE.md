# Mobile architecture

The mobile app is organized by feature and keeps UI, application behavior, business rules, and device/data integrations in separate layers.

```text
lib/
  core/
    accessibility/      Gestures, haptics, announcements, and discreet mode
    database/           Drift (SQLite) tables and connection
    localization/       English and Khmer text, and the saved language
    navigation/         App shell and section selection
    presentation/       Shared widgets
    runtime/            Loading and unloading of native engines
    theme/              Colors and text styles
  features/
    currency/           presentation, application, domain, data
    medicine/           presentation, application, domain, data
    history/            presentation, domain, data
    speech/             application, domain
    packs/              domain
```

Each layer has one job:

- `presentation`: screens and UI state
- `application`: use cases and orchestration
- `domain`: entities, business rules, and repository contracts
- `data`: repository implementations and device, model, and database adapters

Features that need providers declare them in a `<feature>_dependencies.dart` file, which is where implementations are chosen.

## Dependency direction

- `presentation` may depend on `application` and shared `core` UI.
- `application` coordinates `domain` contracts and use cases.
- `domain` contains Dart business rules and must not import Flutter, Riverpod, or platform packages.
- `data` implements `domain` contracts and owns camera lifecycle/capture, OCR, model, database, file, and audio adapters. Presentation uses the camera service to render the live preview.
- Features must not reach into another feature's private implementation. Put genuinely shared capabilities in `core` or expose a small public contract. Currency and medicine save scans through the history repository contract and its provider.

Riverpod manages presentation state and dependency injection. Keep widgets thin and inject repository implementations at the app boundary. Add each layer with the first real use case instead of creating empty placeholder classes.

## Languages

All text that is shown or announced lives in `core/localization/app_strings.dart`, with English and Khmer side by side. Read it through `appStringsProvider`, never as a literal in a widget.

- The phone's language is used until the user chooses one with the button in the app bar. Phones set to neither English nor Khmer start in Khmer. The choice is kept in `language.txt` in the app's support directory and loaded in `main`.
- Messages that stay on screen are stored as `LocalizedText`, so they change with the language.
- Feature wording that depends on domain types is in `currency_text.dart` and `medicine_text.dart`. Domain classes contain no display text, except the parser's `Unknown Medication` placeholder.
- History stores that placeholder and "Dosage not detected" in English, and `AppStrings.storedText` translates them when shown.
- Khmer text must not use letter spacing, because it separates vowels and subscripts from their letters. Use `AppStrings.letterSpacing`.

The Khmer wording is a draft until a fluent speaker has reviewed it.

## Currency scanning

```text
CurrencyCameraService -> CurrencyLiveScanner -> RecognizeBanknote -> OnDeviceBanknoteClassifier
                                |
                     TemporalSmoothingFilter -> CurrencyPage -> speech, haptics, history
```

- `CurrencyCameraService` streams raw frames as `BanknoteImage`, which carries the format, size, and rotation. "Check banknote" sends an encoded still photo to `RecognizeBanknote` directly.
- `CurrencyLiveScanner` processes at most one frame at a time, at least 140 ms apart. After 45 seconds without a recognised note it suspends, and the page turns the camera off until the user resumes.
- Predictions below 85% confidence are treated as no note.
- `TemporalSmoothingFilter` announces a note when 4 of the last 5 votes agree. Votes expire after 1.5 seconds. The same note is announced again after a 2-second cooldown, but a note that stays in view is saved to history once.
- When no model is installed, the page stops the stream after the first frame and says so.

Classification currently runs on the main isolate. The specification calls for a background isolate, so address this when adding the model.

Still photos are written to a temporary file by the camera plugin and deleted after reading. The specification asks for no image to reach the disk.

## Medicine labels

`ScanMedicineLabel` passes an image to `OnDeviceOcrEngine`, and `MedicalLabelParser` turns the text into a drug name, dosage, and expiry date. The page has no camera yet and sends a placeholder byte unless a `captureFrame` callback is supplied.

The parser prefers a missing value to a wrong one:

- Text below 70% OCR confidence is rejected.
- A date counts as the expiry date only directly after an expiry keyword. Ambiguous or conflicting labels are reported as not detected.
- Dates are read day first unless only month first is possible. A month without a day means the end of that month.
- Strengths such as `400mg` are preferred over pack sizes and volumes.
- Manufacturer, pack, date, and handling lines are skipped when finding the drug name. A company name without a hint such as "Ltd" can still be mistaken for it.

## Storage

Drift stores `scan_history`, `saved_medicines`, and `offline_packs` in `chak_khu.sqlite` in the app's documents directory. The database is not encrypted, although the specification calls for encrypted scan history. Web uses a stub that reports storage as unavailable. A failed save never blocks a readout.

## Placeholders to replace

| Interface | Current implementation | Needed |
| --- | --- | --- |
| `OnDeviceBanknoteClassifier` | `UnavailableBanknoteClassifier` | Trained currency model |
| `CurrencySoundboard` | `UnconfiguredCurrencySoundboard` | Recorded audio clips and a player |
| `OnDeviceOcrEngine` | `UnavailableOcrEngine` | Khmer and English OCR |
| `StreamingTtsEngine` | `UnconfiguredTtsEngine` | Offline voices |
| `AudioChunkPlayer` | `SilentAudioChunkPlayer` | Audio playback |
| `EvictableEngine` | `NoOpEvictableEngine` | Adapters for the engines above |

`ResourceLifecycleCoordinator` already unloads one section's engine before loading another's and releases everything when the app is paused, but it only manages placeholders.

Some code is tested but not used by any screen: `StreamingTtsController`, `PackManifestEntry`, and `ModelPackVerifier`. Announcements currently go through the platform screen reader, and the 0.85x speed control on the medicine result sheet has no effect.
