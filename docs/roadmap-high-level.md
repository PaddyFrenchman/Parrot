# Parrot Implementation Roadmap

## Purpose

This roadmap defines the implementation sequence for the first working versions of Parrot.

The guiding principle is to build the smallest complete learning loop first, then progressively add speech recognition, scoring, voice control, persistence, advanced modes, and commercial features.

Each phase should leave the application in a runnable and testable state.

---

# Phase 0 — Project Bootstrap

## Goal

Create a clean Android application that builds and runs on both an emulator and a physical Android device.

## Work

- Create Android Studio project.
- Kotlin.
- Jetpack Compose.
- Gradle Wrapper.
- Establish package naming.
- Add basic application structure.
- Add GitHub `.gitignore`.
- Add a minimal README describing how to build and run.
- Establish debug and release build variants.
- Confirm application launches on Android Emulator and a physical Android device.

## Initial architecture

```text
app/
  ui/
  lesson/
  speech/
  audio/
  scoring/
  data/
  commands/
```

Do not introduce dependency-injection frameworks or complex architectural libraries yet.

## Exit criteria

`./gradlew build` passes and Parrot displays a simple home screen on a real Android phone.

---

# Phase 1 — Lesson Data Model and Static Lesson Player

## Goal

Implement Parrot without speech recognition first. The application should already be capable of presenting and navigating a real lesson.

## Work

Create the core model:

```kotlin
data class Sentence(
    val native: String,
    val target: String
)

data class Lesson(
    val id: Int,
    val sentences: List<Sentence>
)
```

Add several local sample lessons containing exactly 10 sentence pairs.

Implement:

- load lesson;
- select lesson;
- display current sentence;
- previous sentence;
- next sentence;
- sentence counter such as `4 / 10`;
- target and native-language text;
- simple lesson selector.

## UI

Create one deliberately simple Compose screen containing:

```text
Lesson 1
Sentence 4 / 10

Native sentence

Target sentence

[ Previous ] [ Play ] [ Next ]
```

The application state, not the UI controls themselves, should own lesson navigation.

## Exit criteria

A user can complete navigation through several 10-sentence lessons entirely using touch controls.

---

# Phase 2 — Text-to-Speech

## Goal

Make Parrot speak.

## Work

Create a `SpeechOutput` abstraction around Android text-to-speech.

Support separate language configuration for:

- native language;
- target language.

Implement the basic sequence:

```text
Speak native sentence
        ↓
Speak target sentence
        ↓
Stop
```

Add:

- target-language replay;
- native-language translation replay;
- proper cancellation when the user moves to another sentence;
- TTS initialization/error handling;
- audio-focus handling where practical.

## First target language pair

Use one fixed pair during initial development, for example:

```text
Native: English
Target: French
```

Language selection comes later.

## Exit criteria

For every sentence, Parrot reliably speaks the native sentence followed by the target sentence on a physical Android phone.

---

# Phase 3 — Lesson State Machine

## Goal

Move the learning workflow out of UI callbacks and into an explicit deterministic engine.

## Core states

```text
Idle
LoadingSentence
SpeakingNative
SpeakingTarget
WaitingForResponse
Recognizing
Scoring
AnnouncingScore
Waiting
```

Create a lesson engine responsible for transitions.

Conceptually:

```text
LOAD
 ↓
SPEAK NATIVE
 ↓
SPEAK TARGET
 ↓
WAIT FOR RESPONSE
```

Initially the last state can simply stop.

Touch navigation must communicate with the state machine rather than bypass it.

## Why now

This state machine becomes the backbone of:

- speech recognition;
- voice commands;
- scoring;
- Night Mode;
- Desktop Mode;
- interruption handling.

## Exit criteria

Sentence playback and navigation operate entirely through the lesson engine.

---

# Phase 4 — Speech Recognition

## Goal

Allow the learner to repeat the sentence.

## Work

Create a `SpeechInput` abstraction around Android speech recognition.

After the target sentence is spoken:

```text
Speak native
 ↓
Speak target
 ↓
Listen
 ↓
Recognize learner response
```

Display the recognized text temporarily for debugging.

Handle:

- microphone permission;
- recognition timeout;
- no speech detected;
- recognizer unavailable;
- cancellation when navigating;
- recognizer lifecycle.

Use the target-language locale when recognizing the learner's answer.

## Exit criteria

Parrot speaks a target sentence, listens to the learner, and reliably obtains recognized target-language text.

---

# Phase 5 — Scoring

## Goal

Complete the first true Parrot learning loop.

## Work

Create a scoring interface:

```kotlin
interface SentenceScorer {
    fun score(
        expected: String,
        recognized: String
    ): Int
}
```

Initial implementation can use normalized textual similarity.

Normalization should initially handle:

- case;
- punctuation;
- repeated whitespace;
- common recognition formatting differences.

Return:

```text
1 = bad
2 = significant errors
3 = partially correct
4 = very good
5 = essentially correct
```

Then complete the loop:

```text
Speak native
 ↓
Speak target
 ↓
Listen
 ↓
Recognize
 ↓
Score
 ↓
Announce score
```

The score should also appear on screen.

## Exit criteria

A complete sentence exercise works from beginning to end on a physical device.

This is the first genuine Parrot MVP milestone.

---

# Phase 6 — Voice Command Engine

## Goal

Make normal lesson use genuinely hands-free.

## Commands

Implement the defined command grammar:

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

## Parser design

Create a command parser separate from the Android speech-recognition layer.

For example:

```kotlin
sealed interface VoiceCommand {
    data object Next : VoiceCommand
    data object Previous : VoiceCommand
    data object Repeat : VoiceCommand
    data object Translation : VoiceCommand
    data object Again : VoiceCommand
}
```

Only complete recognized utterances should match commands.

For example, `Next` is a command, while `I will see you next week` is not.

## Command priority

When Parrot is waiting for an answer, recognized speech should first be checked against the command grammar.

If it is not a command, treat it as the learner's sentence response.

## Exit criteria

A complete lesson can be performed without touching the phone.

---

# Phase 7 — Local Persistence and Progress

## Goal

Remember the learner's position and performance.

## Work

Persist:

- current lesson;
- current sentence;
- individual scores;
- completed lessons.

Use a simple Android persistence mechanism initially. Room is recommended for structured progress records.

Lesson source data can remain separate and read-only.

Avoid designing cloud synchronization at this stage.

## Exit criteria

Closing and reopening Parrot restores the learner's position and accumulated progress.

---

# Phase 8 — Hands-Free Reliability

## Goal

Make Parrot usable while walking, running, or driving.

## Work

Test and improve:

- Bluetooth headsets;
- microphone routing;
- speaker/headset TTS;
- audio focus;
- incoming-call interruption;
- app backgrounding;
- screen locking;
- speech-recognition cancellation;
- TTS cancellation;
- lifecycle restart;
- noisy environments.

Add extensive logging around:

- lesson state;
- TTS events;
- recognition events;
- voice commands;
- audio focus.

## Exit criteria

A user can complete several lessons with the phone in a pocket and a Bluetooth headset.

This is the point where Parrot's defining product concept has actually been validated.

---

# Phase 9 — Night Mode

## Goal

Implement passive cyclic listening.

## Work

Add Night Mode state flow:

```text
Select completed lessons
 ↓
Set duration
 ↓
Speak native
 ↓
Speak target
 ↓
Next sentence
 ↓
Cycle lessons
 ↓
Stop when timer expires
```

Night Mode must:

- require no spoken answer;
- produce no score;
- cycle through selected completed lessons;
- continue with screen dimmed/off where Android permits;
- stop after the configured duration.

Implement the `Night mode` voice command.

## Exit criteria

A configured collection of lessons can play continuously for a defined duration without interaction.

---

# Phase 10 — Desktop Mode

## Goal

Add the visual study experience.

## Work

Display:

- native sentence;
- target sentence;
- lesson number;
- sentence position;
- phonetic guidance;
- previous;
- next;
- play pair;
- repeat target;
- return to hands-free mode.

Implement `Display` and `Hands-free` commands.

The current lesson and sentence must be preserved when switching modes.

## Phonetic guidance

Define an extensible interface:

```kotlin
interface PronunciationGuide {
    fun explain(
        sentence: String,
        targetLanguage: String,
        nativeLanguage: String
    ): PronunciationHelp
}
```

Initial implementation can support only one or two languages.

More sophisticated AI-generated/native-language phonetic guidance can be added later.

## Exit criteria

The user can move seamlessly between hands-free and visual study without losing lesson position.

---

# Phase 11 — Language Configuration

## Goal

Remove the hard-coded initial language pair.

## Work

Add configuration for:

```text
Native language
Target language
```

Connect configuration to:

- lesson catalogue;
- TTS locale;
- speech-recognition locale;
- phonetic guidance;
- translation services later.

## Exit criteria

The application architecture can support multiple language pairs without changes to the lesson engine.

---

# Phase 12 — User-Created Lessons

## Goal

Allow users to create their own 10-sentence lessons.

## Workflow

```text
Speak native sentence
 ↓
Speech recognition
 ↓
Review/correct text
 ↓
Translate
 ↓
Review/correct translation
 ↓
Save sentence pair
```

Repeat until 10 sentences exist.

## Translation abstraction

Create:

```kotlin
interface TranslationService {
    suspend fun translate(
        text: String,
        sourceLanguage: String,
        targetLanguage: String
    ): String
}
```

The implementation could later use an AI/API translation service.

Do not couple lesson creation directly to one AI provider.

## Exit criteria

A user can create a complete 10-sentence lesson and subsequently practice it like a built-in lesson.

---

# Phase 13 — Entitlements and Billing

## Goal

Protect premium lesson creation.

## Work

Integrate Google Play Billing.

Define entitlement abstraction:

```kotlin
interface EntitlementService {
    fun canCreateLessons(): Boolean
}
```

Support future:

- one-time purchase;
- subscription.

Keep billing logic isolated from lesson logic.

## Exit criteria

Only entitled users can create new custom lessons.

---

# Phase 14 — Product Hardening

## Goal

Prepare Parrot for external testing.

## Work

Add:

- crash reporting;
- structured application logging;
- accessibility review;
- permission UX;
- offline/error-state handling;
- instrumentation tests;
- Compose UI tests;
- unit tests for lesson engine;
- unit tests for command parser;
- scoring tests;
- database migration tests;
- localization of application UI;
- battery-use review;
- background execution review;
- ktlint;
- detekt;
- CI build;
- unit-test gate.

## Exit criteria

A release build can be distributed safely to external testers.

---

# Phase 15 — Beta

## Goal

Validate Parrot with real usage.

Test particularly:

- walking;
- running;
- car Bluetooth;
- earbuds;
- weak/no network;
- noisy surroundings;
- different accents;
- different Android versions;
- long lessons;
- Night Mode;
- switching between hands-free and Desktop Mode.

Collect feedback around one central question:

> Can the learner actually use Parrot without looking at or touching the phone?

---

# Implementation Milestones

## Milestone A — Talking prototype

Phases `0 → 1 → 2`.

Parrot can display and speak lessons.

## Milestone B — First real Parrot

Phases `3 → 4 → 5`.

Parrot can speak, listen, recognize, and score.

## Milestone C — Hands-Free MVP

Phases `6 → 7 → 8`.

Parrot becomes genuinely usable hands-free.

## Milestone D — Full MVP

Add:

- Night Mode;
- Desktop Mode;
- language configuration.

## Milestone E — Commercial version

Add:

- user-created lessons;
- AI translation;
- billing / entitlement;
- product hardening.

---

# Immediate First Development Target

Do not begin by implementing every requirement.

The first coding target should be extremely small:

1. Create Android project.
2. Create `Lesson` and `Sentence` models.
3. Hard-code one 10-sentence lesson.
4. Display sentence 1.
5. Add Previous / Play / Next buttons.
6. Make Play speak native sentence.
7. Make Play speak target sentence immediately afterwards.
8. Run it on a physical Android phone.

When those eight steps work, Parrot has its first heartbeat.
