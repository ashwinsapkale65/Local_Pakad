# Phase 1 status

- [x] A. Set up the Godot project, portrait scaling and Mobile renderer. Locate Blender, Python, Java and Git. Supply the missing editor, templates and Android toolchain locally.
- [x] B. Build and import the commuter, neighbourhood, station, vehicles and train. Render the prototype, adjust foreground fog, shadows and colour, and fill the gaps beside the rail corridor.
- [x] C. Test steering, jumps, slides, recovery, energy, time, score and collision volumes.
- [x] D. Connect the street, queues, footbridge, platform, boarding gate and departure.
- [x] E. Finish the menu, character preview, dialogue, HUD, particles, settings, results and sound.
- [x] F. Run import, simulation, input, playthrough, performance, export and package checks. Store screenshots and report the limitations.

## Checks still open

- [ ] Test the ARM64 APK on physical Android devices. Check frame pacing, memory, touch gestures, audio, resume and display cutouts.
- [ ] Test the separate unsigned Windows template on a PC that allows it. This PC ran the exported content through signed Godot.
- [ ] Review movement at slow speed for foot sliding and skin seams. Playtest the difficulty and gesture thresholds with commuters.

The Android build uses a test key. Store publication and production signing are outside this build.
