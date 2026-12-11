# Chak-Khu (ចក្ខុ)

Chak-Khu is an early-stage accessibility project for blind and low-vision people in Cambodia. The project plan describes an offline-first mobile reader for Cambodian riel and US dollar banknotes, medicine labels, and other printed text, with Khmer-first and English support.

The mobile app now has a clean-architecture presentation shell and section navigation. Currency recognition, medicine scanning, offline speech, and local data storage remain planned work. Treat performance goals and safety requirements in the specification as targets, not verified behavior.

## Repository layout

| Path | Purpose | Current status |
| --- | --- | --- |
| `chak_khu_mobile/` | Flutter app targeting Android, iOS, and generated desktop/web platforms | Clean architecture app shell; features remain in progress |
| `chak-khu-landing/` | Next.js project for the project website | Next.js starter site |
| `docs/` | Product specification and project planning documents | Specification included |

## Requirements

- Flutter SDK compatible with the Dart constraint in `chak_khu_mobile/pubspec.yaml`
- Node.js compatible with the Next.js version in `chak-khu-landing/package.json`
- Git

## Run the starter projects

### Mobile app

```bash
cd chak_khu_mobile
flutter pub get
flutter run
```

Choose an available Android or iOS device. iOS builds require macOS and Xcode.

### Website

```bash
cd chak-khu-landing
npm ci
npm run dev
```

Open `http://localhost:3000` in a browser. Use `npm run build` to create a production build.

## Project direction

The specification calls for local processing, accessible TalkBack and VoiceOver interactions, offline currency recognition, medicine-label OCR, and careful safety messaging. These are planning requirements. Validate technical choices, model and dataset licenses, accessibility with blind and low-vision users, and medical safety before release.

The project specification is in [`docs/Chak-Khu-Technical-Specification.pdf`](docs/Chak-Khu-Technical-Specification.pdf).

## License

No repository license has been selected yet. Add a license before inviting reuse or publishing releases.
