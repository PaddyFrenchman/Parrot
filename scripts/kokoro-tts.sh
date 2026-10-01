#!/bin/sh
# Kokoro shell client: no Python code or interpreter needed on the host.
# Requires curl, jq, and a running local Kokoro-FastAPI server.
set -eu
usage() {
cat <<'HELP'
Usage:
  sh scripts/kokoro-tts.sh --text "Buongiorno." --lang it --output hello.wav
  sh scripts/kokoro-tts.sh --file lesson.txt --lang fr --output lesson.wav

Options:
  --text TEXT       Sentence or quoted text (exclusive with --file)
  --file PATH       UTF-8 text file; all text becomes one WAV
  --lang fr|it      Language (default: it)
  --voice NAME      Override voice, matching the selected language
  --speed NUMBER    0.25 to 4.0 (default: 0.9)
  --output PATH     Required WAV destination; existing files are refused
  --url URL         Server base URL (default: http://127.0.0.1:8880)
  --help            Show this help

Manual setup (you run these; this script never installs or starts anything):
  sudo apt install curl jq
  docker run --rm -p 127.0.0.1:8880:8880 ghcr.io/remsky/kokoro-fastapi-cpu:latest

Docker must already be installed. First image download requires internet.
The upstream server contains Python internally; this client is pure POSIX sh.
For reproducibility, use a release tag or image digest instead of latest.
Server documentation: https://github.com/remsky/Kokoro-FastAPI
HELP
}
fail() { printf '%s\n' "Error: $*" >&2; exit 1; }
language=it
voice=
speed=0.9
output=
url=${KOKORO_URL:-http://127.0.0.1:8880}
mode=
text=
input_file=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --text|--file|--lang|--voice|--speed|--output|--url)
      [ "$#" -ge 2 ] || fail "Missing value for $1"
      case "$1" in
        --text) [ -z "$mode" ] || fail "Supply exactly one --text or --file"; mode=text; text=$2 ;;
        --file) [ -z "$mode" ] || fail "Supply exactly one --text or --file"; mode=file; input_file=$2 ;;
        --lang) language=$2 ;;
        --voice) voice=$2 ;;
        --speed) speed=$2 ;;
        --output) output=$2 ;;
        --url) url=$2 ;;
      esac
      shift 2 ;;
    *) fail "Unknown argument: $1" ;;
  esac
done
[ -n "$mode" ] || fail "Supply --text or --file"
[ -n "$output" ] || fail "Supply --output"
case "$output" in /*|./*|../*) ;; *) output=./$output ;; esac
case "$output" in *.wav) ;; *) fail "Output must end with .wav" ;; esac
[ ! -e "$output" ] && [ ! -L "$output" ] || fail "Output already exists: $output"
for tool in curl jq mktemp; do
  command -v "$tool" >/dev/null 2>&1 || fail "Missing dependency: $tool"
done
case "$language" in
  fr) prefix=f; [ -n "$voice" ] || voice=ff_siwis ;;
  it) prefix=i; [ -n "$voice" ] || voice=if_sara ;;
  *) fail "Supported languages: fr, it" ;;
esac
case "$voice" in "$prefix"*) ;; *) fail "Voice must match language $language" ;; esac
jq -en --arg value "$speed" '$value | tonumber | . >= 0.25 and . <= 4' >/dev/null 2>&1 ||
  fail "Speed must be a number between 0.25 and 4"
case "$url" in http://*|https://*) ;; *) fail "URL must use HTTP or HTTPS" ;; esac
directory=$(dirname "$output")
[ -d "$directory" ] || fail "Output directory does not exist: $directory"
work=$(mktemp -d "$directory/.kokoro-tts.XXXXXX")
trap 'rm -rf "$work"' 0
trap 'exit 130' INT
trap 'exit 143' TERM
if [ "$mode" = file ]; then
  [ -f "$input_file" ] && [ -r "$input_file" ] || fail "Unreadable input file: $input_file"
  cat -- "$input_file" > "$work/input.txt"
else
  printf '%s' "$text" > "$work/input.txt"
fi
jq -en --rawfile input "$work/input.txt" '$input | test("\\S")' >/dev/null ||
  fail "Input is empty or whitespace only"
jq -n --rawfile input "$work/input.txt" --arg voice "$voice" --arg speed "$speed" \
  '{model:"kokoro", input:$input, voice:$voice, speed:($speed|tonumber), response_format:"wav", stream:false}' > "$work/request.json"
status=$(curl --silent --show-error --connect-timeout 10 --max-time 600 \
  --header 'Content-Type: application/json' --data-binary "@$work/request.json" \
  --output "$work/audio.wav" --write-out '%{http_code}' "${url%/}/v1/audio/speech") ||
  fail "Cannot reach Kokoro or generation failed"
case "$status" in 2??) ;; *)
  printf 'Kokoro returned HTTP %s\n' "$status" >&2
  head -c 2000 "$work/audio.wav" >&2
  printf '\n' >&2
  exit 1 ;;
esac
[ -s "$work/audio.wav" ] || fail "Server returned empty audio"
[ "$(dd if="$work/audio.wav" bs=1 count=4 2>/dev/null)" = RIFF ] &&
[ "$(dd if="$work/audio.wav" bs=1 skip=8 count=4 2>/dev/null)" = WAVE ] ||
  fail "Server response is not a RIFF WAV file"
# Atomic creation without overwriting an existing destination.
ln "$work/audio.wav" "$output" || fail "Could not create output; it may already exist"
printf 'Created %s\n' "$output"
