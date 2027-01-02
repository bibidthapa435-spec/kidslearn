# Sounds

All files below are under `assets/audio/`. The effects are made by
`tool/make_sounds.dart`, so they are original and need no licence. The music and
the voices come from others: see [Credits](#credits).

## Which action plays which file

| Action | File |
| --- | --- |
| Ordinary button, language name on a card | `ui/tap.wav` |
| Opening a menu, tile, set or the parent area | `ui/navigate.wav` |
| Back, close, the phone's Back gesture | `ui/back.wav` |
| Start, Play next, Again, play the alphabet | `ui/play.wav` |
| Next card or letter, Next in setup | `ui/next.wav` |
| Previous card or letter; a piece dropped nowhere | `ui/previous.wav` |
| Switches, sound button, language button, setting choices | `ui/toggle.wav` |
| Tapping (not holding) a held button, a locked garden toy, a wrong parent sum | `ui/locked.wav` |
| A new question or picture | `learning/question.wav` |
| Picking an answer, letter, friend or tune | `learning/select.wav` |
| A hint appears | `learning/hint.wav` |
| Memory card turned | `learning/flip.wav` |
| Puzzle piece or toy picked up | `learning/lift.wav` |
| Puzzle piece or toy put down | `learning/drop.wav` |
| Balloon bursts | `learning/balloon.wav` |
| Crayon chosen | `learning/crayon.wav` |
| Eraser | `learning/eraser.wav` |
| Undo | `learning/undo.wav` |
| Clear drawing, start a letter again, reset progress | `learning/clear.wav` |
| The friend or a toy jumps | `learning/boing.wav` |
| Toy put back in the tray | `learning/away.wav` |
| Xylophone bars, low to high | `learning/note1.wav` to `note8.wav` |
| Correct answer | `feedback/correct.wav` |
| Wrong answer | `feedback/wrong.wav` |
| Star earned | `rewards/star.wav` |
| Badge unlocked (instead of the star) | `rewards/badge.wav` |
| New garden toy; a class opens in setup | `rewards/unlock.wav` |
| First star of a day that follows another | `rewards/streak.wav` |
| Cards or listening questions all done | `celebration/finish.wav` |
| Montessori level or Find Numbers done | `celebration/level.wav` |
| Game won | `celebration/victory.wav` |
| Daily goal reached | `celebration/goal.wav` |
| App opens | `celebration/welcome.wav` |
| Background music | `music/background.mp3` |

## Turns

A newer touch replaces an older one. Right, wrong and new-question sounds wait
for the touch that caused them. Prizes and tunes play one after another, and a
touch ends them. Speech waits for the effects, and music waits for both.
Xylophone notes ring together.

## Words

Everything the app says is recorded in `narration/`, in the voices of two girls,
so it sounds the same on every phone. The name of a file is worked out from its
words (`clip_name.dart`). If a recording is missing, the phone's own voice speaks.

After changing or adding words, `flutter test test/voice_test.dart` names what
has no recording. `tool/make_voice.py` explains how to make it. Nepali spelling
that is not said as written, such as the silent "a" of "कलम", is handled there.

### Nepali letters with ElevenLabs

`python tool/letter_voices.py` records each Nepali letter in the pattern "क, बाट
कलम", one file per letter, as `narration/ne_nepali_ka_1.mp3` and so on. These are
used before all other recordings. It asks for the API key each time and never
saves it; the app itself never needs it. After changing a letter's word, run
`dart run tool/nepali_letters.dart` first.

## Credits

| What | Source | Licence |
| --- | --- | --- |
| Animal calls | iNaturalist and Wikimedia Commons, listed in [animals/README.md](../assets/audio/animals/README.md) | CC0, public domain, CC BY, CC BY-SA |
| Nepali voice | Piper `ne_NP-google-medium`, speaker 13, from Google's Nepali recordings (openslr.org/43) | CC BY-SA 4.0: name the source, as here |
| English voice | Kokoro v1.0, voice "Nova", with a child's pitch | Apache 2.0 |
| Background music | "Cartoon music version 3" by bombinsound, supplied by the owner of the app | Check the licence on the page it came from |

## Missing recordings

The app works without these. Add a file with the exact name (`.mp3`, `.ogg`,
`.m4a` or `.wav`), rebuild, and it is used. Use only recordings you have the
right to ship, and note the source and licence beside them.

### Animals and birds (`animals/`) - 5 are missing

The other 21 are real recordings; who made each one and its licence are in
[assets/audio/animals/README.md](../assets/audio/animals/README.md). These have
none that could be trusted, so only their name is spoken. Keep one to 2 seconds,
one clear call, never frightening.

| File | Sound |
| --- | --- |
| `elephant.mp3` | a short trumpet |
| `horse.mp3` | a short neigh |
| `buffalo.mp3` | a low grunting call |
| `rabbit.mp3` | soft sniffing or a tiny purr |
| `mouse.mp3` | two small squeaks |

### A real teacher's voice (`narration/`) - optional

A recording by a person is used before these voices when it is named after
its card: `ne_` or `en_`, and then `number_1` to `number_100`, `english_a` to
`english_z`, `nepali_vowels_1` to `_13`, `nepali_ka_1` to `_10`, `nepali_ta_1` to
`_10`, `nepali_pa_1` to `_9`, `nepali_sha_1` to `_7`, or `<subject>_<English name>`
such as `colors_red`.
