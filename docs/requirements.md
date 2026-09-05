# Parrot Requirements

## 1. Purpose

Parrot is a simple Android language-learning application designed for hands-free sentence practice.

The primary use case is practicing a language while the user is occupied with another activity, such as running or driving, without needing to look at or touch the phone during normal lesson flow.

## 2. Target Platform

- Platform: Android
- Development environment: Android Studio
- Primary implementation language: Kotlin
- The application must support both touchscreen interaction and voice-driven interaction.

## 3. Core Learning Flow

For each sentence, the application shall perform the following sequence:

1. Speak the sentence in the user's native language.
2. Speak the equivalent sentence in the language being learned.
3. Wait for the user to repeat the sentence in the learning language.
4. Capture and recognize the user's spoken response.
5. Compare the recognized response with the expected target sentence.
6. Evaluate the correctness of the response.
7. Assign a score from 1 to 5.
8. Present and/or speak the score to the user.
9. Continue according to the user's navigation command or lesson-flow configuration.

## 4. Scoring

The application shall score each spoken response on a scale from 1 to 5:

| Score | Meaning |
|---|---|
| 1 | Bad / mostly incorrect |
| 2 | Significant errors |
| 3 | Partially correct / understandable |
| 4 | Very good with minor errors |
| 5 | Very good / essentially correct |

The initial scoring implementation may use speech-recognition output and textual similarity. More advanced pronunciation analysis may be added later.

## 5. Lessons

- Each lesson shall contain exactly 10 sentences.
- Each sentence shall contain at least:
  - a sentence in the user's native language;
  - the corresponding sentence in the language being learned.
- Lessons shall have a numeric identifier.
- The user shall be able to move between lessons by touch or by voice.

## 6. Sentence Navigation

The touchscreen interface shall allow the user to:

- move to the next sentence;
- move to the previous sentence;
- replay the current target-language sentence;
- retry the current sentence.

The following voice commands shall be supported:

- `Next`
- `Previous`
- `Repeat`
- `Translation`
- `Again`

Command semantics:

- `Next`: move to the next sentence.
- `Previous`: move to the previous sentence.
- `Repeat`: replay the current sentence in the learning language.
- `Translation`: replay only the current sentence in the user's native language. It shall not replay the target-language sentence or the full native/target sentence pair.
- `Again`: allow the user to attempt the current sentence again.

## 7. Lesson Navigation

The touchscreen interface shall allow the user to select and navigate lessons.

The following voice commands shall be supported:

- `Next lesson`
- `Previous lesson`
- `Lesson ##`

where `##` is a lesson number, for example:

- `Lesson 3`
- `Lesson 12`

Command semantics:

- `Next lesson`: open the next lesson.
- `Previous lesson`: open the previous lesson.
- `Lesson ##`: open the lesson with that number.

## 8. Voice Command Recognition

Voice commands must not be triggered merely because a command word occurs inside a sentence being practiced.

For example:

- `Next` shall be interpreted as a navigation command.
- `I will come next week` shall be treated as a language-practice response, not as a navigation command.

The command parser should therefore match the complete utterance against the supported command grammar rather than searching for command keywords inside arbitrary speech.

## 9. Hands-Free Operation

Hands-free operation is a core product requirement.

During a lesson, the user should be able to perform the normal workflow without touching or looking at the device.

The application should therefore:

- speak lesson content using text-to-speech;
- listen for spoken answers;
- speak or otherwise audibly communicate scores and relevant state changes;
- accept sentence-navigation commands by voice;
- accept lesson-navigation commands by voice;
- minimize any requirement for visual interaction during an active lesson.

Bluetooth headsets and vehicle audio systems should be supported where Android audio APIs allow it.

## 10. Touch User Interface

The visual interface should remain deliberately simple.

At minimum it shall show:

- current lesson number;
- current sentence position within the lesson, for example `4 / 10`;
- native-language sentence;
- target-language sentence;
- most recent score;
- previous-sentence control;
- repeat/replay control;
- next-sentence control;
- lesson-selection/navigation control;
- Night Mode control and timer configuration.

Touch targets should be large and suitable for mobile use.

## 11. Lesson Data

Lesson content should be stored separately from application logic so that new languages and lessons can be added without changing the core application code.

A lesson data structure should support at least:

```json
{
  "lesson": 1,
  "sentences": [
    {
      "native": "Where is the station?",
      "target": "Où est la gare ?"
    }
  ]
}
```

The data model should later be extensible with metadata such as language codes, difficulty, topic, hints, pronunciation data, and statistics.

## 12. Language Configuration

The application shall distinguish between:

- the user's native language;
- the language being learned.

Text-to-speech and speech recognition shall use the appropriate language configuration for each part of the exercise.

## 13. Application State

The lesson engine should be implemented as a deterministic state machine with states equivalent to:

```text
LOAD SENTENCE
      ↓
SPEAK NATIVE
      ↓
SPEAK TARGET
      ↓
LISTEN
      ↓
RECOGNIZE
      ↓
SCORE
      ↓
ANNOUNCE SCORE
      ↓
WAIT / NEXT
```

Navigation commands may interrupt or redirect the current lesson state where appropriate.

## 14. Progress Data

The application should retain enough local progress information to remember:

- current lesson;
- current sentence;
- scores obtained for practiced sentences;
- which lessons have been completed.

A later version may use these scores to automatically generate revision lessons containing sentences on which the user performs poorly.

## 15. Night Mode

The application shall provide a Night Mode for passive listening and reinforcement, for example while the user is going to sleep.

Night Mode shall operate without requiring the user to answer, repeat a sentence, or receive a score.

The user shall be able to select one or more previously completed lessons for Night Mode playback. The application may also provide an option to use all completed lessons.

For each sentence in Night Mode, the application shall:

1. Speak the sentence in the user's native language.
2. Speak the corresponding sentence in the language being learned.
3. Advance automatically to the next sentence.

When the last sentence of a selected lesson is reached, playback shall continue with the next selected lesson. When the last selected lesson is completed, Night Mode shall cycle back to the first selected lesson and continue playback.

Night Mode shall include a configurable playback timer. The user shall be able to select a duration, for example two hours. Playback shall continue cyclically for the selected duration and shall stop automatically when the timer expires.

Night Mode should require no user interaction once playback has started. The screen may be dimmed or turned off while audio playback continues, subject to Android platform restrictions.

The Night Mode playback sequence is therefore conceptually:

```text
SELECT COMPLETED LESSONS
      ↓
START TIMER
      ↓
SPEAK NATIVE
      ↓
SPEAK TARGET
      ↓
NEXT SENTENCE
      ↓
NEXT LESSON
      ↓
END OF SELECTION?
      ↓
CYCLE TO FIRST LESSON
      ↓
CONTINUE UNTIL TIMER EXPIRES
      ↓
STOP
```

## 16. MVP Scope

The first usable version should include:

- Android application built in Android Studio;
- Kotlin implementation;
- one native language and one target language pair;
- multiple 10-sentence lessons;
- Android text-to-speech;
- Android speech recognition;
- 1-to-5 scoring;
- touchscreen sentence navigation;
- touchscreen lesson navigation;
- all defined voice commands;
- audible score feedback;
- local lesson content;
- local progress storage;
- Night Mode with completed-lesson selection, cyclic passive playback, and configurable timer.

The MVP should prioritize reliability of the spoken interaction loop over visual complexity.

## 17. Design Principle

The defining principle of Parrot is:

> A user should be able to complete a language lesson without needing to touch or look at the phone.

The touchscreen interface is important, but voice interaction is the primary operational model during active learning.

## 18. User-Created Lessons (Premium Feature)

Parrot shall allow entitled users to create their own language lessons from sentences that they speak in their native language.

For each sentence in a user-created lesson, the application shall support the following workflow:

1. The user records or dictates a sentence in the configured native language.
2. The application recognizes the spoken sentence and produces its native-language text representation.
3. The user shall be able to review and correct the recognized native-language text before continuing.
4. The application generates a translation of that sentence in the configured target language.
5. The user shall be able to review and, where appropriate, edit the generated target-language translation before saving it.
6. The native-language sentence and the target-language translation are stored as one sentence pair in the user-created lesson.

User-created lessons shall follow the same general lesson structure as built-in lessons and shall contain exactly 10 sentence pairs.

Once created, a user-created lesson shall participate in the normal Parrot learning flow, including speech playback, spoken-response scoring, sentence navigation, the `Repeat` command, the `Translation` command, progress tracking, and Night Mode once the lesson has been completed.

Lesson data should identify whether a lesson is built into the application or was created by the user.

### Premium entitlement

The ability to create user-defined lessons shall be a paid feature.

It shall be available only to users who have either:

- purchased the application through a supported one-time purchase model; or
- have an active Parrot subscription.

Users without one of these paid entitlements shall not be able to create new user-defined lessons.

The application shall validate the user's entitlement before enabling the lesson-creation workflow.

The policy governing continued access to previously created lessons after a subscription expires is intentionally left unspecified and shall be defined separately as part of the product and billing policy.

## 19. Desktop Mode and Phonetic Guidance

Parrot shall provide a visual **Desktop Mode** intended for focused study when the user can look at and interact with the screen.

Desktop Mode is particularly important for target languages whose normal writing system is unfamiliar to the learner, including languages using non-Latin scripts such as Chinese, Japanese, Korean, Russian, Arabic, and others.

For the current sentence, Desktop Mode shall display at least:

- the sentence in the user's native language;
- the sentence in the target language in its normal writing system;
- simple learner-oriented phonetic guidance for the target sentence;
- the current lesson and sentence position;
- a minimal set of large navigation controls.

The phonetic guidance should, where practical, explain unfamiliar target-language sounds by referring to words or sound fragments familiar from the user's native language. The objective is to provide an immediately understandable pronunciation bridge rather than require the learner to understand formal phonetic notation.

Native-language sound comparisons are approximations and shall not be presented as exact equivalents when the target-language sound differs materially. Where useful, standard romanization or transliteration systems may supplement the simple guidance, for example Pinyin for Mandarin, Hepburn romanization for Japanese, Revised Romanization for Korean, or an appropriate transliteration for Cyrillic-script languages.

For each sentence, Desktop Mode shall allow the user to play the native-language sentence followed by the target-language sentence so that the written text, phonetic guidance, and reference pronunciation can be studied together.

The initial Desktop Mode navigation controls should remain deliberately simple and include at least:

- previous sentence;
- replay/play sentence pair;
- repeat target-language sentence;
- next sentence;
- return to the normal hands-free lesson mode.

### Voice mode commands

The voice command:

- `Display`

shall switch the application from the normal hands-free lesson experience into Desktop Mode while preserving the current lesson and sentence.

The voice command:

- `Hands-free`

shall leave Desktop Mode and return to the normal hands-free lesson mode at the same lesson and sentence.

As with all Parrot voice commands, `Display` and `Hands-free` shall be interpreted as commands only when the complete recognized utterance matches the command grammar, rather than when those words merely occur inside a sentence being practiced.

Desktop Mode shall not replace the normal hands-free learning workflow. It is a complementary study mode for cases where visual text, script recognition, and pronunciation assistance are useful.

## 20. Night Mode Voice Command

The voice command:

- `Night mode`

shall switch the application into Night Mode.

If a valid Night Mode configuration already exists, including the selected completed lessons and playback duration, the application shall use that configuration. If required Night Mode settings have not yet been configured, the application shall request or present the necessary configuration before playback begins.

As with all Parrot voice commands, `Night mode` shall be interpreted as a command only when the complete recognized utterance matches the command grammar, rather than when those words merely occur inside a sentence being practiced.
