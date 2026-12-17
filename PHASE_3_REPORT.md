# Phase 3 audio extension • Local Pakad! 0.3.0

The game now plays offline voiceovers from the first exchange at home through the journey result. Marathi is the default. English and Hindi work without system voices or network access. [Listen to a sample](build/LocalPakad-Marathi.wav) or open [the game](Play%20Local%20Pakad.cmd) in the configured Windows checkout.

## Scope

The workspace supplied for this extension contained Phase 2 and one playable station. There was no Phase 3 network planner or expanded station set to merge. The existing 464 m Kopar Khairane journey, three modes, platform decisions and safety gates are preserved. No new playable stations are claimed.

## Delivered

- 224 dialogue records with 156 distinct Marathi strings, all translated and voiced in three languages. All 672 speech files are present. There are no missing recordings for the current bank.
- Eleven character profiles and a randomized, skippable 3D introduction at home. Player reactions, nearby conversations, boss notifications and station calls share one playback queue.
- Platform-specific announcements, train, delay and safety calls, an onboard next-stop message and ten recorded station identities. Only the Kopar Khairane identity can play in the current scene.
- Seven volume controls, separate speech and caption languages, subtitle visibility and size, quiet mode, conversation mute and saved home-scene preferences.
- Ten new environmental OGG layers and cues, including rolling wheels, brake noise, interior fans, wet footsteps and thunder. Station announcements use spatial speakers and a reverb bus.
- Python synthesis and manual recording import with model verification, retries, silence rejection, normalization, duplicate detection, compression and manifests. No service runs during gameplay.

## Audio bank

| Language | Source | Clips | Duration | OGG bytes |
| --- | --- | ---: | ---: | ---: |
| Marathi | Indic Tiny TTS Marathi | 224 | 386.61 s | 3,445,974 |
| Hindi | Indic Tiny TTS Hindi | 224 | 381.94 s | 3,396,420 |
| English | Piper LibriTTS-R | 224 | 294.27 s | 2,792,085 |

The catalogue totals 9,634,479 bytes. The manager preloads a few useful calls and retains up to ten recent clips. A Windows static-memory sample increased by 284,841 bytes for ten clips. See the [test report](VOICEOVER_TEST_REPORT.md) for scope and results.

## Remaining limitations

These are synthesized performances. Marathi and Hindi each have two underlying voice models with profile-specific delivery. Some characters therefore sound related. Dialogue emotion and Mumbai cadence vary by line. The mother reuses an existing mesh. The nearby conversation cast is selected by topic and proximity, without lip synchronization. The legacy game controls remain in English. Public commercial clearance is unresolved, particularly for consent associated with the Marathi male training corpus. No public release was made. Android hardware, speakers, headphones and long sessions still need testing.

[Marathi design](MARATHI_VOICEOVER_DESIGN.md) · [Generation guide](VOICE_GENERATION_GUIDE.md) · [Dialogue reference](DIALOGUE_DATABASE.md) · [Audio design](AUDIO_ARCHITECTURE.md) · [Licences](AUDIO_LICENSES.md) · [Verification](VOICEOVER_TEST_REPORT.md)
