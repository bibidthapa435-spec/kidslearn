# Sano Sathi: requirements and roadmap

## Requirements in brief

| Area | Decision |
| --- | --- |
| Users | Children aged 2–6 (Nursery, LKG, UKG); parents; Montessori schools |
| Platform | Android first. The web build is for development preview only |
| Languages | Nepali and English. Every learning item carries both |
| Offline | All learning content ships inside the app. No account, no server, no analytics |
| Privacy | Only a nickname and avatar are stored, and only on the device |
| Reading | A child never has to read to proceed: pictures, speech and icons lead |
| Mistakes | Never punished: no lost stars, no buzzers, no fail screens |

## Risks

| Risk | Plan |
| --- | --- |
| Many phones have no Nepali text-to-speech voice | Try `ne-NP`, then `hi-IN` (reads Devanagari, with a Hindi accent). Phase 9 adds recorded Nepali clips, which play before TTS |
| Emoji pictures look different on each phone | Used as working illustrations; each item has one `picture` field, so artwork can replace them in Phase 9 |
| Google Play "Designed for Families" rules | No ads, no tracking, no external links outside the parent area |
| Nepali wording errors | A Nepali early-years teacher should review the catalog before release |

## Phases

A phase is finished only when `flutter analyze` is clean, all tests pass, and its screens have been opened and used.

| Phase | Contents | Status |
| --- | --- | --- |
| 1. Foundation | Project, theme, storage, speech, onboarding, home, picture cards | Done |
| 2. UI and activities | New home, phonics listen-and-tap, free drawing and tracing, Find It, Memory Match, class picker, animations | Done in code; not yet tried on an Android phone |
| 3. Android readiness | Git, backup privacy, Android settings, bug fixes, audio signs | Done in code; device testing waits for an Android SDK and phone |
| 4. Parent area | Parent check, dashboard, history, progress by subject and class, settings, daily goal, break reminder, reset | Done in code; not yet tried on an Android phone |
| 5. Montessori activities | Sorting, matching, patterns, puzzles, maths (counting, adding, taking away, comparing), by class | Done in code; not yet tried on an Android phone |
| 6. Sound and voice | Sound effects, music, voice choice, volumes, star badges | Done in code; not yet heard on an Android phone |
| 6b. Livelier learning | Young voice, praise, confetti, Play next, letter charts with play-along | Done in code; not yet tried on an Android phone |
| 6c. New look | Loading picture with a moving bar, Himalaya scenery, chunky cards, colourful letters, exercise-book tracing | Done in code; not yet tried on an Android phone |
| 7. More games and objects | Balloon Pop, Build a Word, Xylophone with three tunes, My World (vehicles, body, nature), hints for a child who is stuck, My Garden toys, app icon | Done; tried on an Android 17 emulator, not yet on a real phone |
| 8. More learning | Rhymes and stories, odd one out, size ordering, stroke order in tracing | Next |
| 9. Release | Recorded audio, artwork, testing on a real phone, signing, privacy policy, Play listing | |
