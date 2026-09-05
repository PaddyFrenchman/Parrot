# Parrot Implementation Issues

## Purpose

This document breaks the high-level roadmap into small, independently actionable implementation steps. Each step is intended to become a GitHub issue with minimal rewriting.

Issue IDs are stable planning identifiers. GitHub issue numbers may differ once the issues are created.

Recommended GitHub issue title format:

`[P<phase>-<step>] <title>`

Example:

`[P1-03] Add first built-in 10-sentence lesson`

Each issue should remain small enough to implement, review, and test independently wherever practical.

---

# Phase 0 — Project Bootstrap

## P0-01 — Verify Android project builds locally

**Objective**

Confirm the generated Android project is healthy before feature development begins.

**Work**

- Run Gradle sync.
- Run `./gradlew build`.
- Resolve generated-project build errors only.

**Acceptance criteria**

- Gradle sync succeeds.
- `./gradlew build` succeeds from the repository root.

**Dependencies**

None.

## P0-02 — Verify Compose launcher activity

**Objective**

Confirm Parrot launches through the Compose `MainActivity`.

**Work**

- Verify `MainActivity` is registered as launcher activity.
- Verify `setContent` renders the initial Compose content.

**Acceptance criteria**

- App launches without crash.
- A visible Parrot screen is rendered using Compose.

**Dependencies**

P0-01.

## P0-03 — Verify package structure

**Objective**

Establish the initial application package layout under `com.paddyfrenchman.parrot`.

**Work**

Ensure the following packages exist under the Android source tree:

- `ui`
- `lesson`
- `speech`
- `audio`
- `scoring`
- `data`
- `commands`

**Acceptance criteria**

- All packages are under `app/src/main/java/com/paddyfrenchman/parrot/`.
- No obsolete duplicate feature folders remain directly under `app/`.

**Dependencies**

P0-01.

## P0-04 — Clean repository-local Android files

**Objective**

Prevent machine-specific Android configuration from being committed.

**Work**

- Remove `local.properties` from version control.
- Ensure `.gitignore` excludes `local.properties` and standard Android build output.

**Acceptance criteria**

- `local.properties` is not tracked.
- Fresh local Android Studio configuration does not dirty the repository with machine-specific files.

**Dependencies**

None.

## P0-05 — Define application theme baseline

**Objective**

Create a minimal Compose theme suitable for future screens.

**Work**

- Define Parrot theme wrapper.
- Use Material 3.
- Support light and dark system themes initially.

**Acceptance criteria**

- `MainActivity` renders inside the Parrot theme.
- Light/dark system setting does not break rendering.

**Dependencies**

P0-02.

## P0-06 — Add build instructions to README

**Objective**

Make the project immediately buildable by another developer.

**Work**

Document:

- Android Studio requirement.
- Gradle build command.
- emulator launch.
- physical-device launch.

**Acceptance criteria**

- Repository root README contains a short build/run section.

**Dependencies**

P0-01.

## P0-07 — Add basic CI build

**Objective**

Catch broken commits early.

**Work**

- Add GitHub Actions workflow.
- Run Gradle build on push and pull request.

**Acceptance criteria**

- CI runs automatically.
- CI fails when Gradle build fails.

**Dependencies**

P0-01.

---

# Phase 1 — Lesson Data Model and Static Lesson Player

## P1-01 — Create `Sentence` model

**Objective**

Represent one native/target sentence pair.

**Acceptance criteria**

- `Sentence` contains native and target text.
- Unit test verifies model construction.

**Dependencies**

Phase 0 complete.

## P1-02 — Create `Lesson` model

**Objective**

Represent a lesson containing sentence pairs.

**Acceptance criteria**

- `Lesson` has a stable numeric ID.
- `Lesson` contains a list of `Sentence` objects.

**Dependencies**

P1-01.

## P1-03 — Enforce 10-sentence lesson rule

**Objective**

Ensure a Parrot lesson contains exactly ten sentence pairs.

**Acceptance criteria**

- Invalid lesson sizes are rejected or prevented by construction.
- Unit tests cover fewer than 10, exactly 10, and more than 10 sentences.

**Dependencies**

P1-02.

## P1-04 — Add first built-in lesson

**Objective**

Provide one static lesson for application development.

**Acceptance criteria**

- One local lesson contains exactly 10 sentence pairs.
- Data can be loaded without UI code containing the lesson text directly.

**Dependencies**

P1-03.

## P1-05 — Add additional sample lessons

**Objective**

Provide enough content to test lesson navigation.

**Acceptance criteria**

- At least three built-in lessons exist.
- Every lesson contains exactly 10 sentence pairs.

**Dependencies**

P1-04.

## P1-06 — Create lesson repository abstraction

**Objective**

Separate lesson storage from UI and lesson navigation.

**Acceptance criteria**

- UI obtains lessons through a repository interface.
- Built-in lesson implementation is local and read-only.

**Dependencies**

P1-05.

## P1-07 — Create static lesson screen

**Objective**

Display the current lesson and current sentence.

**Acceptance criteria**

Screen displays:

- lesson number;
- sentence position;
- native sentence;
- target sentence.

**Dependencies**

P1-06.

## P1-08 — Add next sentence navigation

**Objective**

Move forward through a lesson.

**Acceptance criteria**

- Next changes application state to the next sentence.
- Navigation does not exceed sentence 10.

**Dependencies**

P1-07.

## P1-09 — Add previous sentence navigation

**Objective**

Move backward through a lesson.

**Acceptance criteria**

- Previous changes application state to the prior sentence.
- Navigation does not move before sentence 1.

**Dependencies**

P1-07.

## P1-10 — Add lesson selector

**Objective**

Allow the user to select a built-in lesson.

**Acceptance criteria**

- User can choose among available lessons.
- Selecting a lesson displays sentence 1 of that lesson.

**Dependencies**

P1-06, P1-07.

## P1-11 — Add lesson navigation tests

**Objective**

Protect the core touch-navigation behavior.

**Acceptance criteria**

- Tests cover next, previous, bounds, and lesson changes.

**Dependencies**

P1-08, P1-09, P1-10.

---

# Phase 2 — Text-to-Speech

## P2-01 — Define `SpeechOutput` interface

**Objective**

Decouple lesson behavior from Android TTS implementation.

**Acceptance criteria**

- Interface supports speaking text, stopping playback, and reporting completion/error.

**Dependencies**

Phase 1 complete.

## P2-02 — Implement Android TTS adapter

**Objective**

Provide Android `TextToSpeech` implementation of `SpeechOutput`.

**Acceptance criteria**

- TTS initializes safely.
- Initialization failure is surfaced to the caller.

**Dependencies**

P2-01.

## P2-03 — Add native-language locale configuration

**Objective**

Allow native sentences to use the correct TTS locale.

**Acceptance criteria**

- Native language locale is configurable in one central place.
- TTS uses it before speaking native text.

**Dependencies**

P2-02.

## P2-04 — Add target-language locale configuration

**Objective**

Allow target sentences to use the correct TTS locale.

**Acceptance criteria**

- Target language locale is configurable separately from native language.
- TTS switches locale correctly.

**Dependencies**

P2-02.

## P2-05 — Speak native sentence

**Objective**

Make the Play action speak the current native sentence.

**Acceptance criteria**

- Pressing Play speaks the native sentence once.

**Dependencies**

P2-03.

## P2-06 — Speak target sentence after native sentence

**Objective**

Complete the basic sentence playback pair.

**Acceptance criteria**

- Target starts only after native speech completes.
- Sequence is native then target.

**Dependencies**

P2-04, P2-05.

## P2-07 — Add target replay action

**Objective**

Replay only the target-language sentence.

**Acceptance criteria**

- Repeat action does not replay the native sentence.

**Dependencies**

P2-06.

## P2-08 — Add translation replay action

**Objective**

Replay only the native-language sentence.

**Acceptance criteria**

- Translation action speaks native text only.

**Dependencies**

P2-06.

## P2-09 — Cancel TTS on navigation

**Objective**

Prevent old speech from continuing after the learner changes sentence or lesson.

**Acceptance criteria**

- Next, Previous, and lesson changes stop current TTS immediately.

**Dependencies**

P2-06.

## P2-10 — Add basic audio-focus handling

**Objective**

Integrate playback with Android audio focus.

**Acceptance criteria**

- Parrot requests audio focus before speaking.
- Parrot releases focus after playback where appropriate.

**Dependencies**

P2-06.

---

# Phase 3 — Lesson State Machine

## P3-01 — Define lesson state model

**Objective**

Represent the deterministic lesson workflow explicitly.

**Acceptance criteria**

States include at minimum:

- Idle;
- LoadingSentence;
- SpeakingNative;
- SpeakingTarget;
- WaitingForResponse;
- Recognizing;
- Scoring;
- AnnouncingScore;
- Waiting.

**Dependencies**

Phase 2 complete.

## P3-02 — Define lesson events

**Objective**

Represent events that cause state transitions.

**Acceptance criteria**

- Navigation, TTS completion, recognition completion, scoring completion, retry, and cancellation are explicit events.

**Dependencies**

P3-01.

## P3-03 — Implement pure lesson state reducer

**Objective**

Make transitions deterministic and unit-testable.

**Acceptance criteria**

- Given state + event, next state is predictable.
- Pure transition logic does not call Android APIs.

**Dependencies**

P3-01, P3-02.

## P3-04 — Add lesson engine coordinator

**Objective**

Execute side effects required by state transitions.

**Acceptance criteria**

- Engine coordinates loading and speech based on state.

**Dependencies**

P3-03.

## P3-05 — Route Play through lesson engine

**Objective**

Remove direct TTS orchestration from UI callbacks.

**Acceptance criteria**

- UI dispatches an event.
- Lesson engine controls native/target playback.

**Dependencies**

P3-04.

## P3-06 — Route navigation through lesson engine

**Objective**

Ensure Previous and Next respect the same deterministic workflow.

**Acceptance criteria**

- Navigation events cancel existing activity and load the requested sentence through the engine.

**Dependencies**

P3-04.

## P3-07 — Add state transition tests

**Objective**

Lock down the lesson engine behavior before speech recognition is added.

**Acceptance criteria**

- Tests cover normal pair playback, next, previous, retry, and cancellation.

**Dependencies**

P3-03, P3-05, P3-06.

---

# Phase 4 — Speech Recognition

## P4-01 — Define `SpeechInput` interface

**Objective**

Decouple lesson engine from Android speech-recognition implementation.

**Acceptance criteria**

- Interface supports start, stop/cancel, recognized text, no-speech, timeout, and error events.

**Dependencies**

Phase 3 complete.

## P4-02 — Implement Android speech recognizer adapter

**Objective**

Wrap Android speech-recognition APIs behind `SpeechInput`.

**Acceptance criteria**

- Recognizer can start and stop cleanly.
- Android callbacks are mapped into application events.

**Dependencies**

P4-01.

## P4-03 — Add microphone permission flow

**Objective**

Request microphone access only when needed and handle refusal.

**Acceptance criteria**

- First recognition request triggers permission flow when necessary.
- Permission denial produces a usable error state.

**Dependencies**

P4-02.

## P4-04 — Configure target-language recognition locale

**Objective**

Recognize the learner in the language being studied.

**Acceptance criteria**

- Speech recognizer receives configured target locale.

**Dependencies**

P4-02.

## P4-05 — Start listening after target playback

**Objective**

Extend the lesson engine from playback into learner response capture.

**Acceptance criteria**

- Recognition begins only after target TTS completes.

**Dependencies**

P4-04.

## P4-06 — Display recognized text for debugging

**Objective**

Make recognition behavior visible during development.

**Acceptance criteria**

- Most recent recognition result is shown on screen in debug builds or development UI.

**Dependencies**

P4-05.

## P4-07 — Handle no-speech and timeout

**Objective**

Prevent recognition from hanging indefinitely.

**Acceptance criteria**

- Timeout and no-speech cases return the lesson engine to a known state.

**Dependencies**

P4-05.

## P4-08 — Cancel recognition on navigation

**Objective**

Ensure sentence changes stop active recognition.

**Acceptance criteria**

- Next, Previous, Again, and lesson changes cancel active recognizer sessions.

**Dependencies**

P4-05.

## P4-09 — Handle recognizer lifecycle safely

**Objective**

Avoid leaks and stale callbacks.

**Acceptance criteria**

- Recognizer is released appropriately when activity/app lifecycle requires it.

**Dependencies**

P4-02.

---

# Phase 5 — Scoring

## P5-01 — Define `SentenceScorer` interface

**Objective**

Decouple scoring policy from lesson engine.

**Acceptance criteria**

- Interface accepts expected and recognized text.
- Result is constrained to 1 through 5.

**Dependencies**

Phase 4 complete.

## P5-02 — Implement text normalization

**Objective**

Remove irrelevant textual differences before scoring.

**Acceptance criteria**

Normalization handles:

- case;
- punctuation;
- repeated whitespace;
- leading/trailing whitespace.

**Dependencies**

P5-01.

## P5-03 — Implement initial similarity algorithm

**Objective**

Produce a basic response-accuracy score from recognized text.

**Acceptance criteria**

- Algorithm produces deterministic similarity value.
- Unit tests cover exact, near, partial, and unrelated responses.

**Dependencies**

P5-02.

## P5-04 — Map similarity to 1–5 Parrot score

**Objective**

Convert similarity into the user-facing Parrot scale.

**Acceptance criteria**

- Scores range only from 1 to 5.
- Mapping is documented and unit-tested.

**Dependencies**

P5-03.

## P5-05 — Integrate scoring into lesson engine

**Objective**

Score recognized learner responses automatically.

**Acceptance criteria**

- Recognized answer triggers `Scoring` state.
- Score result advances engine to score announcement.

**Dependencies**

P5-04.

## P5-06 — Display current score

**Objective**

Show the learner's result on screen.

**Acceptance criteria**

- Current sentence score is visible after scoring.

**Dependencies**

P5-05.

## P5-07 — Announce score with TTS

**Objective**

Make score available hands-free.

**Acceptance criteria**

- Score is spoken after evaluation.
- Announcement uses native language configuration.

**Dependencies**

P5-05.

## P5-08 — Complete one full sentence loop

**Objective**

Validate the first complete Parrot learning cycle.

**Acceptance criteria**

One interaction performs:

native TTS → target TTS → listen → recognize → score → announce score.

**Dependencies**

P5-06, P5-07.

---

# Phase 6 — Voice Command Engine

## P6-01 — Define `VoiceCommand` model

**Objective**

Represent every supported hands-free command explicitly.

**Acceptance criteria**

Command model covers:

- Next;
- Previous;
- Repeat;
- Translation;
- Again;
- Next lesson;
- Previous lesson;
- Lesson number;
- Display;
- Hands-free;
- Night mode.

**Dependencies**

Phase 5 complete.

## P6-02 — Implement complete-utterance command parser

**Objective**

Prevent command keywords inside normal sentences from triggering navigation.

**Acceptance criteria**

- `Next` matches.
- `I will see you next week` does not match.
- Parser is independent from Android STT.

**Dependencies**

P6-01.

## P6-03 — Add parser unit tests

**Objective**

Protect command grammar behavior.

**Acceptance criteria**

- Positive and negative examples exist for every command.

**Dependencies**

P6-02.

## P6-04 — Integrate sentence navigation commands

**Objective**

Handle Next, Previous, Repeat, Translation, and Again.

**Acceptance criteria**

- All five commands work without touching the screen.

**Dependencies**

P6-03.

## P6-05 — Integrate lesson navigation commands

**Objective**

Support lesson-level navigation by voice.

**Acceptance criteria**

- Next lesson works.
- Previous lesson works.
- `Lesson <number>` selects a valid lesson.

**Dependencies**

P6-03.

## P6-06 — Add command-vs-answer routing

**Objective**

Distinguish a learner response from a voice command while waiting for speech.

**Acceptance criteria**

- Recognized utterance is checked against command parser first.
- Non-command utterance continues to scoring.

**Dependencies**

P6-04, P6-05.

## P6-07 — Define command collision strategy

**Objective**

Handle the case where a legitimate lesson answer is itself a command word.

**Acceptance criteria**

- Behavior for answers such as `Next` or `Repeat` is explicitly documented and implemented.

**Dependencies**

P6-06.

## P6-08 — Validate complete touch-free lesson

**Objective**

Prove a learner can complete a lesson without screen interaction.

**Acceptance criteria**

- Ten-sentence lesson can be completed using audio and voice only.

**Dependencies**

P6-07.

---

# Phase 7 — Local Persistence and Progress

## P7-01 — Define progress data model

**Objective**

Represent current position, scores, and completion state.

**Acceptance criteria**

- Model supports current lesson, current sentence, score records, and completed lessons.

**Dependencies**

Phase 6 complete.

## P7-02 — Add settings persistence with DataStore

**Objective**

Persist simple application state and preferences.

**Acceptance criteria**

- Current lesson and sentence can be stored and restored.

**Dependencies**

P7-01.

## P7-03 — Define attempt/history storage requirements

**Objective**

Decide whether relational persistence is required before adding Room.

**Acceptance criteria**

- Short design note defines stored score/history records and expected queries.

**Dependencies**

P7-01.

## P7-04 — Add Room database if required

**Objective**

Persist structured score and lesson-completion records.

**Acceptance criteria**

- Structured progress survives process termination.
- Database access is behind a repository abstraction.

**Dependencies**

P7-03.

## P7-05 — Restore learner position at startup

**Objective**

Resume where the learner stopped.

**Acceptance criteria**

- Reopening the app restores lesson and sentence position.

**Dependencies**

P7-02.

## P7-06 — Persist sentence scores

**Objective**

Keep learner performance across sessions.

**Acceptance criteria**

- Completed sentence scores remain after app restart.

**Dependencies**

P7-04 if Room is used, otherwise selected persistence implementation.

## P7-07 — Mark completed lessons

**Objective**

Track lessons eligible for later Night Mode use.

**Acceptance criteria**

- Finishing all ten sentences records lesson completion.

**Dependencies**

P7-06.

---

# Phase 8 — Hands-Free Reliability

## P8-01 — Add structured lesson-engine logging

**Objective**

Make hands-free failures diagnosable.

**Acceptance criteria**

- Logs include state transitions and important events.

**Dependencies**

Phase 7 complete.

## P8-02 — Add TTS event logging

**Objective**

Trace speech-output lifecycle.

**Acceptance criteria**

- Start, completion, cancellation, and errors are logged.

**Dependencies**

P8-01.

## P8-03 — Add STT event logging

**Objective**

Trace recognition lifecycle.

**Acceptance criteria**

- Start, result, timeout, cancellation, and errors are logged.

**Dependencies**

P8-01.

## P8-04 — Test wired and Bluetooth audio output

**Objective**

Validate TTS routing to common audio devices.

**Acceptance criteria**

- Device matrix and results are documented.
- Critical routing failures are fixed.

**Dependencies**

P8-02.

## P8-05 — Test Bluetooth microphone input

**Objective**

Validate learner responses through Bluetooth microphones.

**Acceptance criteria**

- Supported headset/car cases are documented.
- Recognition works for at least one representative Bluetooth headset.

**Dependencies**

P8-03.

## P8-06 — Handle audio-focus interruption

**Objective**

React safely to other apps, navigation prompts, and calls.

**Acceptance criteria**

- Playback pauses/stops consistently on focus loss.
- Lesson state remains recoverable.

**Dependencies**

P8-02.

## P8-07 — Handle app backgrounding

**Objective**

Keep lesson state coherent when app leaves foreground.

**Acceptance criteria**

- Background/foreground transitions do not duplicate speech or recognition sessions.

**Dependencies**

P8-01.

## P8-08 — Handle screen lock/unlock

**Objective**

Validate hands-free behavior when the screen is not actively used.

**Acceptance criteria**

- Lock/unlock does not corrupt lesson state.

**Dependencies**

P8-07.

## P8-09 — Validate noisy-environment behavior

**Objective**

Characterize recognition reliability outside quiet rooms.

**Acceptance criteria**

- Walking/outdoor/noisy test notes exist.
- Timeouts and retry behavior remain usable.

**Dependencies**

P8-05.

## P8-10 — Validate phone-in-pocket lesson

**Objective**

Prove the defining hands-free use case.

**Acceptance criteria**

- Several lessons can be completed with phone in pocket and Bluetooth headset.

**Dependencies**

P8-04 through P8-09.

---

# Phase 9 — Night Mode

## P9-01 — Define Night Mode configuration model

**Objective**

Represent selected lessons and playback duration.

**Acceptance criteria**

- Configuration stores lesson selection and timer duration.

**Dependencies**

Phase 8 complete.

## P9-02 — Add Night Mode setup UI

**Objective**

Allow users to configure passive playback.

**Acceptance criteria**

- User can choose completed lessons and duration.

**Dependencies**

P9-01, P7-07.

## P9-03 — Add Night Mode state flow

**Objective**

Create passive playback separate from normal exercise/scoring flow.

**Acceptance criteria**

- Night Mode speaks native then target and advances automatically.
- No recognition or scoring occurs.

**Dependencies**

P9-01.

## P9-04 — Cycle selected lessons continuously

**Objective**

Loop through configured content until timer expiration.

**Acceptance criteria**

- Playback wraps from last selected lesson to first.

**Dependencies**

P9-03.

## P9-05 — Add Night Mode timer

**Objective**

Stop passive playback automatically.

**Acceptance criteria**

- Playback stops when configured duration expires.

**Dependencies**

P9-04.

## P9-06 — Add Night Mode voice command integration

**Objective**

Enter Night Mode hands-free when configuration exists.

**Acceptance criteria**

- `Night mode` starts playback when configuration is valid.
- Missing configuration sends user to configuration flow or requests setup.

**Dependencies**

P9-02, P9-05.

## P9-07 — Add background playback support

**Objective**

Allow Night Mode to continue with screen off where Android permits.

**Acceptance criteria**

- Required foreground/background service behavior is implemented.
- Persistent notification is shown when Android requires it.

**Dependencies**

P9-05.

---

# Phase 10 — Desktop Mode

## P10-01 — Define application interaction mode

**Objective**

Represent Hands-Free, Desktop, and Night modes explicitly.

**Acceptance criteria**

- Current mode is application state, not an implicit UI condition.

**Dependencies**

Phase 9 complete.

## P10-02 — Create Desktop Mode Compose screen

**Objective**

Provide the visual-focused study experience.

**Acceptance criteria**

Screen displays native text, target text, lesson number, sentence position, and controls.

**Dependencies**

P10-01.

## P10-03 — Add Desktop Mode playback controls

**Objective**

Provide Previous, Play pair, Repeat target, and Next controls.

**Acceptance criteria**

- Controls operate through lesson engine rather than bypassing it.

**Dependencies**

P10-02.

## P10-04 — Preserve lesson position across mode changes

**Objective**

Make Desktop and Hands-Free views different surfaces over the same lesson state.

**Acceptance criteria**

- Switching mode preserves current lesson and sentence.

**Dependencies**

P10-01, P10-02.

## P10-05 — Integrate `Display` command

**Objective**

Enter Desktop Mode by voice.

**Acceptance criteria**

- `Display` switches to Desktop Mode and preserves position.

**Dependencies**

P10-04.

## P10-06 — Integrate `Hands-free` command

**Objective**

Return to hands-free mode by voice.

**Acceptance criteria**

- `Hands-free` exits Desktop Mode and preserves position.

**Dependencies**

P10-04.

## P10-07 — Define `PronunciationGuide` interface

**Objective**

Separate phonetic guidance generation from Desktop Mode UI.

**Acceptance criteria**

- Interface accepts sentence, target language, and native language.
- Output supports human-readable learner guidance.

**Dependencies**

P10-02.

## P10-08 — Implement first pronunciation guide

**Objective**

Provide useful guidance for one initial target language.

**Acceptance criteria**

- Desktop Mode can display pronunciation help for the chosen initial language.

**Dependencies**

P10-07.

---

# Phase 11 — Language Configuration

## P11-01 — Define `LanguagePair` model

**Objective**

Represent native and target languages centrally.

**Acceptance criteria**

- Language pair includes stable locale identifiers for TTS and STT.

**Dependencies**

Phase 10 complete.

## P11-02 — Replace scattered hard-coded locales

**Objective**

Make speech components depend on `LanguagePair`.

**Acceptance criteria**

- TTS and STT no longer contain fixed language constants.

**Dependencies**

P11-01.

## P11-03 — Associate lessons with language pair

**Objective**

Ensure lesson catalogue can support multiple language combinations.

**Acceptance criteria**

- Lessons can be filtered/loaded for a selected language pair.

**Dependencies**

P11-01.

## P11-04 — Add language configuration UI

**Objective**

Allow the user to select native and target languages.

**Acceptance criteria**

- User can choose a supported language pair.
- Selection persists.

**Dependencies**

P11-01.

## P11-05 — Connect pronunciation guide to language configuration

**Objective**

Choose appropriate pronunciation guidance by language pair.

**Acceptance criteria**

- Unsupported pairs fail gracefully.

**Dependencies**

P11-01, P10-07.

## P11-06 — Verify lesson engine is language-agnostic

**Objective**

Confirm adding language pairs does not require lesson-engine changes.

**Acceptance criteria**

- At least two language pairs can use the same engine interfaces.

**Dependencies**

P11-02 through P11-05.

---

# Phase 12 — User-Created Lessons

## P12-01 — Define user-created lesson metadata

**Objective**

Distinguish built-in and user-created lessons.

**Acceptance criteria**

- Lesson source/type is represented explicitly.

**Dependencies**

Phase 11 complete.

## P12-02 — Create lesson-creation workflow state model

**Objective**

Represent the multi-step sentence creation flow explicitly.

**Acceptance criteria**

States cover dictate, recognize, review, translate, review translation, save.

**Dependencies**

P12-01.

## P12-03 — Capture native sentence by voice

**Objective**

Use speech recognition to draft a native-language sentence.

**Acceptance criteria**

- Recognized native text appears in editable review UI.

**Dependencies**

P12-02.

## P12-04 — Add native sentence correction UI

**Objective**

Allow learner to fix STT errors before translation.

**Acceptance criteria**

- Text can be edited and confirmed.

**Dependencies**

P12-03.

## P12-05 — Define `TranslationService` interface

**Objective**

Keep translation provider independent from lesson creation.

**Acceptance criteria**

- Interface accepts text, source language, and target language.

**Dependencies**

P12-02.

## P12-06 — Implement initial translation provider

**Objective**

Generate a target-language draft translation.

**Acceptance criteria**

- Provider implementation is behind `TranslationService`.
- Provider failure is surfaced cleanly.

**Dependencies**

P12-05.

## P12-07 — Add translation review/edit UI

**Objective**

Allow learner to correct generated target text before saving.

**Acceptance criteria**

- Translation can be edited and confirmed.

**Dependencies**

P12-06.

## P12-08 — Save one user-created sentence pair

**Objective**

Persist an approved native/target pair in a draft lesson.

**Acceptance criteria**

- Approved pair survives navigating within creation flow.

**Dependencies**

P12-04, P12-07.

## P12-09 — Enforce exactly 10 pairs before lesson completion

**Objective**

Apply the same lesson-size rule to custom lessons.

**Acceptance criteria**

- Draft can contain up to 10 pairs.
- Lesson cannot be finalized before 10 valid pairs exist.

**Dependencies**

P12-08.

## P12-10 — Persist completed custom lesson

**Objective**

Store a finalized user-created lesson locally.

**Acceptance criteria**

- Finalized lesson appears in lesson catalogue after app restart.

**Dependencies**

P12-09.

## P12-11 — Practice custom lesson in normal flow

**Objective**

Ensure custom lessons use exactly the same lesson engine as built-in content.

**Acceptance criteria**

- Custom lesson supports TTS, recognition, scoring, commands, and progress.

**Dependencies**

P12-10.

---

# Phase 13 — Entitlements and Billing

## P13-01 — Define `EntitlementService`

**Objective**

Separate premium access checks from lesson creation.

**Acceptance criteria**

- `canCreateLessons()` or equivalent is available behind an interface.

**Dependencies**

Phase 12 complete.

## P13-02 — Gate custom lesson creation

**Objective**

Prevent non-entitled users from entering premium creation flow.

**Acceptance criteria**

- Access decision uses `EntitlementService` only.

**Dependencies**

P13-01.

## P13-03 — Integrate Google Play Billing client

**Objective**

Connect Parrot to Google Play purchase state.

**Acceptance criteria**

- Billing connection is lifecycle-safe.
- Purchase state can be queried.

**Dependencies**

P13-01.

## P13-04 — Support one-time purchase entitlement

**Objective**

Allow permanent premium unlock as one possible commercial model.

**Acceptance criteria**

- Verified one-time purchase enables custom lesson creation.

**Dependencies**

P13-03.

## P13-05 — Support subscription entitlement

**Objective**

Allow active subscription as another premium model.

**Acceptance criteria**

- Active subscription enables custom lesson creation.
- Expired subscription is detected.

**Dependencies**

P13-03.

## P13-06 — Define post-expiry custom lesson policy

**Objective**

Decide what happens to previously created lessons after subscription expiry.

**Acceptance criteria**

- Product policy is documented and reflected in entitlement behavior.

**Dependencies**

P13-05.

## P13-07 — Add billing/entitlement tests

**Objective**

Protect access rules from regressions.

**Acceptance criteria**

- Tests cover entitled, non-entitled, expired, and restored purchase states.

**Dependencies**

P13-04, P13-05, P13-06.

---

# Phase 14 — Product Hardening

## P14-01 — Add crash reporting

**Objective**

Capture production crashes during external testing.

**Acceptance criteria**

- Uncaught crashes produce diagnostic reports in the selected service.

**Dependencies**

Commercial feature work substantially complete.

## P14-02 — Standardize application logging

**Objective**

Replace ad-hoc debug output with structured logging policy.

**Acceptance criteria**

- Sensitive learner content is not logged unintentionally.
- Log levels are defined.

**Dependencies**

P8-01 through P8-03.

## P14-03 — Accessibility review

**Objective**

Ensure visual controls are usable with Android accessibility tooling.

**Acceptance criteria**

- Important controls have meaningful semantics/content descriptions.
- Large controls remain readable and tappable.

**Dependencies**

Desktop and primary UI complete.

## P14-04 — Improve permission UX

**Objective**

Explain microphone and other required permissions clearly.

**Acceptance criteria**

- Permission denial and permanent denial have useful recovery instructions.

**Dependencies**

P4-03.

## P14-05 — Add offline and service-error states

**Objective**

Prevent network/provider failures from creating dead-end UI states.

**Acceptance criteria**

- Translation, STT, and other provider failures have explicit user-visible handling.

**Dependencies**

Relevant network/provider integrations complete.

## P14-06 — Expand lesson-engine unit tests

**Objective**

Cover complete engine behavior, edge cases, and interruption paths.

**Acceptance criteria**

- Normal, navigation, retry, cancellation, and error transitions are covered.

**Dependencies**

Core engine stable.

## P14-07 — Expand command-parser tests

**Objective**

Cover language, spacing, punctuation, and collision edge cases.

**Acceptance criteria**

- Every supported command has positive and negative test cases.

**Dependencies**

P6-07.

## P14-08 — Expand scoring tests

**Objective**

Validate score stability across representative recognition differences.

**Acceptance criteria**

- Exact, punctuation, casing, near-match, partial, and unrelated examples are covered.

**Dependencies**

P5-04.

## P14-09 — Add Compose UI tests

**Objective**

Protect primary user flows at UI level.

**Acceptance criteria**

- Tests cover lesson display, touch navigation, and major mode transitions.

**Dependencies**

Primary screens stable.

## P14-10 — Add persistence migration tests

**Objective**

Protect user progress during schema evolution.

**Acceptance criteria**

- Existing persisted state can migrate to current schema without data loss.

**Dependencies**

P7 persistence implementation finalized.

## P14-11 — Add UI localization framework

**Objective**

Remove hard-coded visible interface text.

**Acceptance criteria**

- UI strings are resource-based and ready for translation.

**Dependencies**

Primary UI stable.

## P14-12 — Add ktlint

**Objective**

Enforce Kotlin formatting consistently.

**Acceptance criteria**

- Local and CI lint task exists.

**Dependencies**

None.

## P14-13 — Add detekt

**Objective**

Add static analysis for Kotlin code quality.

**Acceptance criteria**

- Detekt runs locally and in CI.

**Dependencies**

None.

## P14-14 — Add CI unit-test gate

**Objective**

Prevent merges when automated tests fail.

**Acceptance criteria**

- CI executes unit tests and reports failure correctly.

**Dependencies**

P0-07.

## P14-15 — Review battery and background behavior

**Objective**

Ensure long-running audio modes do not abuse Android background execution or battery.

**Acceptance criteria**

- Night Mode and hands-free behavior comply with Android execution constraints.
- Known battery tradeoffs are documented.

**Dependencies**

P9-07.

## P14-16 — Produce signed release build

**Objective**

Create a build suitable for external beta distribution.

**Acceptance criteria**

- Release variant builds successfully.
- Signing configuration is documented without committing secrets.

**Dependencies**

P14-01 through P14-15 as applicable.

---

# Phase 15 — Beta Validation

## P15-01 — Define beta test matrix

**Objective**

Turn product validation into repeatable scenarios.

**Acceptance criteria**

Matrix includes walking, running, car Bluetooth, earbuds, noise, network loss, Android versions, Night Mode, and Desktop Mode.

**Dependencies**

Phase 14 complete.

## P15-02 — Test walking use case

**Objective**

Validate hands-free behavior while walking outdoors.

**Acceptance criteria**

- Results and failures are recorded against the beta matrix.

**Dependencies**

P15-01.

## P15-03 — Test running use case

**Objective**

Validate speech recognition and controls under movement and heavier breathing.

**Acceptance criteria**

- Results and failures are recorded.

**Dependencies**

P15-01.

## P15-04 — Test car Bluetooth use case

**Objective**

Validate hands-free interaction through representative vehicle audio.

**Acceptance criteria**

- TTS, STT, commands, and interruptions are exercised.

**Dependencies**

P15-01.

## P15-05 — Test earbuds/headset use case

**Objective**

Validate common personal Bluetooth audio devices.

**Acceptance criteria**

- At least two representative devices are tested where available.

**Dependencies**

P15-01.

## P15-06 — Test weak/no-network behavior

**Objective**

Characterize which Parrot features degrade when connectivity is poor.

**Acceptance criteria**

- App does not become stuck.
- User receives understandable feedback.

**Dependencies**

P15-01.

## P15-07 — Test noisy-environment recognition

**Objective**

Measure usability in realistic background noise.

**Acceptance criteria**

- Results are documented with representative environments.

**Dependencies**

P15-01.

## P15-08 — Test multiple accents

**Objective**

Identify STT/scoring problems caused by learner accent variation.

**Acceptance criteria**

- At least a small set of accent variations is tested for the initial target language.

**Dependencies**

P15-01.

## P15-09 — Test supported Android versions

**Objective**

Validate behavior across the supported OS range.

**Acceptance criteria**

- Minimum SDK and current target-era Android versions are represented in testing.

**Dependencies**

P15-01.

## P15-10 — Test long-session stability

**Objective**

Catch memory, lifecycle, and audio-state problems that appear over time.

**Acceptance criteria**

- Multiple consecutive lessons complete without state corruption or resource leakage.

**Dependencies**

P15-01.

## P15-11 — Test Night Mode end to end

**Objective**

Validate timer, cycling, background playback, and stop behavior.

**Acceptance criteria**

- Night Mode runs for a representative long duration without interaction.

**Dependencies**

P15-01.

## P15-12 — Test Desktop/Hands-Free switching

**Objective**

Validate seamless mode switching during real lesson use.

**Acceptance criteria**

- Position and state remain correct across repeated switches.

**Dependencies**

P15-01.

## P15-13 — Collect and categorize beta feedback

**Objective**

Turn tester observations into actionable product work.

**Acceptance criteria**

- Feedback is categorized into bugs, usability issues, recognition/scoring problems, and feature requests.

**Dependencies**

P15-02 through P15-12.

## P15-14 — Evaluate core product question

**Objective**

Determine whether Parrot succeeds at its defining use case.

**Acceptance criteria**

A written conclusion answers:

> Can the learner actually use Parrot without looking at or touching the phone?

with supporting beta evidence and remaining blockers.

**Dependencies**

P15-13.

---

# Suggested GitHub Labels

Recommended labels when these planning entries are converted into GitHub issues:

- `phase-0-bootstrap`
- `phase-1-lessons`
- `phase-2-tts`
- `phase-3-engine`
- `phase-4-stt`
- `phase-5-scoring`
- `phase-6-commands`
- `phase-7-persistence`
- `phase-8-hands-free`
- `phase-9-night-mode`
- `phase-10-desktop-mode`
- `phase-11-languages`
- `phase-12-custom-lessons`
- `phase-13-billing`
- `phase-14-hardening`
- `phase-15-beta`
- `bug`
- `enhancement`
- `documentation`
- `testing`
- `blocked`

---

# Issue Workflow

For implementation work:

1. Select the earliest unblocked issue.
2. Confirm its dependencies are complete.
3. Implement only the defined scope unless a tightly coupled correction is necessary.
4. Add or update tests required by the acceptance criteria.
5. Link the implementation commit or pull request to the GitHub issue.
6. Close the issue only when every acceptance criterion is satisfied.
7. Update this document if the implementation reveals a missing prerequisite or changes the planned sequence.

This file is the planning index. GitHub Issues should become the live execution record once individual entries are created there.
