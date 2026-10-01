# Multilingual lesson audio generation

The fifty existing lesson files retain their names and their ten numbered sentence groups.
Each group contains `[IT]`, `[FR]`, `[SP]`, and `[ENG]` lines. Markers prefix the sentence,
not the filename, because all four languages share the same Markdown file.

## Manual setup

Follow [Kokoro Linux installation](kokoro-linux-installation.md) to run the local server.
The client scripts use POSIX `sh`, `curl`, and `jq`; they do not install or start anything.
The upstream Kokoro server uses Python internally, but these clients contain no Python.

```sh
sudo apt install curl jq
```

Default voice selection:

| Marker | Language | Kokoro voice |
| --- | --- | --- |
| `[IT]` | Italian | `if_sara` |
| `[FR]` | French | `ff_siwis` |
| `[SP]` | Spanish | `ef_dora` |
| `[ENG]` | British English | `bf_emma` |

Delivery speed defaults to `0.9`. These are built-in voices, not a clone of ChatGPT's voice.
Listen to samples before distributing the audio; naturalness and pronunciation vary.
Official voice list: https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md
Server: https://github.com/remsky/Kokoro-FastAPI

## Generate all lessons

From the repository root, validate the full plan first:

```sh
sh scripts/generate-lesson-audio.sh --dry-run
```

Then, with your local server running:

```sh
sh scripts/generate-lesson-audio.sh
```

This generates 2,000 WAV files: 50 lessons × 10 sentences × 4 languages.
The folder layout is `audio/lesson-NN/LANGUAGE/`. For example:

| File | Meaning |
| --- | --- |
| `audio/lesson-01/IT/lesson-01-01-IT.wav` | Lesson 01, sentence 01, Italian |
| `audio/lesson-01/FR/lesson-01-01-FR.wav` | Same sentence, French |
| `audio/lesson-01/SP/lesson-01-01-SP.wav` | Same sentence, Spanish |
| `audio/lesson-01/ENG/lesson-01-01-ENG.wav` | Same sentence, English |

Every language folder contains sentences 01 through 10.
`--dry-run` creates directories and validates inputs, but makes no server requests.
All 50 lessons and destinations are checked before generation. Existing destinations are
refused, including symlinks. If interrupted, completed WAVs remain; move them out of the
destination or choose a fresh `--output-dir` before rerunning the full batch.
Requests run sequentially. A server or validation error stops generation with a nonzero status;
completion is reported only when all files succeed. Generated audio is not committed by these scripts.

Custom destination, server, or delivery speed:

```sh
sh scripts/generate-lesson-audio.sh --output-dir /home/your-user/parrot-audio --speed 0.9
sh scripts/generate-lesson-audio.sh --url http://127.0.0.1:8880
```

## Generate one lesson or sentence

```sh
mkdir -p audio/lesson-01/SP
sh scripts/kokoro-tts.sh --lesson lessons/lesson-01.md --lang SP --output-dir audio/lesson-01/SP
sh scripts/kokoro-tts.sh --text '[FR] Bonjour.' --output bonjour.wav
sh scripts/kokoro-tts.sh --text '[SP] Buenos días.' --output buenos-dias.wav
sh scripts/kokoro-tts.sh --file sentence.txt --lang it --output sentence.wav
sh scripts/kokoro-tts.sh --text '[ENG] Thank you.' --lang en-us --voice af_heart --output thanks.wav
```

Without a filter, `--lesson` generates all forty WAVs into its supplied directory.
For a plain text file, use one language and optionally one leading marker. Use `--lesson`
for tagged Markdown. Tags are stripped from speech input; headings are never spoken.
Conflicting tags, incompatible voice overrides, malformed lessons, and empty input are rejected.

Validation performed during development: shell syntax, full 2,000-file dry-run,
language routing and stripped speech text against a mocked HTTP server, and failure checks.
Real Kokoro audio quality has not been tested, and nothing has been installed on your laptop.
