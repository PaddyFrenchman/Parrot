#!/bin/sh
# Pure POSIX shell client for a user-managed Kokoro-FastAPI server.
set -eu
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
usage() {
cat <<'HELP'
Usage:
  sh scripts/kokoro-tts.sh --text '[SP] Buenos días.' --output hello.wav
  sh scripts/kokoro-tts.sh --file sentence.txt --lang fr --output hello.wav
  sh scripts/kokoro-tts.sh --lesson lessons/lesson-01.md --output-dir audio

--text TEXT        One sentence; leading [IT], [FR], [SP], [ENG] auto-selects language
--file PATH        UTF-8 plain text, optionally one leading language marker
--lesson PATH      Tagged lesson Markdown; one WAV per sentence and language
--output PATH      Single WAV output (existing destinations are refused)
--output-dir PATH  Existing directory for lesson WAVs
--lang CODE        it, fr, sp/es, eng/en, en-gb, en-us (default it for untagged text)
                   With --lesson, filters to this language
--voice NAME       Override voice; must match selected language/accent
--speed NUMBER     0.25 to 4.0 (default 0.9, measured delivery)
--url URL          Server URL (default KOKORO_URL or http://127.0.0.1:8880)
--dry-run          Validate and print planned filenames/voices without generating
--help             Show help

Defaults: IT=if_sara, FR=ff_siwis, SP=ef_dora, ENG=bf_emma (British English).
No installation, server startup, Python client, or paid service is used.
Dependencies: curl, jq, standard Linux shell utilities; running Kokoro-FastAPI.
HELP
}
normalize() {
  case "$1" in
    it|IT) printf it ;; fr|FR) printf fr ;; sp|SP|es|ES) printf es ;;
    eng|ENG|en|EN|en-gb) printf en-gb ;; en-us) printf en-us ;;
    *) fail "Unsupported language: $1 (use IT, FR, SP, ENG)" ;;
  esac
}
select_voice() {
  case "$language" in
    it) prefix=i; default_voice=if_sara ;;
    fr) prefix=f; default_voice=ff_siwis ;;
    es) prefix=e; default_voice=ef_dora ;;
    en-gb) prefix=b; default_voice=bf_emma ;;
    en-us) prefix=a; default_voice=af_heart ;;
  esac
  selected_voice=${voice:-$default_voice}
  case "$selected_voice" in "${prefix}f_"*|"${prefix}m_"*) ;; *) fail "Voice $selected_voice does not match $language" ;; esac
}
mode=; text=; input_file=; language=; voice=; speed=0.9; output=; output_dir=; dry_run=0
url=${KOKORO_URL:-http://127.0.0.1:8880}
while [ "$#" -gt 0 ]; do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --dry-run) dry_run=1; shift ;;
    --text|--file|--lesson|--lang|--voice|--speed|--output|--output-dir|--url)
      [ "$#" -ge 2 ] || fail "Missing value for $1"
      case "$1" in
        --text|--file|--lesson)
          [ -z "$mode" ] || fail "Choose exactly one of --text, --file, --lesson"
          case "$1" in --text) mode=text; text=$2 ;; --file) mode=file; input_file=$2 ;; --lesson) mode=lesson; input_file=$2 ;; esac ;;
        --lang) language=$(normalize "$2") ;;
        --voice) voice=$2 ;;
        --speed) speed=$2 ;;
        --output) output=$2 ;;
        --output-dir) output_dir=$2 ;;
        --url) url=$2 ;;
      esac
      shift 2 ;;
    *) fail "Unknown argument: $1" ;;
  esac
done
[ -n "$mode" ] || fail "Supply --text, --file, or --lesson"
for tool in jq mktemp awk; do command -v "$tool" >/dev/null 2>&1 || fail "Missing dependency: $tool"; done
jq -en --arg value "$speed" '$value|tonumber|. >= 0.25 and . <= 4' >/dev/null 2>&1 || fail "Speed must be between 0.25 and 4"
case "$url" in http://*|https://*) ;; *) fail "URL must use HTTP or HTTPS" ;; esac
if [ "$mode" = lesson ]; then
  [ -z "$output" ] || fail "Use --output-dir with --lesson"
  [ -n "$output_dir" ] && [ -d "$output_dir" ] || fail "Supply an existing --output-dir"
  case "$output_dir" in /*|./*|../*) ;; *) output_dir=./$output_dir ;; esac
  directory=$output_dir
else
  [ -z "$output_dir" ] || fail "--output-dir requires --lesson"
  [ -n "$output" ] || fail "Supply --output"
  case "$output" in /*|./*|../*) ;; *) output=./$output ;; esac
  case "$output" in *.wav) ;; *) fail "Output must end with .wav" ;; esac
  [ ! -e "$output" ] && [ ! -L "$output" ] || fail "Output exists: $output"
  directory=$(dirname "$output")
  [ -d "$directory" ] || fail "Output directory does not exist"
fi
work=$(mktemp -d "$directory/.kokoro-tts.XXXXXX")
trap 'rm -rf "$work"' 0
trap 'exit 130' INT
trap 'exit 143' TERM
generate() {
  select_voice
  [ ! -e "$destination" ] && [ ! -L "$destination" ] || fail "Output exists: $destination"
  if [ "$dry_run" = 1 ]; then printf '%s [%s] %s\n' "$destination" "$language" "$selected_voice"; return; fi
  command -v curl >/dev/null 2>&1 || fail "Missing dependency: curl"
  jq -n --rawfile input "$work/input.txt" --arg voice "$selected_voice" --arg speed "$speed" \
    '{model:"kokoro",input:$input,voice:$voice,speed:($speed|tonumber),response_format:"wav",stream:false}' > "$work/request.json"
  status=$(curl --silent --show-error --connect-timeout 10 --max-time 600 \
    --header 'Content-Type: application/json' --data-binary "@$work/request.json" \
    --output "$work/audio.wav" --write-out '%{http_code}' "${url%/}/v1/audio/speech") || fail "Cannot reach Kokoro or generation failed"
  case "$status" in 2??) ;; *) printf 'Kokoro returned HTTP %s\n' "$status" >&2; head -c 2000 "$work/audio.wav" >&2; exit 1 ;; esac
  [ "$(dd if="$work/audio.wav" bs=1 count=4 2>/dev/null)" = RIFF ] && \
    [ "$(dd if="$work/audio.wav" bs=1 skip=8 count=4 2>/dev/null)" = WAVE ] || fail "Server response is not a RIFF WAV"
  ln "$work/audio.wav" "$destination" || fail "Cannot create $destination"
  rm -f "$work/audio.wav"
  printf 'Created %s\n' "$destination"
}
if [ "$mode" = lesson ]; then
  [ -f "$input_file" ] && [ -r "$input_file" ] || fail "Unreadable lesson: $input_file"
  # Validate the entire lesson before any request. Enforce 01..10 and four markers each.
  awk '
    function error(s) { print "Invalid lesson: " s > "/dev/stderr"; bad=1; exit 1 }
    function complete() { if (n && count != 4) error("missing language in sentence " n) }
    /^## / {
      complete(); if ($0 !~ /^## (0[1-9]|10)$/) error("invalid sentence heading")
      n++; if (substr($0,4)+0 != n) error("sentence numbers must be 01..10")
      count=0; delete seen; next
    }
    /^\[/ {
      if ($0 !~ /^\[(IT|FR|SP|ENG)\] /) error("unsupported language marker")
      if (!n) error("sentence before heading")
      tag=$0; sub(/\].*$/, "", tag); sub(/^\[/,"",tag)
      sentence=$0; sub(/^\[[A-Z]+\] /,"",sentence)
      if (sentence !~ /[^[:space:]]/ || sentence ~ /\t/) error("empty sentence or tab")
      if (seen[tag]++) error("duplicate " tag " in sentence " n)
      count++; printf "%02d\t%s\t%s\n",n,tag,sentence
    }
    END { if (!bad) { complete(); if (n != 10) error("expected ten sentences") } }
  ' "$input_file" > "$work/rows.tsv" || fail "Lesson validation failed"
  stem=$(basename "$input_file" .md)
  case "$stem" in lesson-[0-9][0-9]) ;; *) fail "Lesson filename must be lesson-NN.md" ;; esac
  filter=$language
  # Preflight destinations and voice overrides for all selected rows.
  tab=$(printf '\t')
  while IFS="$tab" read -r number tag sentence; do
    language=$(normalize "$tag")
    [ "$tag" != ENG ] || [ "$filter" != en-us ] || language=en-us
    [ -z "$filter" ] || [ "$filter" = "$language" ] || continue
    select_voice
    destination=$output_dir/$stem-$number-$tag.wav
    [ ! -e "$destination" ] && [ ! -L "$destination" ] || fail "Output exists: $destination"
  done < "$work/rows.tsv"
  while IFS="$tab" read -r number tag sentence; do
    language=$(normalize "$tag")
    [ "$tag" != ENG ] || [ "$filter" != en-us ] || language=en-us
    [ -z "$filter" ] || [ "$filter" = "$language" ] || continue
    printf '%s' "$sentence" > "$work/input.txt"
    destination=$output_dir/$stem-$number-$tag.wav
    generate
  done < "$work/rows.tsv"
else
  if [ "$mode" = file ]; then
    [ -f "$input_file" ] && [ -r "$input_file" ] || fail "Unreadable file: $input_file"
    cat -- "$input_file" > "$work/raw.txt"
  else printf '%s' "$text" > "$work/raw.txt"; fi
  # Only a single leading marker is allowed; multilingual files need --lesson.
  detected=$(awk 'NR==1 && /^\[/ { s=$0; sub(/\].*$/,"",s); sub(/^\[/,"",s); print s }' "$work/raw.txt")
  if [ -n "$detected" ]; then
    detected=$(normalize "$detected")
    [ -z "$language" ] || [ "$language" = "$detected" ] || { [ "$detected" = en-gb ] && [ "$language" = en-us ]; } || fail "Marker conflicts with --lang"
    language=${language:-$detected}
    sed '1s/^\[[A-Z][A-Z]*\] //' "$work/raw.txt" > "$work/input.txt"
  else cp "$work/raw.txt" "$work/input.txt"; fi
  language=${language:-it}
  if awk '/^\[/ { found=1 } END { exit !found }' "$work/input.txt"; then fail "Use --lesson for tagged multilingual input"; fi
  jq -en --rawfile input "$work/input.txt" '$input|test("\\S")' >/dev/null || fail "Input is empty"
  destination=$output
  generate
fi
