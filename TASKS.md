# Phase 3 audio

See the [audio delivery report](PHASE_3_REPORT.md) for implementation, testing, licensing and remaining physical-device checks. The Phase 2 checklist below records the earlier baseline.

# Phase 2 status

Git checkpoint `d6142c7` retains the playable Phase 1 project. See the [implementation plan](PHASE_2_PLAN.md) and [verification report](TEST_REPORT.md).

## Delivered and checked on Windows

- [x] A. Inspect the original route, characters, gameplay and both outcomes. Fix held sprint input after pausing.
- [x] B. Add buffered movement, pose blending, secondary motion, camera tracking and Steady mode. Test gait transitions on all four rigs.
- [x] C. Add nine commuter roles, five crowd profiles and eight vehicle types. Exercise queues, walking, vehicle separation and crossings.
- [x] D. Add pass recovery, split stairs, platform changes and a train with nine phases. Validate door interlocks and passenger priority on both sides.
- [x] E. Generate seeded journeys with ten weighted events and six weather presets. Check route spacing, repeatability and completion.
- [x] F. Add seven powers, combos, ratings and adaptive rank. Check cooldowns, scoring and recent-outcome adjustments.
- [x] G. Add three modes, records, settings, original audio, Marathi and English dialogue, profile migration and backup recovery.
- [x] H. Run Godot import, headless tests, rendered journeys and preset measurements. Review screenshots and export Windows and Android builds.

## Remaining work

- [ ] Profile the 30 FPS result in the heavy rain benchmark. Check GPU and CPU frame times, display pacing and thermal behaviour on representative phones.
- [ ] Test Android installation and upgrades, touch gestures, display cutouts, suspend and resume, volume levels and available Marathi and English device voices.
- [ ] Playtest time allowances with new players. Inspect crowd clipping, stair foot placement, sign clearance and visibility changes at low detail.
- [ ] Test the separate unsigned Windows executable where supported. The Windows package uses signed Godot.
- [ ] Before a public release, supply production signing and review the final sound mix and asset notices. The APK here uses a test key.
