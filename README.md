# Parrot

Parrot is an Android language-learning application designed around **hands-free sentence practice**.

The defining idea is simple: a learner should be able to complete a language lesson without needing to look at or touch the phone. Parrot speaks a sentence, listens to the learner repeat it, evaluates the response, gives a score, and continues through the lesson using voice-driven navigation.

## Product concept

A normal Parrot exercise is intended to follow this loop:

```text
Speak native-language sentence
        ↓
Speak target-language sentence
        ↓
Listen to learner
        ↓
Recognize response
        ↓
Score response from 1 to 5
        ↓
Announce score
        ↓
Continue / repeat / navigate
```

Each lesson contains exactly **10 sentence pairs**.

The first scoring implementation will use recognized text and textual similarity. More advanced pronunciation analysis can be added later.

## Interaction modes

### Hands-Free Mode

This is Parrot's primary operating mode. It is intended for situations where the learner is occupied with something else, for example walking, running, or driving.

The normal lesson flow should require no screen interaction once a lesson has started.

### Desktop Mode

Desktop Mode is the visual study mode. It displays:

- the sentence in the learner's native language;
- the sentence in the target language;
- learner-oriented phonetic guidance;
- lesson and sentence position;
- simple navigation and replay controls.

It is especially useful for languages using unfamiliar writing systems such as Chinese, Japanese, Korean, Russian, Arabic, and others.

The voice command `Display` switches into Desktop Mode. `Hands-free` returns to the normal spoken lesson flow while preserving the current lesson and sentence.

### Night Mode

Night Mode provides passive listening and reinforcement.

The user selects one or more completed lessons and a playback duration. Parrot repeatedly speaks the native-language sentence followed by the target-language sentence, advances automatically, cycles through the selected lessons, and stops when the timer expires.

Night Mode does not listen for answers and does not score the learner.

The voice command `Night mode` enters this mode.

## Voice commands

The planned command grammar includes:

```text
Next
Previous
Repeat
Translation
Again

Next lesson
Previous lesson
Lesson <number>

Display
Hands-free
Night mode
```

Commands are matched against the **complete recognized utterance**. A command word appearing inside a sentence being practiced must not accidentally trigger navigation.

Examples:

- `Next` → navigation command
- `I will come next week` → learner response

`Repeat` replays only the target-language sentence.

`Translation` replays only the native-language sentence.

## Technology

Parrot is being developed as a native Android application using:

- Kotlin;
- Android Studio;
- Jetpack Compose;
- Material 3;
- Android Text-to-Speech;
- Android speech recognition;
- local persistence for progress and scores.

Current Android configuration:

```text
Package:    com.paddyfrenchman.parrot
Min SDK:    24
Target SDK: 37
Compile SDK: 37
```

## Current development status

Parrot is currently in the **project bootstrap / early implementation stage**.

The repository already contains a working Android project structure and a Compose launcher activity. The current application launches a minimal Compose screen displaying `Parrot`.

The next development target is the first talking prototype:

1. define `Sentence` and `Lesson` models;
2. add one 10-sentence built-in lesson;
3. display the current sentence;
4. add Previous / Play / Next controls;
5. speak the native-language sentence;
6. immediately speak the target-language sentence;
7. run and verify the flow on a physical Android device.

That becomes **Milestone A: Talking prototype**.

## Implementation roadmap

Development is split into progressive phases so that every stage leaves Parrot runnable and testable:

```text
Phase 0   Project bootstrap
Phase 1   Lesson data model and static player
Phase 2   Text-to-speech
Phase 3   Lesson state machine
Phase 4   Speech recognition
Phase 5   Scoring
Phase 6   Voice-command engine
Phase 7   Persistence and progress
Phase 8   Hands-free reliability
Phase 9   Night Mode
Phase 10  Desktop Mode
Phase 11  Language configuration
Phase 12  User-created lessons
Phase 13  Entitlements and billing
Phase 14  Product hardening
Phase 15  Beta testing
```

The major milestones are:

- **Milestone A — Talking prototype:** display and speak lessons.
- **Milestone B — First real Parrot:** speak, listen, recognize, and score.
- **Milestone C — Hands-Free MVP:** full voice control, progress persistence, and real-world audio reliability.
- **Milestone D — Full MVP:** Night Mode, Desktop Mode, and language configuration.
- **Milestone E — Commercial version:** user-created lessons, translation integration, billing, and hardening.

See [`docs/roadmap-high-level.md`](docs/roadmap-high-level.md) for the detailed implementation sequence.

## Repository structure

The Android source tree is organized around the main product responsibilities:

```text
app/src/main/java/com/paddyfrenchman/parrot/
├── audio/
├── commands/
├── data/
├── lesson/
├── scoring/
├── speech/
└── ui/
```

The intention is to keep lesson logic, speech I/O, command parsing, scoring, persistence, and UI clearly separated without introducing unnecessary framework complexity during the early stages.

Important project documents live under `docs/`, including:

- [`requirements.md`](docs/requirements.md) — product and functional requirements;
- [`roadmap-high-level.md`](docs/roadmap-high-level.md) — implementation roadmap;
- [`development-environment.md`](docs/development-environment.md) — development setup;
- [`textToSpeech.md`](docs/textToSpeech.md) — text-to-speech notes;
- [`google-cloud-text-to-speech.md`](docs/google-cloud-text-to-speech.md) — Google Cloud TTS research;
- [`ai-integration.md`](docs/ai-integration.md) — AI integration notes.

The detailed implementation backlog is maintained in [`issues.md`](issues.md) and mirrored into GitHub Issues.

## Build

Open the repository in Android Studio and allow Gradle to synchronize the project.

From the repository root, the normal command-line build is:

```bash
./gradlew build
```

For development, run the `app` configuration on an Android emulator or, preferably for audio testing, a physical Android device.

Speech, Bluetooth routing, microphone behavior, audio focus, background execution, and screen-lock behavior must eventually be validated on real hardware because they are central to Parrot's product concept.

## Future premium feature: user-created lessons

A later commercial version will allow entitled users to create their own 10-sentence lessons by speaking sentences in their native language.

The planned flow is:

```text
Speak native sentence
        ↓
Speech recognition
        ↓
Review / correct text
        ↓
Translate
        ↓
Review / correct translation
        ↓
Save sentence pair
```

User-created lessons will then behave like built-in lessons and participate in normal practice, scoring, progress tracking, and Night Mode.

Translation will be accessed through an abstraction rather than coupling the application to one AI or translation provider.

## Core design principle

> A user should be able to complete a language lesson without needing to touch or look at the phone.

Everything else in Parrot grows outward from that requirement.
