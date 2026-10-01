# Kokoro on Linux Mint: installation and audio generation

Prepared 1 October 2026. For an Ubuntu-based Linux Mint laptop, using CPU inference.

Kokoro generates speech locally without a subscription or per-request API charges. Internet access is needed to install dependencies and download the model and selected voices initially. This guide uses Python directly; a web server is unnecessary for generating lesson files.

## Official download links

- Python package and installation information: https://pypi.org/project/kokoro/
- Source code and usage documentation: https://github.com/hexgrad/kokoro
- Model and downloadable files: https://huggingface.co/hexgrad/Kokoro-82M
- Voice catalogue: https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md
- CPU PyTorch packages: https://download.pytorch.org/whl/cpu

Use the official links above. Installation through pip downloads the Python package; the first synthesis run fetches model files and the selected voices automatically.

## 1. Install Linux dependencies

Open a terminal and run:

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip espeak-ng libsndfile1 ffmpeg
python3 --version
```

Python 3.10 or 3.12 is a sensible starting point on recent Mint releases. If pip reports an unsupported Python version, check the package's current requirements before changing your system Python.

## 2. Create an isolated environment

```bash
mkdir -p ~/kokoro-tts
cd ~/kokoro-tts
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install torch --index-url https://download.pytorch.org/whl/cpu
python -m pip install kokoro soundfile
python -m pip check
```

A dedicated GPU is not required. Keep several gigabytes of disk space available for the environment, dependencies and cached model. Download size and generation speed depend on package versions and your laptop.

## 3. Generate French and Italian test recordings

Run the following complete command from `~/kokoro-tts`, with the environment active. It creates a reusable script:

```bash
cat > generate_audio.py <<'PY'
from pathlib import Path
import numpy as np
import soundfile as sf
from kokoro import KPipeline

output = Path("audio")
output.mkdir(exist_ok=True)

examples = [
    ("fr", "f", "ff_siwis", "Bonjour. Merci beaucoup. Au revoir."),
    ("it", "i", "if_sara", "Buongiorno. Grazie mille. Arrivederci."),
]

for name, language, voice, text in examples:
    pipeline = KPipeline(lang_code=language, device="cpu")
    chunks = []
    for _, _, audio in pipeline(text, voice=voice, speed=0.9):
        if audio is not None:
            if hasattr(audio, "detach"):
                audio = audio.detach().cpu().numpy()
            chunks.append(np.asarray(audio))
    if not chunks:
        raise RuntimeError(f"No audio generated for {name}")
    path = output / f"test_{name}.wav"
    sf.write(path, np.concatenate(chunks), 24000, subtype="PCM_16")
    print(f"Created {path}")
PY
python generate_audio.py
```

The first run can take longer because it downloads the model and voices. Expected output files:

- `~/kokoro-tts/audio/test_fr.wav`
- `~/kokoro-tts/audio/test_it.wav`

Play them:

```bash
ffplay -nodisp -autoexit audio/test_fr.wav
ffplay -nodisp -autoexit audio/test_it.wav
```

## 4. Select voices

| Language | Pipeline code | Voice |
| --- | --- | --- |
| French | `f` | `ff_siwis` |
| Italian, female | `i` | `if_sara` |
| Italian, male | `i` | `im_nicola` |

Match the pipeline language to the voice. Adjust `speed=0.9` to `1.0` for normal speed. Review the pronunciation before using recordings as teaching material. The official voice documentation notes that very short utterances can be less reliable; test individual greetings carefully.

## 5. Use it again later

In a new terminal:

```bash
cd ~/kokoro-tts
source .venv/bin/activate
python generate_audio.py
```

After the necessary files have been cached, test offline generation with:

```bash
HF_HUB_OFFLINE=1 python generate_audio.py
```

A missing-file error means some required model or voice files have not yet been downloaded. Run online once with each voice you intend to use, then retry offline. Leave the environment with `deactivate`.

## 6. Optional MP3 conversion

WAV files can be used directly for offline playback in Parrot. To reduce their size:

```bash
ffmpeg -i audio/test_it.wav -codec:a libmp3lame -q:a 2 audio/test_it.mp3
```

For a ten-pair lesson, generate one recording per sentence and language, using filenames such as `01_fr.wav` and `01_it.wav`.

## Troubleshooting

- **Externally managed environment:** activate `.venv` and use `python -m pip`; avoid `sudo pip`.
- **Missing espeak:** check `espeak-ng --version` and install the system dependency from step 1.
- **Missing Python module:** activate the environment used during installation.
- **Download failure:** check connectivity to PyPI, the PyTorch package host and Hugging Face. No paid inference account is required for this local workflow.
- **Slow synthesis:** keep `device="cpu"`; generation speed varies with hardware. Generate lessons in advance.
- **Wrong pronunciation:** check the language/voice pairing, punctuation and text; listen to every teaching recording.

## Licensing and verification

The official Kokoro library and model identify Apache 2.0 licensing. Preserve relevant licence and notice requirements when redistributing software or models; dependencies can have separate licences.

The download links, language codes and voice identifiers were checked against official project documentation. These laptop installation commands and the example script have not been executed on your laptop; successful synthesis still needs to be confirmed there.
