# Phase 2 verification

Tests ran on Windows on 17 December 2026 using Godot 4.8 stable Mobile, Vulkan 1.4.341 and an NVIDIA GeForce RTX 5060 Laptop GPU. The starting Phase 1 project imported and ran. The original scripted win covered 464 m with 68 coins, zero hits and 9,900 points. The original timeout and replay checks also passed.

## Reproduce

In the configured checkout run `python tools/asset_pipeline/build.py --test`. The helper runs a headless import, seven headless suites, three rendered scripts, Windows and Android exports, APK packaging and an 80-frame pack launch. For individual commands see [README](README.md). Add `-- --test` to graphical journey scripts to isolate saves. The [performance test](PERFORMANCE_REPORT.md) runs separately in real time.

## Automated checks

| Script in tests | Result |
| --- | --- |
| rules.gd | Pass. Lane change, jump, landing, six hazards, slide, recovery, exhaustion, stamina recovery, scoring, timeouts and stationary boarding guard. The original simulation fixture collected 68 coins and had 18.30 seconds left. |
| assets.gd | Pass. 46 imported models, vertex colours, scale, armatures, 20 pose inputs per character, walk-to-sprint blend, WAV duration and Marathi character coverage. An initial blend test found a constant cadence. Attaching the AnimationTree after building the library corrected it on all four rigs. |
| flows.gd | Pass. Crowd density and queue presence, independent walking, stop behaviour, vehicle separation and safe crossing over 12 traffic seeds. |
| rail.gd | Pass. Both sides, nine train phases, door and speed interlocks, ticket recovery and wrong-platform hold. |
| journeys.gd | Pass. Seeds 204–299 across all three modes and four ranks reproduced row and event selections. All 96 simulations boarded without a hit. Minimum spare time was 11.29 seconds. This test supplies an open boarding gate and omits the city simulation. |
| rewards.gd | Pass. Seven powers, simultaneous activations, repeat blocking, expiry, stamina and time changes, streak growth, reset and difficulty adjustments. |
| saves.gd | Pass. Legacy configuration, rank migration, per-mode bests, wallet, volume, corrupt primary recovery, backup preservation and invalid selection rejection on temporary profiles. |
| conditions.gd | Pass. Six complete scripted journeys with city, traffic, train, ticket, both gates and passengers. The delayed crossing stopped the runner. Passengers moved through fully open doors on a stopped train and exited before others boarded. |
| look.gd | Captured six staged model and environment views at 540 × 960. Files beginning with `prototype_` use review cameras. |
| playthrough.gd | Pass. Injected touch and key controls, pause, swipe, held sprint and release, slide, language, character preview, FOV, graphics, mode difficulty retention, replay, timeout and records. The 720 × 1280 regression run boarded after 464 m with 65 coins, zero hits and 20,446 points. The coach stayed still during entry and closed its doors before departure. |

All ten event IDs occurred in the 96 generated plans. Counts were 22 signal delays, 26 platform changes, 54 boss calls, 44 delays, 33 extra queues, 71 final calls, 28 slow groups, 25 unavailable autos, 24 surges and 21 forgotten passes. The test checked eligibility, probability bounds, spacing and uniqueness. These counts describe the sample. Selection weights, probability checks and exclusions interact.

## Rendered scenarios

The driver selected lanes and varied sprint input. These tests advanced game time in controlled steps and captured the actual viewport. Every row finished with a valid ticket, both stair decisions, zero hits and a stopped, boardable train. Events were forced for coverage.

| Seed | Mode and weather | Preset | Events | Final platform | Seconds left |
| --- | --- | --- | --- | --- | ---: |
| 834 | Office Rush, morning | High | Call and extra queue | 2 | 17.52 |
| 835 | Rush Hour, sunny | High | Signal, slow walkers, surge and final call | 2 | 15.82 |
| 836 | Office Rush, cloudy | Medium | Delay and forgotten pass | 1 | 24.14 |
| 837 | Monsoon, showers | Low | No auto and platform change | 1 | 16.74 |
| 838 | Monsoon, heavy rain | High | Delay, platform change and final call | 2 | 24.65 |
| 839 | Rush Hour, evening | High | Forgotten pass | 1 | 18.14 |

[Menu](docs/screenshots/menu.png) · [Heavy rain](docs/screenshots/monsoon.png) · [Ticket pad](docs/screenshots/pass.png) · [Bridge choice](docs/screenshots/bridge_choice.png) · [PF 1](docs/screenshots/left_platform.png) · [Boarding](docs/screenshots/step_in.png) · [Result](docs/screenshots/caught_left.png) · [Miss](docs/screenshots/late.png)

## Build verification and gaps

No GDScript parse errors or critical runtime errors appeared in the final suite. The Windows export loaded through signed Godot. An earlier unsigned embedded export was blocked by Windows Application Control. No protection settings changed. The separate unsigned EXE is unverified.

The ARM64 package is `in.localpakad.officerush`, version 0.2.0 (2), portrait, minimum API 24, target API 36. The packaging helper restores the template's themed icon XML before signing to resolve an Android resource table warning. APK signatures v2 and v3, zip alignment and embedded JSON checks passed. The development tools include Blender 5.3.1, Python 3.15, JDK 27 and Android Build Tools 36.1.0. Blender warned about future removal of Material.use_nodes. Java warned about native access in the signing library. Both operations succeeded.

No physical Android test, sustained thermal run, first-time player trial, device voice check or listening test was performed. Scripted journey tests mute sound. File validation cannot assess the mix. See [known limitations](PHASE_2_REPORT.md) and [frame measurements](PERFORMANCE_REPORT.md).
