# Testing on an Android phone

Status: **not yet done on a real phone or emulator.** Tick the boxes as you go.

## 1. Set up the computer, once

1. Install [Android Studio](https://developer.android.com/studio). In its setup
   wizard, choose an SDK folder without spaces, such as `D:\Android\Sdk`.
2. In **More Actions > SDK Manager > SDK Tools**, tick **Android SDK
   Command-line Tools**, then Apply.
3. If Flutter does not find the SDK, tell it where it is:
   ```powershell
   flutter config --android-sdk D:\Android\Sdk
   ```
4. Read and accept Google's licences:
   ```powershell
   flutter doctor --android-licenses
   ```
5. The Android toolchain line should now have a tick:
   ```powershell
   flutter doctor
   ```

## 2. Set up the phone, once

1. Android 9 or newer. In **Settings > About phone**, tap **Build number**
   seven times.
2. In **Developer options**, turn on **USB debugging**.
3. Connect by USB and allow the computer on the phone.
4. The phone should be listed:
   ```powershell
   flutter devices
   ```

## 3. Run

From the project folder (the first build downloads Gradle and takes longest):

```powershell
flutter run
```

To test speed as families will see it:

```powershell
flutter run --release
```

To make a file to install on other phones, at
`build/app/outputs/flutter-apk/app-release.apk`:

```powershell
flutter build apk --release
```

It is signed with a debug key, so it is for testing only, not Google Play.

## 4. Checklist

Phone and Android version: ____________  Date: ____________

**Start and navigation**
- [ ] First start: splash, Start, language, friend, class, Home.
- [ ] Back goes one screen back everywhere, and leaves the app from Home.
- [ ] Close and reopen: profile, stars, language and sound are remembered.
- [ ] Holding the friend picture for 3 seconds changes the class; a tap does not.
- [ ] Every picture shows: no empty boxes, especially mango, parrot, peacock.

**Sound**
- [ ] English words are spoken clearly.
- [ ] Nepali words are spoken. Note whether the voice is Nepali or Hindi: ______
- [ ] Tap sound and finishing chime play, and do not cut off speech.
- [ ] Fast taps on both name buttons never use the wrong voice.
- [ ] Mute silences everything; Phonics then shows "Sound is off".
- [ ] Pressing the phone's Home button stops speech.
- [ ] Music from another app: note what happens to it: ______

**Activities**
- [ ] Phonics and Find It: wrong picks ask again, and six rounds earn a star.
- [ ] Trace A, अ and 1 with a finger. Too easy, right or too hard? ______
- [ ] Draw, erase, undo and clear. Turn the phone: the drawing stays in place.
- [ ] Drawing with a palm resting on the screen adds no extra lines.
- [ ] Memory Match can be finished in each class.

**Conditions**
- [ ] Airplane mode: everything above still works. Some voices need internet;
      download them in the phone's text-to-speech settings.
- [ ] Largest font size: nothing is cut off.
- [ ] Animations are smooth on the slowest phone you have.

**Privacy** (optional, needs `adb`)
- [ ] After `adb shell bmgr backupnow np.com.sanosathi.sano_sathi`, uninstalling
      and reinstalling, the child's profile is gone. The result depends on
      backup being turned on for the phone.
