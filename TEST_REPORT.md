# Verification report

Tested on 17 December 2026 on Windows. The rendered checks used Vulkan 1.4.341, Godot 4.8 stable Mobile and an NVIDIA GeForce RTX 5060 Laptop GPU.

## Environment

The starting workspace was empty. Godot, matching templates, Android SDK and adb were absent from the checked paths. Blender 5.3.1 and Git were installed outside PATH. Python 3.15.0 and JDK 27 were present. The project now has a portable Godot editor, templates, Android Platform 36, Build Tools 36.1.0, Platform Tools 37.0.3 and command-line tools 24.0 under `.dev`. The Godot Windows download and template archive passed the SHA-256 checks against the published release metadata.

## Results

| Check | Observed result |
| --- | --- |
| Headless import and launch | Passed. No outstanding GDScript parse errors or critical runtime errors. |
| Blender generation and `tests/assets.gd` | Passed. 35 imported GLBs with vertex colour materials, four 19-bone skins, 10 pose states per character, train dimensions, WAV duration and Marathi glyph checks. |
| `tests/rules.gd` | Passed. Lane motion, jump and landing, low hazards, overhead slide, hit recovery, exhaustion, recharge, scoring, all five pickup types, wrong-lane wait, boarding gate and timeout. A clean run collected 68 coins and had 18.45 seconds left. |
| `tests/playthrough.gd` | Passed. The test injected input events and advanced the scene at controlled time steps. It checked touch Play, pause, swipe, keyboard steering, sprint hold and release, slide, language, preview, FOV, low graphics, replay, home and timeout retry. |
| Full rendered win | 464 m, zero hits, 68 coins, 9,900 points and 18.6 seconds left. The coach remained still through entry. The test checked closed doors and positive train speed after the celebration. |
| Full rendered loss | The unsteered attempt hit obstacles, timed out and displayed the disappointed pose. Retry restored 60 seconds, the train and a fresh score. |
| Windows package | Standard x86-64 export succeeded. The signed Godot runtime loaded the exported PCK and rendered for 80 frames. Application Control blocked the initial unsigned embedded executable. The later separate unsigned executable was not launch-verified. |
| Android | Exported the ARM64 APK and verified v2 and v3 signing with apksigner. Package metadata reports `in.localpakad.officerush`, version 0.1.0, portrait, minimum API 24 and target API 36. No physical Android run. |

## Real-time rendering

The benchmark ran the automatic safe route in a 504 by 896 window with the 60 FPS cap and high quality enabled. The final run reached boarding in 48.64 seconds with zero hits. After the initial half-second, 2,888 engine frame deltas had a median and 95th percentile of 16.67 ms. The maximum reported draw calls per frame fell from 1,268 to 381 after batching repeated scenery. The frame deltas are engine values under a cap. They do not measure display latency or sustained Android performance.

## Visual checks

[Street](docs/screenshots/street.png), [slide](docs/screenshots/slide.png), [auto ride](docs/screenshots/ride.png), [station](docs/screenshots/station.png), [footbridge](docs/screenshots/bridge.png), [platform](docs/screenshots/platform.png), [walk-in](docs/screenshots/step_in.png), [victory](docs/screenshots/victory.png) and [timeout](docs/screenshots/late.png) are Godot viewport captures. The slide check starts near its obstacle. Files beginning with `prototype_` use dedicated review cameras and staged props. The final captures use the actual HUD. No still images substitute for the 3D scene.

## Limitations

- The tests used scripted inputs. They do not establish how hard the route feels to a first-time player.
- No Android hardware, long thermal run, device audio or suspend and resume test was available. The gameplay tests muted audio and checked the files separately.
- Lane collision volumes approximate the silhouettes. Articulated animation can show small joint seams or foot sliding on stairs. Buildings and crowds repeat. The train interior uses simplified seating.
- Blender emitted a future deprecation notice about `Material.use_nodes`. JDK 27 reported a native-access warning from the Android signing library. Generation and signature verification completed.
- The launcher uses the signed Godot runtime because this PC blocked the original unsigned executable. No Windows protection settings were changed.
