# Parrot Text-to-Speech Strategy

## Purpose

Parrot depends heavily on speech quality. The application must pronounce lesson sentences clearly and naturally in both the user's native language and the language being learned.

The initial proof-of-concept audio generated with eSpeak was useful only to validate the basic workflow. Its voice quality is not sufficient for the production application.

This document defines the recommended Text-to-Speech (TTS) strategy for Parrot.

---

## 1. Requirements

The TTS subsystem should provide:

- natural and intelligible voices;
- support for multiple languages and regional accents;
- reliable pronunciation;
- configurable speech rate;
- optional pitch and prosody control;
- offline operation where possible;
- compatibility with Bluetooth headsets and vehicle audio;
- the ability to play speech without requiring screen interaction;
- the ability to cache or pre-generate lesson audio;
- an abstraction layer allowing the speech provider to be replaced later.

For a language-learning application, pronunciation consistency is more important than simply having any TTS engine available.

---

## 2. Recommended Architecture

Parrot should not couple the lesson engine directly to one TTS provider.

Use a small abstraction such as:

```kotlin
interface SpeechEngine {
    suspend fun speak(
        text: String,
        languageTag: String
    )
}
```

Possible implementations:

```text
SpeechEngine
    |
    +-- AndroidSpeechEngine
    +-- AzureSpeechEngine
    +-- GoogleSpeechEngine
    +-- PollySpeechEngine
    +-- CachedAudioSpeechEngine
```

This allows the application to change provider without changing lesson logic.

---

## 3. Android TextToSpeech

Android provides the native `android.speech.tts.TextToSpeech` API.

Official documentation:

https://developer.android.com/reference/android/speech/tts/TextToSpeech

Android TTS is the recommended starting point for the Parrot MVP because it is:

- built into Android;
- simple to integrate from Kotlin;
- capable of working offline when the appropriate voice data is installed;
- compatible with normal Android audio routing;
- inexpensive because no cloud request is required.

The quality of Android TTS depends on the TTS engine and voice installed on the device. Modern Google, Samsung, and other neural voices can sound significantly better than lightweight engines such as eSpeak.

Example:

```kotlin
val tts = TextToSpeech(context) { status ->
    if (status == TextToSpeech.SUCCESS) {
        tts.language = Locale.FRANCE
        tts.setSpeechRate(0.85f)
        tts.speak(
            "Mon tailleur est riche.",
            TextToSpeech.QUEUE_FLUSH,
            null,
            "lesson-1-sentence-1"
        )
    }
}
```

Android TTS can also synthesize speech to a file when needed.

### Recommendation

Use Android TTS as the first implementation and as a fallback provider even if Parrot later adopts premium neural speech.

---

## 4. Pre-generated Lesson Audio

Because Parrot lessons contain predefined sentences, the application does not necessarily need to generate speech every time a sentence is played.

A stronger production model is:

```text
Lesson text
    |
    v
Premium neural TTS
    |
    v
Quality-controlled audio files
    |
    v
Parrot application / cache
```

Example files:

```text
lesson-001/
    sentence-001-en.mp3
    sentence-001-fr.mp3
    sentence-002-en.mp3
    sentence-002-fr.mp3
```

Advantages:

- identical pronunciation on every Android device;
- no TTS delay during lessons;
- reliable use in poor network coverage;
- no runtime cloud TTS charge for repeated playback;
- voices can be reviewed before release;
- exact speech rate and pronunciation can be controlled;
- lesson playback remains available offline after download.

This is particularly attractive for Parrot because lesson content is finite and known in advance.

---

## 5. Google Cloud Text-to-Speech

Google Cloud Text-to-Speech produces natural synthetic speech and supports text and SSML input.

Official documentation:

https://cloud.google.com/text-to-speech/docs

Audio file generation:

https://cloud.google.com/text-to-speech/docs/create-audio

Google Cloud TTS supports configuration such as:

- voice selection;
- language and locale;
- speaking rate;
- pitch;
- volume;
- sample rate;
- SSML.

It can generate audio suitable for formats such as MP3.

### Security note

Cloud credentials must not be embedded directly in the Android APK. If Parrot uses a cloud provider at runtime, requests should normally pass through a controlled backend service or use another secure authorization design.

---

## 6. Microsoft Azure AI Speech

Azure AI Speech is a strong candidate for high-quality multilingual TTS and should be evaluated for Parrot.

Official documentation:

https://learn.microsoft.com/azure/ai-services/speech-service/text-to-speech

Speech SDK documentation:

https://learn.microsoft.com/azure/ai-services/speech-service/speech-sdk

Azure supports neural speech and SSML controls that can be useful for language training, including control over pace and prosody.

Example concept:

```xml
<speak>
    <prosody rate="-15%">
        Mon tailleur est riche.
    </prosody>
</speak>
```

A deliberately slower target-language voice may be useful for beginner lessons.

### Recommendation

Azure should be one of the first premium providers evaluated because multilingual neural speech and SSML are a good fit for Parrot's use case.

---

## 7. Amazon Polly

Amazon Polly is another production-grade cloud TTS option.

Official documentation:

https://docs.aws.amazon.com/polly/

Voice engine documentation:

https://docs.aws.amazon.com/polly/latest/dg/voice-engines-polly.html

Amazon Polly currently provides several engine types, including:

- Standard;
- Neural;
- Long-form;
- Generative.

Its neural and generative engines provide significantly more natural speech than traditional concatenative TTS.

Polly supports output formats including:

- MP3;
- OGG Vorbis;
- PCM.

It also supports multiple languages and regional voice variants.

### Recommendation

Polly is a good candidate if Parrot later uses AWS infrastructure or if a particular Polly voice provides superior pronunciation for one of the supported languages.

---

## 8. Piper and Local Neural TTS

Piper is an offline neural TTS project and may be useful if Parrot later requires fully local speech generation.

Project:

https://github.com/OHF-Voice/piper1-gpl

Potential advantages:

- no network dependency;
- no per-request cloud cost;
- complete local control;
- neural speech quality considerably better than lightweight traditional engines.

Potential disadvantages:

- model files increase application size;
- Android integration is more complex;
- CPU and memory usage is higher;
- voice-model management becomes part of the application;
- licensing must be reviewed carefully before distribution.

### Recommendation

Do not use Piper for the first Parrot version. Re-evaluate it later if offline neural synthesis becomes a hard requirement.

---

## 9. Recommended Provider Strategy

### MVP

Use:

```text
Android TextToSpeech
```

Benefits:

- fastest implementation;
- no backend required;
- no API credentials;
- minimal cost;
- immediate testing on physical Android devices.

### Production lesson content

Preferred direction:

```text
Premium neural TTS
        |
        v
Pre-generated and reviewed lesson audio
        |
        v
Local playback / cache in Parrot
```

Use Android TTS as fallback for:

- dynamically generated text;
- missing audio files;
- newly added content not yet pre-generated;
- accessibility messages;
- application status messages.

---

## 10. Recommended Audio Flow

For each sentence:

```text
Load lesson sentence
        |
        v
Check local audio cache
        |
    +---+---+
    |       |
   Yes      No
    |       |
    v       v
Play file   Use configured TTS provider
    |       |
    +---+---+
        |
        v
Wait for user response
```

This hybrid approach combines high quality with resilience.

---

## 11. Speech Rate

Language learners often benefit from slightly slower speech, especially at beginner level.

Parrot should eventually support configurable speech speed, for example:

```text
Beginner:      0.80x
Intermediate:  0.90x
Normal:        1.00x
```

The exact values should be tested with real users rather than fixed permanently from the beginning.

The native-language sentence may be spoken at normal speed while the target-language sentence may initially be slightly slower.

---

## 12. Voice Selection

Parrot should eventually allow the application or lesson metadata to select:

- language;
- locale;
- regional accent;
- preferred voice;
- speech speed.

Example metadata:

```json
{
  "nativeLanguage": "en-IE",
  "targetLanguage": "fr-FR",
  "targetSpeechRate": 0.85
}
```

Voice IDs should not be hard-coded into core lesson logic because provider-specific voice names can change.

---

## 13. Audio Quality Testing

Every candidate TTS provider should be tested with the same multilingual test set.

The evaluation should include:

- English;
- French;
- German;
- Russian;
- questions;
- numbers;
- names;
- contractions;
- short sentences;
- long sentences;
- punctuation;
- difficult phonemes;
- homographs where relevant.

Evaluation criteria:

1. naturalness;
2. pronunciation correctness;
3. intelligibility;
4. accent quality;
5. consistency;
6. latency;
7. offline capability;
8. cost;
9. licensing;
10. ease of Android integration.

---

## 14. Recommended Initial Decision

For the first Parrot implementation:

```text
Primary TTS:          Android TextToSpeech
Architecture:         SpeechEngine abstraction
Target UI framework:  Jetpack Compose
Language:             Kotlin
Testing:              Physical Android device
Future premium TTS:   Azure / Google / Amazon Polly evaluation
Production lessons:   Prefer pre-generated neural audio where practical
Fallback:             Android TextToSpeech
```

The key architectural principle is:

> Parrot's lesson engine must not depend directly on a specific Text-to-Speech provider.

This keeps the application simple today while allowing voice quality to improve independently later.
