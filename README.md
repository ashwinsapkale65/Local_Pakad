# Local Pakad! लोकल पकड!

**Every Second Matters, Mumbaikar!**

The [Phase 3 audio build](PHASE_3_REPORT.md) starts in Marathi. [Listen to eight lines from the game](build/LocalPakad-Marathi.wav). Your commuter starts at home and the countdown waits until you leave. Tap **Skip** or press Enter to go straight to the street. Use **Settings → Voices** to skip future introductions, switch spoken or subtitle language, resize text or reduce conversations. All three languages play offline.

Race 464 metres through Kopar Khairane to catch the fictional 09:15 Thane local. Follow the coins through the market. The runner waits at red signals automatically. Watch the platform number at the top of the screen. It can change before you reach the station.

**PF 1 is left and PF 2 is right.** If you forgot your pass, move left onto the ticket pad and wait for verification. Follow the signed lane at both ends of the footbridge. At the green boarding marker, stay on the ground and wait for the passengers to leave. Your commuter steps inside automatically when the stopped train is ready.

## Play on this Windows PC

Double-click [Play Local Pakad.cmd](Play%20Local%20Pakad.cmd) in the project folder. This starts the exported game pack with the signed Godot 4.8 executable in `.dev/engine`. Keep the launcher, `.dev` and `build` together. The same files are in [the portable Windows package](build/LocalPakad-Windows.zip). Extract it before playing.

Windows Application Control blocked the first unsigned standalone export on this computer. The signed Godot runner loaded the exported pack successfully. The standard Windows export consists of `build/LocalPakad.exe` and `build/LocalPakad.pck`. Keep both files together on PCs where unsigned apps are allowed.

For development, import [project.godot](project.godot) into Godot 4.8 stable and press F5. The source archive includes 3D models, compressed speech, audio, fonts and game scripts. See the [voice generation guide](VOICE_GENERATION_GUIDE.md) to regenerate speech. It excludes the engine, SDK, signing key and generated builds.

## Play on Android

[LocalPakad-arm64.apk](build/LocalPakad-arm64.apk) is an ARM64 test build (0.3.0) signed with a local debug key. Its minimum API is 24 and its target API is 36. Use a device compatible with the Godot Mobile renderer. This build has passed package and signature checks. Device performance, touch behaviour and display cutouts still need testing on a phone.

## Controls

| Action | Phone | Desktop |
| --- | --- | --- |
| Start or replay | Tap the main button | Enter or R |
| Change one lane | Swipe left or right | Left and right arrows, A and D |
| Jump | Swipe up | Up, W or Space |
| Slide or drop from a jump | Swipe down | Down or S |
| Sprint | Hold SPRINT | Hold Shift |
| Pause or resume | Pause and Resume buttons | P or Escape |

Mouse drags also work. Tap the arrows beside the character to choose a commuter. Tap the mode below **Play**, choose the difficulty and tap **Done**. Each mode remembers its own difficulty and best score. Tap the trophy for records.

- **Office Rush** mixes weather, crowd levels and events.
- **Rush Hour Challenge** brings the heavy crowd and extra chances for events.
- **Monsoon Challenge** guarantees light rain or a downpour. Collect an umbrella to keep your pace.

The gear opens graphics, camera, dialogue, weather and crowd controls. **Steady** reduces camera motion. Tap **Volumes** to set the seven output levels. Voice clips ship with the game. The game keeps your profile on this device and works offline.

## Screens from Godot

[Menu](docs/screenshots/menu.png) · [Modes](docs/screenshots/modes.png) · [Monsoon](docs/screenshots/monsoon.png) · [Ticket check](docs/screenshots/pass.png) · [Platform choice](docs/screenshots/bridge_choice.png) · [Street](docs/screenshots/street.png) · [Jump](docs/screenshots/jump.png) · [Station](docs/screenshots/station.png) · [Bridge](docs/screenshots/bridge.png) · [Arrival](docs/screenshots/arrival.png) · [Boarding](docs/screenshots/step_in.png) · [Victory](docs/screenshots/victory.png) · [Timeout](docs/screenshots/late.png)

## Build and verify

The configured checkout has a portable engine, export templates and Android SDK inside the ignored `.dev` folder. Run the following commands from the project root in PowerShell.

```powershell
$godot = '.dev/engine/Godot_v4.8-stable_win64_console.exe'
& $godot --headless --import
& $godot --headless -s tests/assets.gd
& $godot --headless -s tests/rules.gd
& $godot --headless -s tests/journeys.gd
& $godot --resolution 504x896 -s tests/conditions.gd -- --test
& $godot --resolution 720x1280 -s tests/playthrough.gd -- --test
& $godot --resolution 504x896 --max-fps 60 -s tests/benchmark.gd -- --test
```

For a repeatable generated run, use `& $godot -- --test --seed=835` and choose the same mode, difficulty and overrides. Office Rush with `--test` alone uses the original regression route. The `--test` user argument isolates test scores from your profile. The playthrough writes PNGs under `docs/screenshots`. Run `python tools/asset_pipeline/build.py --test` to import, test, export and sign the Android test build and package Windows. Add `--art` to regenerate the GLBs and WAVs first. Run `python tools/asset_pipeline/package_source.py` to refresh the source ZIP after updating the notes and captures.

On a different development machine, install matching Godot templates and clear the custom template paths in both presets, or supply the files named by [export_presets.cfg](export_presets.cfg). Configure the Android SDK, Java and a local test key for APK builds. The build helper uses paths specific to this checkout. Python runs the build helper and sound generator. Blender is needed only for regenerating models.

## Project notes

[Design](GAME_DESIGN.md) · [Build status](TASKS.md) · [Asset inventory](ASSET_REQUIREMENTS.md) · [Credits](ASSET_LICENSES.md) · [Architecture](TECHNICAL_ARCHITECTURE.md) · [Test results](TEST_REPORT.md)

[Phase 2 report](PHASE_2_REPORT.md) · [Performance](PERFORMANCE_REPORT.md) · [Crowds](CROWD_AI_DESIGN.md) · [Train](TRAIN_SYSTEM_DESIGN.md) · [Events](EVENT_SYSTEM_DESIGN.md)

[Audio design](MARATHI_VOICEOVER_DESIGN.md) · [Voice tests](VOICEOVER_TEST_REPORT.md) · [Speech licences and release limits](AUDIO_LICENSES.md)
