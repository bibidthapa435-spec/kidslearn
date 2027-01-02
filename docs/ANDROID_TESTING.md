# Testing on an Android phone

Status: **not yet done on a real phone.** Tick the boxes as you go.

On 2 January 2027 the release build was opened on an Android 17 emulator. Seen
working: setup, Home, one balloon round, a whole xylophone tune with its star and
toy, moving a toy and finding it again after a restart, the Nepali letter chart,
and the app icon. The Nepali voice was in use, but nobody has judged how it
sounds. Everything else below is still to check.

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
- [ ] Every sound in [SOUNDS.md](SOUNDS.md) plays and none is startling.
- [ ] Fast taps never rattle or lag, and touch sounds come at once.
- [ ] Main volume and the effects switch work.
- [ ] Both voices sound young and friendly, not like a man. If not, note the
      phone model: ______
- [ ] The loading picture appears without a white flash, and its bar fills.
- [ ] The welcome tune plays with the loading picture, and is silent when muted.
- [ ] The cartoon sounds are fun, not too loud, and the music is not tiring.
- [ ] "Play next" opens an activity, and a star fills after finishing it.
- [ ] The letter charts play by themselves, in order, until touched.
- [ ] The chime ends before the voice begins.
- [ ] Music plays on Home, pauses for every word, and comes back softly. The
      repeat after a minute is not disturbing.
- [ ] Parent settings: each volume, slow speech and both voice tests work, and
      are remembered after closing the app.
- [ ] Settings name the right Nepali voice: ready, Hindi, or none.
- [ ] Fast taps on both name buttons never use the wrong voice.
- [ ] Mute silences everything; Phonics then shows "Sound is off".
- [ ] Pressing the phone's Home button stops speech and music.
- [ ] Music from another app: note what happens to it: ______

**Activities**
- [ ] Phonics and Find It: wrong picks ask again, and six rounds earn a star.
- [ ] Trace A, अ and 1 with a finger. Too easy, right or too hard? ______
- [ ] Draw, erase, undo and clear. Turn the phone: the drawing stays in place.
- [ ] Drawing with a palm resting on the screen adds no extra lines.
- [ ] Memory Match can be finished in each class.
- [ ] Balloon Pop: balloons float up, and the right one bursts.
- [ ] Build a Word: letters fill the places; a wrong letter changes nothing.
- [ ] Xylophone: each bar sounds at once when touched, also several quickly.
- [ ] Following the star plays the whole tune and earns a star.
- [ ] Wait nine seconds in a game: the answer moves gently to help.
- [ ] My Garden: toys follow the finger, and are still there after reopening.

**Montessori activities**
- [ ] Sorting and puzzles: pieces follow the finger and drop where expected.
- [ ] Touching a piece, then its place, also works.
- [ ] Nine-piece puzzles (UKG) are large enough for a child's finger.
- [ ] Shadows are solid dark shapes, not coloured pictures.
- [ ] Coloured objects match their basket on this phone: jeans, water drop.
- [ ] Nursery has no Patterns tile. LKG and UKG choose a step.
- [ ] Watch a child: which step is too easy or too hard? ______

**Parent area**
- [ ] The parent button asks a sum. A wrong answer gives a new sum.
- [ ] Finishing an activity shows in the totals, the last 7 days and history.
- [ ] Pressing the phone's Home button and returning shows the child's Home.
- [ ] Language, sound, class, goal and profile changes are remembered.
- [ ] Break reminder at 15 minutes: the rest screen appears, and holding the
      lock for 3 seconds ends it.
- [ ] Reset asks first. Cancel keeps everything. (Try this last.)

**Conditions**
- [ ] Airplane mode: everything above still works. Some voices need internet;
      download them in the phone's text-to-speech settings.
- [ ] Largest font size: nothing is cut off.
- [ ] Animations are smooth on the slowest phone you have.

**Privacy** (optional, needs `adb`)
- [ ] After `adb shell bmgr backupnow np.com.sanosathi.sano_sathi`, uninstalling
      and reinstalling, the child's profile is gone. The result depends on
      backup being turned on for the phone.
