# Architecture

Clean Architecture, organised by feature. Dependencies point inwards: `presentation -> domain <- data`.

- **domain**: plain Dart models and repository interfaces. No Flutter, no Hive.
- **data**: repository implementations (Hive, SharedPreferences, the built-in catalog).
- **presentation**: screens, widgets and Riverpod notifiers.

Riverpod provides both state and dependency injection. `main.dart` opens storage and overrides the repository providers; tests override the same providers with in-memory versions.

## Folders

```
lib/
  main.dart                 opens storage, starts the app
  app/                      MaterialApp and start-up routing
  core/
    theme/                  colours, text, shapes
    l10n/                   the few interface strings, in both languages
    services/               audio (audio_service: who plays when; audio_output: the phone), clock
    widgets/                shared child-friendly widgets
  features/
    content/                learning items and the built-in catalog
    settings/               language, sound choices, daily goal, break reminder
    profile/                child profile and level
    progress/               stars, history, activity list, progress report
    onboarding/             splash, welcome, language, profile, level
    home/                   tiles and what each one offers
    learning/               picture cards
    quiz/                   listen and tap (Phonics, Find It and Balloon Pop)
    tracing/                free drawing and letter tracing
    games/                  Memory Match, Build a Word, Xylophone, and the games menu
    garden/                 My Garden: toys that arrive with stars
    activities/             sorting, matching, patterns, puzzles, maths
    parent/                 parent check, dashboard, history, settings, breaks
```

Activity rules (`buildQuiz`, `TraceScorer`, `MemoryGame`) are plain Dart in each
feature's `domain` folder. The state of one round lives in its screen; only
settings, profile and progress are shared through Riverpod.

Activities save their stars through the existing progress store, under the ids
`phonics_english`, `phonics_nepali`, the `game_...` ids in `ActivityIds` and
`trace_<item id>`. Renaming an id would orphan its history. The same holds for
the names of `GardenToy`, which the garden is saved under.

## Tracing

Letters and numbers are followed stroke by stroke (`letter_strokes.dart`, `nepali_strokes.dart`, `StrokeLetter`): the finger has to stay near the line and go the right way, and a hand shows each stroke. A character without strokes is rubbed over until stars fill it (`TraceScorer`). The Nepali stroke order still has to be checked by a teacher.

## Build a Word

Letters are dragged into the word under a picture (`SpellGame`, `SpellScreen`, `LetterBlock`), from Phonics and from Games. Nursery finds one missing letter; older children build the whole word, and UKG gets two letters too many. Touching a letter puts it in the next place, for small hands and screen readers. `Friend` in `core/widgets` is the moving cartoon child, also used in lessons and on Home. Its moves are short, with pauses between, and none are made when the phone asks for less motion.

## Montessori activities

- `MontessoriActivity` lists every activity, its group and its steps. There is one step per class, and the saved id is `<code>_<class>`, such as `sort_color_lkg`. Never rename a code.
- `RoundBuilder` turns an activity and a step into rounds. It is plain Dart with a seeded `Random`, so tests check thousands of rounds for one right answer and no lookalikes.
- There are two kinds of round: `ChoiceRound` (touch the answer) and `PlacementRound` (drag, or touch a piece and then a place). `RoundsScreen` plays both.
- A `Face` describes what a question, choice or piece looks like. `FaceView` draws it.
- Extra pictures and words are in `montessori_content.dart`. Everything else comes from the catalog.
- "Find Numbers" reuses the listening quiz.

To add an activity: add it to `MontessoriActivity`, write its rounds in `RoundBuilder`, and give it a name and picture. Menus, stars, history and the parent dashboard follow.

## Parent area

- `buildActivities` lists everything a child can finish, from the same catalog the child sees.
- `ProgressReport` turns saved progress into totals, the last seven days, and progress by subject and class. It is plain Dart, so it is tested without screens.
- Subject progress covers what the child's current class offers. Class progress covers what each class adds.
- Repeating an activity earns a star and counts in the totals, but does not move a progress bar.
- A multiplication sum guards the area, and leaving the app closes it. This keeps children out; it is not a password.
- The newest 500 finishes keep their dates. Totals always count everything. Progress from before dates were kept appears as "Earlier".
- The break reminder counts only time on screen. Five minutes away counts as a rest. Closing the app starts the count again.

## Data models

| Model | Fields | Stored in |
| --- | --- | --- |
| `LearningItem` | id, category, english, nepali, picture or colour or shape, minLevel | Dart constants |
| `AppSettings` | language, soundOn, effectsOn, voiceOn, slowVoice, musicOn, four volumes, dailyGoal, breakMinutes | SharedPreferences |
| `ChildProfile` | nickname, avatar, level | Hive box `profile` |
| `LearningProgress` | stars, completions per activity, active days, history (activity and time) | Hive box `progress` |
| `Garden` | the toys put down, and where each one stands | Hive box `garden` |

Hive holds plain maps through `toMap`/`fromMap`, so there is no generated code. `fromMap` supplies defaults for missing or damaged values, so an update or a bad record cannot stop the app opening.

## Sound

Screens only call `AudioService`. It reads the settings and gives each sound its turn by its `SoundRank`; see [SOUNDS.md](SOUNDS.md). `SoundNavigatorObserver` sounds screens opening and closing. `DeviceAudioOutput` keeps the most used effects decoded in low-latency players, and shares one player between prizes and tunes. `SoundLibrary` skips a missing file and names it once in the log.

Every word is recorded (see SOUNDS.md). Only without a recording is the phone's voice used. Then `DeviceAudioOutput` picks an installed voice that works offline: one that speaks the language, then the youngest-sounding (`VoiceStyle`: child, woman, man), then the clearest. Each is raised in pitch to sound like a lively teacher. Cards and letter charts use `lessonNepali` and `lessonEnglish` ("क, बाट कलम"); games use the shorter words. Phones do not say who a voice sounds like, so known names are used. Our players do not take Android's audio focus, because one would then silence another. Tests use `FakeAudio`, which records what was heard.

Recordings in `assets/audio/animals/` and `narration/` are used when present. The effects are cartoon pops, boings and slide whistles made by `tool/make_sounds.dart`. The welcome tune plays with the loading picture, or at the first touch in a browser, which allows no sound before that.

"Play next" on Home uses `nextActivity`: new, from the child's class, and a different subject from the last one.

Badges (`star_badge.dart`) and the toys a child owns (`garden.dart`) are worked out from the star count, so only the places of the toys are saved. Starting progress again takes the toys away until their stars are earned again.

In listening games and Build a Word, the answer moves gently after two wrong picks, or when a child has not touched anything for nine seconds (`hintAfter`).

## Error handling

- Speech failures are caught in `AudioService`: a phone with no voice shows a silent card, never an error.
- Each store opens on its own. One that fails is kept in memory for that session, and the others still save.
- Listening games show a sign when sound is off or the phone has no voice.
- Speech stops when the app goes to the background.

## Privacy

The child's nickname, avatar, class and progress live in Hive and never leave the phone. Android's cloud backup and phone-to-phone transfer are limited to the app settings (language, sound, daily goal, break reminder) by `backup_rules.xml` (Android 9 to 11) and `data_extraction_rules.xml` (Android 12 and newer). Moving to a new phone therefore starts a new profile. The release app requests no permissions.
