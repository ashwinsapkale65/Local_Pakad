# Local Pakad! लोकल पकड!

**Every Second Matters, Mumbaikar!**

Run from the market to Kopar Khairane station, take the footbridge and catch the Thane local on Platform 2. You have 60 seconds to cover 464 metres. Follow the coins and finish in the right lane. The commuter walks into the stopped train automatically.

## Play on this Windows PC

Double-click [Play Local Pakad.cmd](Play%20Local%20Pakad.cmd) in the project folder. This starts the exported game pack with the signed Godot 4.8 executable in `.dev/engine`. Keep the launcher, `.dev` and `build` together. The same files are in [the portable Windows package](build/LocalPakad-Windows.zip). Extract it before playing.

Windows Application Control blocked the first unsigned standalone export on this computer. The signed Godot runner loaded the exported pack successfully. The standard Windows export consists of `build/LocalPakad.exe` and `build/LocalPakad.pck`. Keep both files together on PCs where unsigned apps are allowed.

For development, import [project.godot](project.godot) into Godot 4.8 stable and press F5. The source archive includes the models, audio, fonts and game scripts. It excludes the engine, SDK, signing key and generated builds.

## Play on Android

[LocalPakad-arm64.apk](build/LocalPakad-arm64.apk) is an ARM64 test build signed with a local debug key. Its minimum API is 24 and its target API is 36. Use a device compatible with the Godot Mobile renderer. This build has passed package and signature checks. Device performance, touch behaviour and display cutouts still need testing on a phone.

## Controls

| Action | Phone | Desktop |
| --- | --- | --- |
| Start or replay | Tap the main button | Enter or R |
| Change one lane | Swipe left or right | Left and right arrows, A and D |
| Jump | Swipe up | Up, W or Space |
| Slide or drop from a jump | Swipe down | Down or S |
| Sprint | Hold SPRINT | Hold Shift |
| Pause or resume | Pause and Resume buttons | P or Escape |

Mouse drags also work. Tap the arrows beside the character to preview four commuters. Open the gear to change sound, graphics quality, dialogue language or field of view. The high score, wallet and settings are local to the device.

## Screens from Godot

[Menu](docs/screenshots/menu.png) · [Street](docs/screenshots/street.png) · [Jump](docs/screenshots/jump.png) · [Station](docs/screenshots/station.png) · [Bridge](docs/screenshots/bridge.png) · [Train detail](docs/screenshots/prototype_local.png) · [Boarding](docs/screenshots/step_in.png) · [Victory](docs/screenshots/victory.png) · [Timeout](docs/screenshots/late.png)

## Build and verify

The configured checkout has a portable engine, export templates and Android SDK inside the ignored `.dev` folder. Run the following commands from the project root in PowerShell.

```powershell
$godot = '.dev/engine/Godot_v4.8-stable_win64_console.exe'
& $godot --headless --import
& $godot --headless -s tests/assets.gd
& $godot --headless -s tests/rules.gd
& $godot --resolution 720x1280 -s tests/playthrough.gd -- --test
& $godot --resolution 504x896 --max-fps 60 -s tests/benchmark.gd -- --test
```

The `--test` user argument isolates test scores from your profile. The playthrough writes PNGs under `docs/screenshots`. Run `python tools/asset_pipeline/build.py --test` to import, test, export and sign the Android test build and package Windows. Add `--art` to regenerate the GLBs and WAVs first.

On a different development machine, install matching Godot templates and clear the custom template paths in both presets, or supply the files named by [export_presets.cfg](export_presets.cfg). Configure the Android SDK, Java and a local test key for APK builds. The build helper uses paths specific to this checkout. Blender and Python are only needed when changing source art or audio.

## Project notes

[Design](GAME_DESIGN.md) · [Build status](TASKS.md) · [Asset inventory](ASSET_REQUIREMENTS.md) · [Credits](ASSET_LICENSES.md) · [Architecture](TECHNICAL_ARCHITECTURE.md) · [Test results](TEST_REPORT.md)
