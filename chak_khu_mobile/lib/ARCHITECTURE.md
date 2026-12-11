# Mobile architecture

The mobile app is organized by feature and keeps UI, application behavior, business rules, and device/data integrations in separate layers.

```text
lib/
  core/                 Shared app setup, navigation, theme, and UI components
  features/
    currency/
      presentation/     Screens and UI state
      application/      Use cases and orchestration
      domain/           Entities, value types, and repository contracts
      data/             Repository implementations and model/device adapters
    medicine/           Same feature layer boundaries
    history/            Same feature layer boundaries
    packs/              Offline asset pack management
    speech/             Audio and text-to-speech
```

## Dependency direction

- `presentation` may depend on `application` and shared `core` UI.
- `application` coordinates `domain` contracts and use cases.
- `domain` contains Dart business rules and must not import Flutter, Riverpod, or platform packages.
- `data` implements `domain` contracts and owns camera lifecycle/capture, OCR, model, database, file, and audio adapters. Presentation uses the camera service to render the live preview.
- Features must not reach into another feature's private implementation. Put genuinely shared capabilities in `core` or expose a small public contract.

Riverpod is installed for presentation and application state. Keep widgets thin and inject repository implementations at the app boundary. Add each layer with the first real use case instead of creating empty placeholder classes.

## Current implementation

The app currently has an accessible high-contrast shell, Riverpod-managed section selection, and separate currency, medicine, and history presentation pages. Currency has a camera adapter, domain result types, a use case, and an on-device classifier boundary. The classifier deliberately reports unavailable until a trained model is integrated. OCR, persistence, and speech are not implemented.
