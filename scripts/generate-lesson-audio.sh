#!/bin/sh
# Generate 50 lessons x 10 sentences x 4 languages with the Kokoro shell client.
set -eu
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_dir=$(dirname "$script_dir")
lessons_dir=$repo_dir/lessons
output_dir=$repo_dir/audio
speed=0.9
url=${KOKORO_URL:-http://127.0.0.1:8880}
dry_run=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --help|-h)
      cat <<'HELP'
Usage: sh scripts/generate-lesson-audio.sh [options]
  --lessons-dir PATH  Lesson directory (default: repository lessons/)
  --output-dir PATH   Audio root (default: repository audio/)
  --speed NUMBER      Kokoro speed (default 0.9)
  --url URL           Kokoro server (default KOKORO_URL or localhost:8880)
  --dry-run           Validate all inputs and print plans; no audio requests

Creates audio/lesson-01/IT/, FR/, SP/, ENG/, through lesson-50/.
Each language folder contains ten WAVs, named lesson-01-01-IT.wav, etc.
Existing target files cause a preflight failure before any audio generation.
The script never installs dependencies or starts the server.
HELP
      exit 0 ;;
    --dry-run) dry_run=1; shift ;;
    --lessons-dir|--output-dir|--speed|--url)
      [ "$#" -ge 2 ] || fail "Missing value for $1"
      case "$1" in
        --lessons-dir) lessons_dir=$2 ;; --output-dir) output_dir=$2 ;;
        --speed) speed=$2 ;; --url) url=$2 ;;
      esac
      shift 2 ;;
    *) fail "Unknown argument: $1" ;;
  esac
done
[ -d "$lessons_dir" ] || fail "Lesson directory does not exist: $lessons_dir"
case "$output_dir" in /*|./*|../*) ;; *) output_dir=./$output_dir ;; esac
[ -f "$script_dir/kokoro-tts.sh" ] || fail "Missing kokoro-tts.sh"
# Preflight all 200 batches before generating the first WAV.
n=1
while [ "$n" -le 50 ]; do
  lesson=$(printf 'lesson-%02d' "$n")
  [ -r "$lessons_dir/$lesson.md" ] || fail "Missing lesson: $lesson.md"
  for lang in IT FR SP ENG; do
    mkdir -p -- "$output_dir/$lesson/$lang"
    if [ "$dry_run" = 1 ]; then
      sh "$script_dir/kokoro-tts.sh" --lesson "$lessons_dir/$lesson.md" \
        --lang "$lang" --output-dir "$output_dir/$lesson/$lang" --speed "$speed" --url "$url" --dry-run
    else
      sh "$script_dir/kokoro-tts.sh" --lesson "$lessons_dir/$lesson.md" \
        --lang "$lang" --output-dir "$output_dir/$lesson/$lang" --speed "$speed" --url "$url" --dry-run >/dev/null
    fi
  done
  n=$((n + 1))
done
if [ "$dry_run" = 1 ]; then
  printf 'Validated plan: 50 lessons, 200 language folders, 2000 WAV files. No audio generated.\n'
  exit 0
fi
n=1
while [ "$n" -le 50 ]; do
  lesson=$(printf 'lesson-%02d' "$n")
  printf 'Generating %s\n' "$lesson"
  for lang in IT FR SP ENG; do
    sh "$script_dir/kokoro-tts.sh" --lesson "$lessons_dir/$lesson.md" \
      --lang "$lang" --output-dir "$output_dir/$lesson/$lang" --speed "$speed" --url "$url"
  done
  n=$((n + 1))
done
printf 'Completed: 2000 WAV files in %s\n' "$output_dir"
