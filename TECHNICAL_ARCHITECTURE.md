# Technical architecture

## Runtime

[Office Rush](scenes/levels/office_rush.tscn) is the main scene. [game.gd](scripts/core/game.gd) owns the menu, running, paused, boarding, victory and timeout states. It translates input into commands and passes simulation results to the scene, camera, sound manager and HUD.

[The run simulation](scripts/gameplay/rush.gd) is a RefCounted object. It has no mesh, UI, physics server or audio dependency. A retry creates fresh state and reuses the presentation nodes. Local X measures lane position, Y measures height and negative Z measures distance. Lane centres are 2.28 m apart.

The collision table holds half-width, half-depth, bottom and top in metres. The simulation tests these bounds against a narrow runner volume. It uses substeps no longer than 16.66 ms. Ducking changes the volume height. Jump and collision checks use height relative to the track. A pedestrian's depth oscillates in the simulation so the visible model and collision volume agree. A collision stops the runner and selects a clear lane. Repeated contact with that instance cannot deduct time twice.

| Signal | Consumer |
| --- | --- |
| `collected(index, kind)` | Coin burst, pickup cue, boost text and dialogue |
| `bumped(kind)` | Recovery animation, flash, sound and dialogue |
| `landmark(metres)` | Station arrival, bridge, train and boarding prompts |
| `finish(won)` | Save best score and wallet, trigger the ending camera and gate train departure |

The fixed rows in `Rush.ROWS` make the challenge repeatable. The last column selects a power-up. Each row must have a free lane at its marked index and a gap of at least 12 m from the previous row. The playthrough verifies an actual route through the entire sequence.

## Rendering and animation

The Mobile renderer uses a 720 by 1280 portrait layout and preserves 9:16 on different window shapes. The camera tracks lateral motion and elevation separately. A short slope sample anticipates the stairs. Sprint changes the vertical field of view. The runner pose controller blends quaternions over the imported rig and uses per-eye scaling for blinks. Face, head and torso poses change at the result screen.

[city.gd](scripts/environment/city.gd) composes 16 m street sections, a raised bridge and the platform. [art.gd](scripts/environment/art.gd) caches model resources and materials, batches repeating painted blocks into MultiMeshes and sizes bilingual Label3Ds. [route.gd](scripts/environment/route.gd) checks out obstacle and pickup scenes up to 54 m ahead and returns them to per-kind pools after passing.

The high preset uses 2x MSAA, two directional shadow splits and camera-relative scenery visibility. Low mode disables MSAA, sun shadows and dust. It shortens the street and pedestrian draw ranges. A small transparent ground shader gives the runner a contact shadow in both modes. Only nearby pedestrians update their poses.

[train.gd](scripts/environment/train.gd) instantiates six connected coaches with three vestibules per coach. Each near-side door has two independently positioned panels. The gate requires an open, stationary train at the berth. After the walk-in and celebration, panels close before acceleration begins. The runner travels with the train after boarding.

## UI, sound and storage

[overlay.gd](scripts/ui/overlay.gd) draws the animated logo, touch targets, HUD, controls and results. It reads strings from [dialogue.json](resources/dialogue.json). Baloo 2 shapes Marathi and Lilita One provides headline lettering. Fourteen mono effects play through ten reusable AudioStreamPlayers. `user://local.cfg` stores settings, wallet and best score. Tests use `-- --test` to avoid touching the player's save.

The local build helper uses Godot's [Android export options](https://raw.githubusercontent.com/godotengine/godot/4.8-stable/platform/android/export/export_plugin.cpp) through the preset. It signs the exported APK with the local test key. Runtime gameplay needs no account, server or network service.
