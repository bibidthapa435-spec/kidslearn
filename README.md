# Sano Sathi – Little Learners

Nepali and English Montessori-style learning app for Nursery, LKG and UKG.
Plan: [roadmap](docs/ROADMAP.md), [architecture](docs/ARCHITECTURE.md), [UI design](docs/UI_DESIGN.md).

## One-time setup (Windows)

- Flutter is at `D:\flutter`. Add `D:\flutter\bin` to your PATH, or use the full path.
- **Folder name:** the apostrophe in `kid's learn application` stops `flutter test` from compiling.
  Rename the folder (for example to `kids-learn-app`), or map a drive letter first:

  ```powershell
  subst S: "C:\Users\BIBID\Desktop\kid's learn application"
  ```

  then work in `S:\sano_sathi`. Remove it with `subst S: /d`.
- For Android: install Android Studio, open it once to get the SDK, then run `flutter doctor --android-licenses`.

## Run

```powershell
flutter pub get
```
```powershell
flutter run -d chrome
```
```powershell
flutter run
```

The last command needs an Android phone (USB debugging on) or emulator.

## Test

```powershell
flutter analyze
```
```powershell
flutter test
```

### Checks to do by hand on an Android phone

1. First start: splash, Start, language, friend, class, then the home screen.
2. Open ABC: each card should be spoken. Tap the picture and both name buttons.
3. Open कखग and listen. Without a Nepali or Hindi voice it stays silent
   (Settings > Text-to-speech > install voice data).
4. Finish a set: a chime, a star, and the star count on Home goes up.
5. Mute, and confirm there is no sound. Close and reopen the app: choices are remembered.
6. Turn on airplane mode and repeat steps 2 and 4.
7. Hold the friend picture for three seconds and change the class. A tap must
   do nothing.
8. Phonics and Games > Find It: a wrong pick shakes and asks again.
9. Draw & Trace: trace A, अ and 1 with a finger. Each should be recognised
   without being too easy or too hard. Try drawing with a palm resting.
10. Memory Match: finish a game in each class.

## Sound effects

`dart run tool/make_sounds.dart` regenerates `assets/sounds/`.
