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
    services/               speech
    widgets/                shared child-friendly widgets
  features/
    content/                learning items and the built-in catalog
    settings/               language, sound
    profile/                child profile and level
    progress/               completed sets, stars, daily activity
    onboarding/             splash, welcome, language, profile, level
    home/                   tiles and what each one offers
    learning/               picture cards
    quiz/                   listen and tap (Phonics and Find It)
    tracing/                free drawing and letter tracing
    games/                  Memory Match
```

Later phases add `parent/`, `activities/` and `rewards/` beside these.

Activity rules (`buildQuiz`, `TraceScorer`, `MemoryGame`) are plain Dart in each
feature's `domain` folder. The state of one round lives in its screen; only
settings, profile and progress are shared through Riverpod.

Activities save their stars through the existing progress store, under the ids
`phonics_english`, `phonics_nepali`, `game_find`, `game_memory` and
`trace_<item id>`. The stored format has not changed.

## Data models

| Model | Fields | Stored in |
| --- | --- | --- |
| `LearningItem` | id, category, english, nepali, picture or colour or shape, minLevel | Dart constants |
| `AppSettings` | language, soundOn | SharedPreferences |
| `ChildProfile` | nickname, avatar, level | Hive box `profile` |
| `LearningProgress` | stars, completions per set, active days | Hive box `progress` |

Hive holds plain maps through `toMap`/`fromMap`, so there is no generated code. `fromMap` supplies defaults for missing or damaged values, so an update or a bad record cannot stop the app opening.

## Error handling

- Speech failures are caught in `SpeechService`: a phone with no voice shows a silent card, never an error.
- Each store opens on its own. One that fails is kept in memory for that session, and the others still save.
- Listening games show a sign when sound is off or the phone has no voice.
- Speech stops when the app goes to the background.

## Privacy

The child's nickname, avatar, class and progress live in Hive and never leave the phone. Android's cloud backup and phone-to-phone transfer are limited to the language and sound settings by `backup_rules.xml` (Android 9 to 11) and `data_extraction_rules.xml` (Android 12 and newer). Moving to a new phone therefore starts a new profile. The release app requests no permissions.
