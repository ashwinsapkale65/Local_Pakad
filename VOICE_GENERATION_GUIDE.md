# Rebuilding the offline speech bank

The committed audio plays directly in Godot. Only development machines that regenerate voices need Python and the model files. No API key is needed.

## Setup

Use Python 3.12. The tested interpreter was the signed Python 3.12.10 Windows embeddable distribution. From the project root in PowerShell, use the following commands in a development environment.

```powershell
python -m pip install -r tools/voice_generation/requirements.txt
python tools/voice_generation/fetch_models.py
python tools/voice_generation/generate.py --languages mr hi en
python tools/voice_generation/generate.py --merge
python tools/voice_generation/layers.py
python tools/voice_generation/preview.py
```

In this checkout, replace `python` with `& .dev/python312/python.exe -X utf8` to use the existing generation runtime. The model fetcher is the only step that needs internet on a fresh machine. It checks 170 pinned development files using [SHA-256 hashes](tools/voice_generation/models.lock.json) and keeps them under `.dev/tts`. Review the upstream licences and Python front end before running it. The game and source ZIP exclude the interpreter and model dependencies.

## Targeted updates

```powershell
python tools/voice_generation/generate.py --languages mr --character announcer
python tools/voice_generation/generate.py --languages mr --ids change2_announcer_01 --format wav --speed 1.03
python tools/voice_generation/generate.py --languages mr --manual .dev/recordings --ids change2_announcer_01 --force
python tools/voice_generation/generate.py --merge
```

Put a cleared recording at `.dev/recordings/mr/change2_announcer_01.wav` or use FLAC or OGG. Repeat for other languages using their folder names. Manual files take precedence and retain the performer's own pitch and rate. Record permission, performer credit and licence terms before sharing. The generator downmixes, resamples, trims silence, normalizes the signal and limits peaks. The default output is mono 24 kHz Vorbis. WAV previews go under `.dev/voice-review` and do not replace game files.

[generate.py](tools/voice_generation/generate.py) checks IDs, rejects silence and invalid samples, retries up to three times and reuses identical inputs. Fingerprints let interrupted jobs resume. Use `--force` after changing a model, pronunciation table or processing code. [English](tools/voice_generation/english.py) uses a local CMU pronunciation dictionary and overrides for Mumbai names. Check the log for spelling fallbacks.

Per-language [reports](docs/audio) record source, byte count, content hash, file path and measured length. Merge verifies the three reports against actual files and updates subtitle timing. A newly added ID needs all three languages before a full merge. Run the Godot import and [voice tests](VOICEOVER_TEST_REPORT.md) after any change. Listen to new lines before accepting them. A clean waveform cannot guarantee pronunciation.

The [development credits](AUDIO_LICENSES.md) describe provenance and the remaining public-release checks.
