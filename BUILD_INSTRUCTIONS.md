# PromptMusic — Complete Build & Usage Guide

## Overview

PromptMusic is a fully offline, prompt-driven music generator for macOS.
Type a natural language description → get real, synthesised music in seconds.

**100% offline. No APIs. No internet. No LLMs.**

---

## Architecture

```
PromptMusic/
├── main.py                        ← Entry point
├── requirements.txt
├── PromptMusic.spec               ← PyInstaller config
├── build.sh                       ← One-command build script
└── src/
    ├── engine/
    │   ├── music_theory.py        ← Scales, chords, BPM tables
    │   ├── prompt_parser.py       ← Rule-based AI (keyword scoring)
    │   ├── synth_engine.py        ← Instrument synthesis (numpy/scipy)
    │   ├── chord_generator.py     ← Chord progression → NoteEvents
    │   ├── melody_generator.py    ← Melodic line generator
    │   ├── drum_generator.py      ← Pattern-based drum generator
    │   ├── bass_generator.py      ← Bassline generator
    │   ├── audio_renderer.py      ← Mix all tracks → stereo PCM
    │   ├── midi_exporter.py       ← NoteEvents → .mid file
    │   └── music_generator.py     ← Top-level orchestrator
    └── ui/
        ├── main_window.py         ← PyQt6 dark-themed main window
        └── waveform_widget.py     ← Animated waveform + spectrum widget
```

---

## Prerequisites

| Requirement | Version |
|-------------|---------|
| Python      | 3.10 or 3.11 (recommended) |
| macOS       | 12 Monterey or later |
| Xcode CLT   | `xcode-select --install` |

> **Apple Silicon (M1/M2/M3)?**  Everything works natively — all dependencies
> have universal / arm64 wheels.

---

## Quick Start (Run from source — no build needed)

```bash
# 1. Clone / unzip the project
cd PromptMusic

# 2. Create a virtual environment
python3 -m venv .venv
source .venv/bin/activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Launch
python main.py
```

---

## Build a .app Bundle

### Option A — Automated (recommended)

```bash
chmod +x build.sh
./build.sh
```

The script creates `.venv`, installs everything, runs PyInstaller,
and reports the output path.

### Option B — Manual steps

```bash
# Inside your venv:
pip install pyinstaller>=6.0

# Clean any previous build
rm -rf dist/ build/

# Build
pyinstaller PromptMusic.spec --noconfirm

# Result
open dist/PromptMusic.app
```

### Moving to Applications

```bash
mv dist/PromptMusic.app /Applications/
```

---

## Running the App

1. Open the app (or `python main.py` from source).
2. Type a prompt in the text box, e.g.:
   - *"lofi chill beat with rain and soft piano"*
   - *"fast EDM drop with heavy synth bass and driving drums"*
   - *"sad piano in minor key, slow tempo, string atmosphere"*
3. Optionally choose a **Preset** or click **🎲 Random Prompt**.
4. Adjust **Creativity** (0 = predictable, 100 = adventurous) and **Bars**.
5. Click **✨ Generate Music** (or press `⌘↵`).
6. Play back with the transport controls.
7. Export WAV or MIDI.

---

## How the Prompt Engine Works

The rule-based AI uses a **multi-category keyword scoring** system:

```
Input text (normalised)
       │
       ▼
┌─────────────────────────────────────┐
│  Score against keyword tables:      │
│   • Genre (lofi, edm, jazz, …)      │
│   • Mood  (happy, sad, dark, …)     │
│   • Tempo (slow, fast, medium, …)   │
│   • Instruments (piano, synth, …)   │
│   • Scale (minor, dorian, …)        │
│   • Style (rain, reverb, swing, …)  │
└──────────────────┬──────────────────┘
                   │  highest scores win
                   ▼
          MusicParameters
  {genre, mood, bpm, scale, key,
   instruments, chord_progression,
   swing, reverb, brightness, …}
                   │
       ┌───────────┴────────────┐
       ▼           ▼            ▼
  Chord Gen   Melody Gen   Drum Gen
                   ▼
             Bass Gen
                   ▼
          Audio Renderer
        (numpy / scipy DSP)
                   ▼
           Stereo WAV output
```

Longer keyword phrases score more points (e.g. "bossa nova" > "jazz").
Ties are broken by weighted random sampling scaled by the `creativity` slider.

---

## Supported Prompt Keywords

### Genres
`lofi`, `edm`, `electronic`, `classical`, `orchestral`, `ambient`,
`jazz`, `blues`, `hip hop`, `trap`, `rock`, `folk`, `acoustic`,
`cinematic`, `epic`, `reggae`, `funk`, `soul`, `chill`, `dark`

### Moods
`happy`, `sad`, `melancholy`, `dark`, `mysterious`, `energetic`,
`relaxed`, `peaceful`, `romantic`, `nostalgic`, `retro`, `dreamy`,
`epic`, `triumphant`, `angry`

### Tempo
`very slow`, `slow`, `medium`, `fast`, `very fast` — or explicit
BPM: *"at 140 bpm"*, *"tempo: 90"*

### Instruments
`piano`, `synth`, `guitar`, `bass`, `drums`, `strings`, `pad`,
`organ`, `marimba`, `bells`, `flute`, `choir`, `brass`

### Scale / Key
`major`, `minor`, `dorian`, `phrygian`, `lydian`, `mixolydian`,
`pentatonic`, `blues scale`, `harmonic minor`  
Keys: *"key of c"*, *"in d minor"*, *"g major"*, etc.

### Style modifiers
`rain`, `space`, `retro`, `8-bit`, `swing`, `arpeggio`, `staccato`,
`legato`, `reverb`, `echo`, `dry`, `minimal`, `heavy`, `complex`

---

## Troubleshooting

### "App is damaged" / Gatekeeper warning
```bash
xattr -cr dist/PromptMusic.app
# or
sudo spctl --master-disable   # temporarily disable Gatekeeper
```

### No audio output / PortAudio error
```bash
brew install portaudio
pip install sounddevice --upgrade
```

### `ModuleNotFoundError: No module named 'PyQt6'`
Make sure you activated the virtual environment:
```bash
source .venv/bin/activate
```

### Build fails with `Cannot find PyQt6`
```bash
pip install PyQt6 PyQt6-Qt6 PyQt6-sip
```

### Slow generation on first run
The first run JIT-compiles scipy filters. Subsequent runs are faster.
Typical render time: 2–8 seconds for an 8-bar piece.

### App hangs / beachball on M1/M2
Add `OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES` to your env before launching:
```bash
OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES python main.py
```

### PyInstaller `RecursionError`
```bash
# Add to the top of PromptMusic.spec:
import sys
sys.setrecursionlimit(5000)
```

### Black window / display issue on Retina display
In `PromptMusic.spec`, ensure `NSHighResolutionCapable` is `True`
(it already is in the provided spec).

---

## Extending the Prompt Engine

All keyword tables live in `src/engine/prompt_parser.py`:

```python
# Add a new genre
GENRE_KW['synthwave'] = ['synthwave', 'outrun', '80s synth', 'retrowave']

# Add genre defaults
GENRE_DEFAULTS['synthwave'] = ['synth', 'drums', 'bass', 'pad']

# Add chord progressions
mt.PROGRESSIONS['synthwave'] = [[0, 5, 3, 4], [0, 3, 5, 4]]

# Add BPM range
mt.BPM_RANGES['synthwave'] = (110, 135)
```

---

## Exporting & Using the Output

**WAV file** — import into any DAW (Logic, GarageBand, Ableton, Reaper).

**MIDI file** — load into any DAW or notation software (MuseScore, Sibelius).
Each instrument is on its own MIDI track with correct GM program numbers.

---

## License

MIT License — free to use, modify, and distribute.
