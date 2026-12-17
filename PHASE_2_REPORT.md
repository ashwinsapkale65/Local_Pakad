# Local Pakad! Phase 2

The existing Kopar Khairane game now has three playable modes. All six rendered test journeys and all 96 simulation seeds finished without collisions. The heavy crowd and rain benchmark ran at about 30 FPS on the available Windows laptop. Phone performance remains unknown.

## What changed

| Milestone | Delivered |
| --- | --- |
| A · Baseline | Reviewed the Phase 1 assets, scenes, documents and both endings. Preserved the original project at Git checkpoint `d6142c7`. Cleared held touch state when pausing. |
| B · Player | Buffered input, acceleration, eased steering, jumping, falling, sliding, stamina and recovery. Four skinned characters use blended gait parameters and procedural poses. Arjun has two additional bones for his backpack and badge. Camera motion can be reduced. |
| C · Streets | Nine pedestrian roles, five density profiles, opposing flows, ticket lines, waiting passengers and two signal-controlled crossings. Eight vehicle types share lane queues and model pools. |
| D · Station | Pass verification, a replacement ticket lane, signed stair choices, platform changes, six coaches and nine train phases. The boarding check requires a stopped train, open doors and completed passenger exit. |
| E · Variation | Seeded obstacle and pickup placement, reordered street bays, ten weighted events, six weather conditions, wet surfaces, accessories and weather-dependent pace. |
| F · Rewards | Seven resource-driven powers, combos, rating, route and accuracy scores, 40-coin objective, four difficulty ranks and bounded adjustments from recent journeys. |
| G · Presentation | Office Rush, Rush Hour Challenge and Monsoon Challenge. Separate bests and difficulty choices. Animated results, records, settings, 52 bilingual dialogue pairs, 28 WAVs, optional device speech and recoverable local saves. |
| H · Verification | Headless import, deterministic tests, rendered captures, three preset benchmarks, Windows package and signed ARM64 test APK. |

## What is partial

- **Navigation** uses short waypoint paths and reserved running lanes. Queue members hold assigned slots. Passengers use dedicated paths by the doors. They do not plan arbitrary cross-station journeys.
- **Route variation** reuses a finite 464 m environment. Two stair choices lead to opposite sides of one island platform. The route shares an entrance and bridge deck and retains fixed street crossings. Changing the seed does not create a new station.
- **Animation** uses code-authored gait clips and rotations. The backpack and badge have secondary motion on Arjun. Clothing follows the rig with no cloth simulation. The train arrival camera widens the view during play and keeps control with the runner.
- **Weather and audio** use screen-space rain, surface highlights and synthesized sound beds. Weather is chosen per journey. There are no live reflections or recorded voices. Device speech is optional and needs an installed matching voice.
- **Performance** uses distance activation, batched geometry, pooled vehicles and pickups, and slower updates for distant walkers. The measured 60 FPS goal remains open. See [measurements](PERFORMANCE_REPORT.md).

## Known issues and untested areas

Crowd members can clip nearby scenery or appear suddenly at visibility cutoffs. Character joints can show seams and stair poses can slide. Buildings and faces repeat. At close range, the station name board can partly cover the boarding sign. The lane hint and ground marker remain visible. Collision volumes approximate visible shapes. Score efficiency is a heuristic.

The packaged test uses the signed Windows engine because this PC blocked an earlier unsigned standalone export. The separate unsigned EXE is untested. The Android build uses a debug key. Physical touch response, device audio, screen cutouts, suspension, real commuting difficulty and sustained phone performance need hands-on testing. No additional art or service is required to run the game. Rebuilding on another machine requires local development tools and matching export templates.

## Evidence and files

[How to play](README.md) · [Test report](TEST_REPORT.md) · [Frame data](PERFORMANCE_REPORT.md) · [Screenshots](docs/screenshots) · [Remaining tasks](TASKS.md)

[Plan](PHASE_2_PLAN.md) · [Crowd and traffic](CROWD_AI_DESIGN.md) · [Station and train](TRAIN_SYSTEM_DESIGN.md) · [Journey variation](EVENT_SYSTEM_DESIGN.md) · [Architecture](TECHNICAL_ARCHITECTURE.md) · [Asset inventory](ASSET_REQUIREMENTS.md) · [Credits](ASSET_LICENSES.md)
