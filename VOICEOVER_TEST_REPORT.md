# Marathi voiceover tests • 17 December 2026

Godot 4.8 stable on Windows used the Mobile Vulkan renderer and an NVIDIA GeForce RTX 5060 Laptop GPU. The rendered audio tests used the Dummy audio driver and captured the master mix through AudioEffectCapture. They do not measure a phone speaker, microphone or Bluetooth device.

## Observed results

| Check | Result |
| --- | --- |
| Generation | 224 IDs, 156 distinct Marathi texts and three OGGs per row. The merge checked 672 hashes and paths. All 672 decoded in Godot with lengths within 70 ms of the pipeline measurement. Ten additional synthesized sound layers and cues are present. |
| Marathi voices | Both local Marathi base voices produced non-silent, intelligible speech from Devanagari input. Both were auditioned before batching. The model loader verifies the configured language and speaker. |
| Priority and interruption | A platform change interrupted casual spatial speech. The protected call continued over a boss request. An unavailable station ID was rejected. The tests checked both platform numbers, listener position and the response after a change. |
| Languages and captions | The voice tests switched Marathi, Hindi and English on a female player role, checked playback, paused and resumed, muted conversations and reduced dialogue frequency. A missing translation fell back to Marathi. Removing both test paths temporarily produced a timed caption which cleared. No real files were removed. |
| Subtitles | Reviewed [Marathi](docs/screenshots/captions_mr.png), [Hindi](docs/screenshots/captions_hi.png) and [English](docs/screenshots/captions_en.png) at large size. Baloo 2 displayed the conjuncts and vowel marks in उद्घोषणा, क्रमांक and प्लॅटफॉर्म. Word wrapping, high contrast and speaker labels were visible. Caption lifetime follows the stream. Exact hardware A/V latency was not measured. |
| Persistence | The save suite checked language, captions, reduced frequency, muted conversation and character volume round trips. A five-volume profile migrated to seven levels. Backup recovery and older scores passed. |
| Existing gameplay | Headless import, all 46 original model validations, movement, traffic, rail, reward, save, 96 seeded simulations, six city scenarios and the original rendered win and loss passed. |
| Distribution | The Windows pack passed the voice suite, including all 672 loads, and a complete real-time win. The extracted portable ZIP launched. The ARM64 APK contains 672 voice import records, 682 Vorbis streams in total, the exact JSON content and credits. The APK passed v2 and v3 debug signature checks and zip alignment. No physical Android run. |

## Real-time playback

The test driver ran the intro and actual scene clock. The scripts recorded started lines, checked that the two speech players never played simultaneously and measured the mixed audio. Queue timing can change individual choices.

- **Exported win** on seed 837 with monsoon, a boss call and a change to PF 1. The game played 24 lines including an NPC exchange, post-announcement reply, correct stair response, boarding, next-stop call and coach conversation. Zero hits, 9 dB maximum ducking, 0.616 sampled peak on the left channel, zero failed assertions.
- **Miss** on seed 839 with no steering, evening weather, a delayed signal, late train and forgotten pass. The runner reached 339 m, hit 11 obstacles, waited at the stairs and missed the train. The game played 19 lines including the ticket instruction, delay, low-time reaction and missed-train line. Maximum ducking was 9 dB and sampled peak was 0.571. Zero failed assertions.

The manager held at most ten cached clips. Source runs observed 172,226 and 169,015 compressed bytes at the respective cache peaks. A separate headless Windows test reported 48,630,431 static engine bytes before loading ten Marathi clips, 48,915,272 after loading and 48,630,771 after release. The 284,841-byte increase is a sample of engine allocations. It does not represent full process RSS, active decoder buffers on Android or a maximum across all clip combinations.

## Listening review

I listened to the two Marathi model probes, processed platform-change, commuter, boss and tea-conversation samples, an English cast audition, selected English and Hindi lines, and the recorded Godot mix of the mother, commuter and start of the street run. The spoken reminders and reply were distinguishable. The platform number was audible. Announcer pauses and some English stress sounded synthetic. Similar underlying voices remain noticeable across roles. A complete native-speaker review of all 672 performances has not been performed. The [short listening reel](build/LocalPakad-Marathi.wav) contains eight clips without the environmental mix.

The first English runtime returned silence. A second optional runtime was blocked by Windows Application Control. Direct ONNX inference using Piper and CMU pronunciations produced the final English files. No protections were disabled. Earlier scratch trials do not ship. Java emitted a native-access warning during signing. The final build completed.

## Reproduce

```powershell
$g = '.dev/engine/Godot_v4.8-stable_win64_console.exe'
& $g --headless --import
& $g --headless -s tests/voices.gd -- --test
& $g --headless -s tests/saves.gd
& $g --headless -s tests/voice_memory.gd
& $g --resolution 504x896 --audio-driver Dummy -s tests/captions.gd -- --test
& $g --resolution 504x896 --max-fps 60 --audio-driver Dummy -s tests/voice_trip.gd -- --test
& $g --resolution 504x896 --max-fps 60 --audio-driver Dummy -s tests/voice_trip.gd -- --test --loss
```

An early automated invocation omitted the test flag and wrote temporary audio preferences. The untouched backup was restored byte for byte. The build helper now passes the flag to every headless suite, and scene tests independently set the profile to read-only. The test argument also isolates preferences. The voice-trip script explicitly starts the home scene. The runner uses local resources and the Android preset requests no internet permission. No cloud TTS, server or device speech service is invoked at runtime. Physical offline Android testing, thermal profiling and release clearance remain open.
