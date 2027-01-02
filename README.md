# Chak-Khu (ចក្ខុ)

Chak-Khu is an early-stage accessibility project for blind and low-vision people in Cambodia. The project plan describes an offline-first mobile reader for Cambodian riel and US dollar banknotes, medicine labels, and other printed text, with Khmer-first and English support.

The mobile app cannot recognise banknotes, read labels, or produce its own speech yet. The screens, camera, scanning logic, label parser, and local history are built, with automated tests but no testing on real devices yet. The currency model, OCR engine, and voices are not included. Announcements currently rely on TalkBack or VoiceOver. Treat performance goals and safety requirements in the specification as targets, not verified behavior.

## Current status

| Area | Built | Still missing |
| --- | --- | --- |
| Currency | Camera preview, flashlight, live and single-photo scanning flow, result display | Trained model, recorded audio clips |
| Medicine | Label parser for drug name, dosage, and expiry; result sheet; saving | Camera capture, OCR engine |
| History | Scans, saved medicines, and pack list stored on the device in SQLite | Encryption of stored data |
| Speech | Clause splitting and playback queue, not used by any screen yet | Voice engine, audio player |
| Offline packs | Manifest parsing and SHA-256 verification, not used by any screen yet | Download and installation |
| Languages | English and Khmer text and announcements, with a remembered language switch | Review of the Khmer wording by a fluent speaker |
| Accessibility | Swipe, double-tap, and three-finger gestures; haptic patterns; discreet mode | Testing with TalkBack, VoiceOver, and blind and low-vision users |

## Repository layout

| Path | Purpose | Current status |
| --- | --- | --- |
| `chak_khu_mobile/` | Flutter app for Android and iOS; generated desktop and web projects are also present | In development; see the table above |
| `chak-khu-landing/` | Next.js project website | English and Khmer landing page |
| `docs/` | Product specification and project planning documents | Specification included |

## Requirements

- Flutter 3.47 or later, with Dart 3.14 or later, for the mobile app
- Node.js 20.9 or later for the website
- Git

## Run the projects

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
