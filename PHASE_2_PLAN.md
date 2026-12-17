# Phase 2 implementation plan

Keep the existing Kopar Khairane level, original art pipeline and portrait runner. Git checkpoint `d6142c7` preserves the baseline.

1. **A. Baseline.** Verify import, assets, controls and both outcomes. Clear stale touch capture on suspension. Keep original seed tests.
2. **B. Movement.** Add acceleration, eased lanes, buffered inputs, stair and recovery poses, reduced motion and camera damping. Recheck lane timing, jumps and the rig.
3. **C. Crowd and traffic.** Reserve the three runner lanes. Put independent walkers and queues in side corridors, and pooled vehicles on signal-controlled cross streets. Test spacing and crossing holds.
4. **D. Station.** Use an island platform with two track faces, split stairs, pass and route gates, reversible train orientation and an explicit boarding window. Test arrivals, passenger priority and closed doors.
5. **E. Journeys.** Seed the segment plan, events and weather. Reserve fair gaps, prevent overlapping delays and test repeatability.
6. **F. Rewards.** Add bounded adaptation, combo scoring and resource-driven powers. Simulate safe routes and verify penalties.
7. **G. Presentation.** Integrate modes, settings, bilingual messages, sound layers, records and save migration. Review the rendered menus and endings.
8. **H. Verification.** Run deterministic journeys and real-time measurements, rebuild both packages and record limitations.

The original game passed its scripted checks with 35 GLBs and a 464 m clean run. The first audit also found a held touch could survive suspension, abrupt lane starts and stops, pedestrians reversing without turning, repeated scenery, a bus coupled to player distance, hard-coded platform signs, instant train availability and direct save writes. No physical Android evidence is available.
