# Performance measurements

**About 30 FPS on all three presets.** The final tests ran on Windows on 17 December 2026 using Godot 4.8 stable, the Mobile renderer, Vulkan 1.4.341 and an NVIDIA GeForce RTX 5060 Laptop GPU. The window measured 504 × 896. The frame cap was 60 FPS. The 60 FPS goal was missed.

## Final run after the gait fix

| Preset | Time to board | Samples | Median frame | 95th percentile | Peak draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| High | 51.479 s | 1,530 | 33.33 ms | 33.38 ms | 486 |
| Medium | 51.477 s | 1,530 | 33.33 ms | 33.33 ms | 393 |
| Low | 51.478 s | 1,530 | 33.33 ms | 33.45 ms | 343 |

Every run scored 19,910 with zero hits. Low reduced peak draw calls by about 29% relative to High. The median frame time stayed the same. This measurement alone cannot identify a CPU, GPU or presentation bottleneck.

[benchmark.gd](tests/benchmark.gd) drives the real scene in real time. It uses seed 835, Rush Hour Challenge, rank 2, heavy crowd, heavy monsoon, scripted steering, periodic sprint and muted audio. It waits 20 frames before starting and excludes the first half-second from the frame-time sample. It measures wall time to boarding and samples Godot's frame deltas and total draw-call counter. Results are from one final pass per preset. These numbers do not measure input latency, GPU execution time, memory use or phone performance.

An earlier High run with VSync disabled also returned a 33.33 ms median. Phase 1 measured 16.67 ms on a different route and workload. The difference does not isolate the cost of any one feature.

## Reproduce from PowerShell

```powershell
$godot = '.dev/engine/Godot_v4.8-stable_win64_console.exe'
foreach ($preset in 2,1,0) {
    & $godot --resolution 504x896 --max-fps 60 -s tests/benchmark.gd -- --test "--quality=$preset"
}
```

## What changes by preset

| Setting | Low | Medium | High |
| --- | ---: | ---: | ---: |
| Crowd activation range | 20 m | 31 m | 43 m |
| Base density factor | 0.58 | 0.81 | 1.00 |
| Directional shadows | Off | 24 m | 43 m |
| MSAA | Off | Off | 2× |
| Maximum heavy rain streaks | 39 | 82 | 146 |
| Max particles per pickup burst | 6 | 12 | 22 |

Rain detail can reduce the streak count further. Traffic, pickups and obstacles reuse existing nodes. MultiMesh batches repeated scenery. Street sections are reassigned per journey and hidden outside the view range. Most background walkers update at roughly 30 ms nearby or 110 ms farther away. The project still allocates the finite street and background cast up front.

The next profiling pass should capture CPU, GPU and presentation timing separately, then repeat on physical Android devices under sustained load. Check queue density, rain overdraw and skeleton update costs at the station.
