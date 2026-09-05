# Google Cloud Text-to-Speech for Parrot

_Last reviewed: 5 September 2026_

## Why it is relevant

Google Cloud Text-to-Speech is a potentially good fit for Parrot because lesson content is short and highly reusable.

The key architectural idea is:

> **Generate each sentence's audio once, cache it locally, and replay it as many times as needed.**

Parrot should avoid synthesizing the same sentence every time it is played. A sentence can be sent to Google Cloud TTS once, stored as an audio file, and then reused for normal lessons, `Repeat`, `Translation`, and Night Mode playback without incurring another TTS request for the same cached audio.

This can substantially reduce latency, network dependency, and operating cost.

## Google Cloud TTS pricing snapshot

Google Cloud requires billing to be enabled for Text-to-Speech. Usage within the applicable free monthly quota is not charged, but usage beyond the quota is billed.

As of 5 September 2026, Google's published pricing includes approximately:

| Voice type | Free usage per month | Price after free usage |
|---|---:|---:|
| Standard | 4 million characters | US$4 / million characters |
| WaveNet | 4 million characters | US$4 / million characters |
| Neural2 | 1 million characters | US$16 / million characters |
| Chirp 3 HD | 1 million characters | US$30 / million characters |
| Gemini TTS | No free quota | Token-based pricing |

Pricing can change, so the official Google Cloud pricing page should be checked before production deployment.

Official pricing reference:

- https://cloud.google.com/text-to-speech/pricing

## Implication for Parrot

For Parrot's workload, the free quota may be sufficient for development and potentially for a significant amount of production usage, particularly if audio is generated once and cached.

A practical design would be:

1. Store the lesson text as the canonical source.
2. Generate target-language and native-language audio on first use or during lesson preparation.
3. Cache the generated audio using a deterministic key derived from language, voice, synthesis settings, and text.
4. Reuse the cached audio for all subsequent playback.
5. Regenerate only when the text, selected voice, or synthesis parameters change.

This means that repeated lesson practice and Night Mode playback need not translate into repeated cloud TTS charges.

## Candidate voice strategy

For an initial implementation, WaveNet provides an attractive balance between voice quality and cost because of its relatively large free monthly quota. Neural2 may be worth evaluating where noticeably better voice quality improves the learning experience.

Parrot should compare Google Cloud TTS with Android's built-in TTS and other cloud providers on:

- voice naturalness;
- pronunciation quality across target languages;
- latency;
- offline behaviour;
- caching strategy;
- API complexity;
- operating cost.
