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
- lesson-selection/navigation control.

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
- scores obtained for practiced sentences.

A later version may use these scores to automatically generate revision lessons containing sentences on which the user performs poorly.

## 15. MVP Scope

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
- local progress storage.

The MVP should prioritize reliability of the spoken interaction loop over visual complexity.

## 16. Design Principle

The defining principle of Parrot is:

> A user should be able to complete a language lesson without needing to touch or look at the phone.

The touchscreen interface is important, but voice interaction is the primary operational model during active learning.
