# Sub-three-minute QA overhaul

**Implementation branch:** `qa/sub-3-minute-extreme-overhaul`  
**Mode:** Extreme intensity, adaptive sequential execution.  
**Scope:** 15, 30, 45, 60, 90 and 120-second tiers only. This is not the long-flight campaign.

## Tier schedule

| Tier | Runs per cycle | Simulated duration per run |
|---|---:|---:|
| 15s | **32** | 15 seconds |
| 30s | 16 | 30 seconds |
| 45s | 12 | 45 seconds |
| 60s | 8 | 60 seconds |
| 90s | 6 | 90 seconds |
| 120s | 4 | 120 seconds |

Each case runs for its named wall-clock duration while advancing the simulation at a fixed 60 Hz. Therefore the 15-second cycle has a minimum of **8 minutes wall-clock time** for 32 runs, plus scene setup, reporting and any failure replays. It is intentionally a repeat-heavy regression cycle, not a 15-second total batch.

## 15-second tier allocation

- 4 startup/scene-load checks
- 5 UI and touch-control structural smoke checks
- 5 flight physics and propulsion checks
- 5 staging/state-transition checks
- 3 flight-view host checks
- 3 engine-failure handling checks
- 3 serialization and state-restore checks
- 4 seeded randomized regression checks

## Strict evidence rules

- Every run has a deterministic seed, category, step count, status and wall-time measurement.
- A non-finite telemetry value, invalid mass, or increasing propellant is a failure.
- A failure is preserved and replayed twice with the same seed and category. A replay pass marks it intermittent; it does not erase the original failure.
- Reports explicitly label headless results as not being physical-device validation.
- A missing UI feature is BLOCKED or FAIL, never silently counted as PASS.
- The headless UI checks verify scene/control presence only. Actual touch accuracy, system gestures, cutout insets, frame pacing, thermals and memory require the physical Galaxy A15 5G.
- Sequential execution is the safe default for simulation integrity. Parallel workers must not be introduced on the phone unless a resource probe shows sufficient headroom; concurrent Godot processes can distort performance measurements.

## Commands

Run the 15-second tier:

```sh
godot --headless --path . --script res://qa/run_short_qa.gd -- --tier=15s
```

Run any other short tier by changing the tier argument to `30s`, `45s`, `60s`, `90s` or `120s`.

## Known boundary

This first implementation is a fast deterministic simulation and structural UI harness. It does not pretend to automate Android taps or measure real Galaxy A15 frame-time/thermal/memory behaviour. Those remain explicit device acceptance gates in `GALAXY_A15_UX_PERFORMANCE_ACCEPTANCE.md`.
