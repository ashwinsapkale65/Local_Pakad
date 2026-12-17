# Runtime architecture

Godot 4.8 Mobile loads [office_rush.tscn](scenes/levels/office_rush.tscn) for all three modes. The design viewport is 720 × 1280 in portrait. The root creates services for that scene. No autoload or network dependency is required.

## Components and ownership

| Responsibility | Source and lifetime |
| --- | --- |
| Game and train scheduling | [game.gd](scripts/core/game.gd) owns menu, run, pause and endings, records touch IDs, and coordinates the station, timer, camera, train and sound. |
| Simulation | [rush.gd](scripts/gameplay/rush.gd) is a fresh RefCounted object per journey. Its signals cover collection, impact, landmarks, events and the outcome. |
| Player motion | [controller.gd](scripts/player/controller.gd) integrates velocity, lane interpolation, height, recovery and a 180 ms input buffer. Pose priority selects the current movement state. |
| Animation and camera | [gait.gd](scripts/player/gait.gd) blends stride and cadence in an AnimationTree. [commuter.gd](scripts/player/commuter.gd) mixes joint rotations, facial expressions and pack movement. [chase.gd](scripts/player/chase.gd) handles following and FOV. The root directs approach and ending shots. |
| Journey planning | [segments.gd](scripts/managers/segments.gd), [events.gd](scripts/managers/events.gd) and [difficulty.gd](scripts/managers/difficulty.gd) select rows, weather, timing, platform and events from a private seeded generator and effective rank. |
| Station and train | [station.gd](scripts/managers/station.gd) handles the pass, landings and side. [train.gd](scripts/environment/train.gd) owns coach motion, doors and phase signals. [city.gd](scripts/environment/city.gd) starts the approach and schedules passenger waves. |
| Environment | [weather.gd](scripts/managers/weather.gd) updates sky, fog, light, wet surfaces, exposure and precipitation. City controls visibility and bay reuse. |
| People and vehicles | [crowd.gd](scripts/managers/crowd.gd) and [traffic.gd](scripts/managers/traffic.gd) schedule [NPCs](scripts/environment/npc.gd) and [vehicles](scripts/environment/vehicle.gd). Both run only close to the player. |
| Pooling | [route.gd](scripts/environment/route.gd) leases obstacles and pickups by type within 54 m. Traffic keeps its own per-model free lists. Sound reuses ten 2D and four positional players. The pools stay with their owners across retries. |
| Powers, score and combos | [powers.tres](resources/powers.tres) supplies a per-run [power resource](scripts/gameplay/powers.gd). [score.gd](scripts/gameplay/score.gd) tracks passed rows, clean streaks, coin multipliers and finish bonuses. |
| Settings and records | [overlay.gd](scripts/ui/overlay.gd) draws the interface, captures buttons, applies preferences and commits records through [save.gd](scripts/managers/save.gd). |
| Dialogue and audio | [dialogue.gd](scripts/managers/dialogue.gd) groups variants by tag with an eight-second cooldown and priority overrides. [sound.gd](scripts/managers/sound.gd) fades zone loops, handles cue pools and coordinates the [offline voice queue](AUDIO_ARCHITECTURE.md). |

## Update order

Forward distance increases along negative Z. A run reads the previous traffic and door state, then divides long frames into simulation steps of at most 16.66 ms. Focus slows game time while journey time measures unpaused elapsed input time. The driver consumes commands, advances events, checks the station, moves the runner, checks nearby collision envelopes and updates the score. Obstacles use lane, longitudinal and height bounds. This avoids a physics body per pickup or background walker.

The city then updates traffic, train, nearby pedestrians and visible scenery. The route maps simulation entries to pooled scene nodes. The character and camera follow the resulting position. The HUD and audio react to signals. Reset creates a new run, keeps the scenery and pools, and clears touch capture. The original obstacle template remains available as a regression fixture.

## Local persistence

The profile lives at `user://commute_v2.json`. Its arrays hold three best scores, three difficulty selections, seven volume levels and up to four recent results. A write flushes a temporary copy, validates the JSON, preserves a valid prior file as a backup and renames the temporary file. Reads try the main file, backup and temporary copy in that order, then migrate `user://local.cfg` or use defaults. Early version 2 profiles with a shared rank copy it into all three choices. A failed write raises a HUD notice. Tests with `-- --test` use in-memory defaults and skip profile writes.

## Extension points

The [segment list](resources/segments.json) names districts and boundaries. [Crowd profiles](resources/crowd.json), [events](resources/events.json), [timetable](resources/timetable.json) and [dialogue](resources/dialogue.json) are packaged JSON. The route geometry, two crossings, stair limits and berth coordinates still depend on Kopar Khairane. A future station would need to move these coordinates and some spoken strings into its own layout resource. The signed Windows runner and Android test packaging are assembled by [build.py](tools/asset_pipeline/build.py).
