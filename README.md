# Sano Sathi – Little Learners

Nepali and English Montessori-style learning app for Nursery, LKG and UKG.
Plan: [roadmap](docs/ROADMAP.md), [architecture](docs/ARCHITECTURE.md), [UI design](docs/UI_DESIGN.md).
Android phone testing: [docs/ANDROID_TESTING.md](docs/ANDROID_TESTING.md).

## Setup (Windows)

- Install Flutter and add its `bin` folder to your PATH.
- Keep the project in a path **without an apostrophe**. `kid's ...` stops
  `flutter test` from compiling, and may stop Android builds.
- Supported phones: Android 9 and newer.

## Run and test

```powershell
flutter pub get
```
```powershell
flutter run
```
```powershell
flutter analyze
```
```powershell
flutter test
```

Add `-d chrome` to `flutter run` for a quick look without a phone.

## Sounds, music and icon

`dart run tool/make_sounds.dart` regenerates the effects in
`assets/audio/`. [docs/SOUNDS.md](docs/SOUNDS.md) says what plays when, and
lists the recordings still missing.
`python tool/make_icon.py` redraws the app icon (needs Pillow).
