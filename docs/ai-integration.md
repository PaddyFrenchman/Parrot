# AI Integration

## Purpose

Parrot will use AI capabilities to support premium user-created lessons, initially for translating user-provided sentences from the user's native language into the target language.

The first implementation is expected to use the OpenAI API, but the application architecture shall remain provider-neutral so that another translation provider can be introduced later without changing the Parrot lesson domain model.

## User-Created Lesson Translation Flow

For each sentence created by the user, Parrot should follow this flow:

1. The user records a sentence in the native language.
2. Parrot converts the speech to text.
3. The user may review and correct the transcription.
4. Parrot sends the confirmed source text, source language, target language, and relevant learning context to the Parrot backend.
5. The Parrot backend requests an AI-generated translation from the configured translation provider.
6. The generated translation is returned to the Android application.
7. The user may review and edit the translation before accepting it.
8. The approved source/target pair is saved as part of the user-created lesson.
9. Audio for the lesson may then be generated and cached separately for playback.

## Architectural Principle

The Android application shall not depend directly on OpenAI-specific concepts.

The backend should expose a provider-neutral translation abstraction, conceptually similar to:

```go
type TranslationProvider interface {
    Translate(
        ctx context.Context,
        source string,
        sourceLanguage string,
        targetLanguage string,
        level string,
    ) (Translation, error)
}
```

Possible implementations may include:

```text
TranslationProvider
        |
        +-- OpenAIProvider     <- initial implementation
        +-- DeepLProvider      <- possible future implementation
        +-- GoogleProvider     <- possible future implementation
```

This allows Parrot to replace or add providers without modifying the lesson model or Android user experience.

## OpenAI Integration

The initial AI translation implementation is expected to use the OpenAI API through the Parrot backend.

The Android application shall not call the OpenAI API directly.

Conceptual architecture:

```text
Android Parrot
      |
      | POST /translations
      v
Parrot backend
      |
      | OpenAI API
      v
AI translation model
      |
      v
Translation
      |
      v
Review -> Save -> Generate/cache audio
```

The exact OpenAI model should remain configurable so that Parrot can adopt a more suitable or cost-effective model later without changing application logic.

## Pedagogical Translation

Parrot should not treat AI translation as a purely literal translation service.

The backend may provide learning context such as:

- source language;
- target language;
- learner level, for example A1, A2, B1;
- preference for natural everyday vocabulary;
- preference for preserving meaning rather than performing word-for-word translation.

A conceptual request could be:

```text
Translate this French sentence into Russian.

The translation is for a language learner at A2 level.
Prefer natural everyday vocabulary.
Preserve the meaning rather than translating word-for-word.
Return one primary translation.
```

Where supported, the AI response should use structured output rather than free-form prose.

Example:

```json
{
  "translation": "...",
  "literalTranslation": "...",
  "difficulty": "A2",
  "notes": "...",
  "alternatives": []
}
```

The initial implementation may only require the primary `translation` field. Additional fields can be introduced later for richer learning features.

## Security

OpenAI or other third-party API credentials shall never be embedded in the Android application.

All external AI requests shall be made through the Parrot backend.

This protects provider credentials from extraction from the APK and gives Parrot centralized control over:

- authentication;
- authorization;
- usage limits;
- billing controls;
- provider selection;
- model selection;
- logging and observability.

## Premium Entitlement

AI-assisted lesson translation is part of the premium user-created lesson functionality.

The backend shall validate the user's entitlement before invoking a paid AI provider.

Users eligible for the feature may include:

- users who purchased the application under the applicable paid model;
- users with an active subscription.

The exact commercial policy may evolve, but entitlement enforcement should occur on the backend rather than relying only on Android client-side checks.

## Design Recommendation

Parrot should treat AI translation as an external capability behind a stable internal interface.

OpenAI is the preferred initial provider, but OpenAI-specific API details, model names, prompts, and credentials should remain isolated inside the backend provider implementation.

This keeps the product flexible while allowing Parrot to benefit immediately from AI-assisted, context-aware, pedagogically appropriate translations.
