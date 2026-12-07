# Physical Android QA — flight-system acceptance suite

**Expanded general device QA:** See [Galaxy A15 5G usability, Android integration and performance acceptance](GALAXY_A15_UX_PERFORMANCE_ACCEPTANCE.md). That suite covers unintuitive UI, every visible control, touch reliability, top camera cutout, status/navigation safe areas, gesture and 3-button navigation, Home/Back/Recents behaviour, loading, lag spikes, frame pacing, memory, heat, lifecycle and recovery.

**Target device class:** Samsung Galaxy A15 5G (SM-A156U1/DS), Android.  
**Baseline:** 720p logical rendering target; stable 30 FPS floor; 60 FPS optimisation goal.  
**Status:** NOT RUN — an interactive 2D flight console and full-mission prototype are implemented, but no validated APK or device-tested gameplay build is available yet.

A test is only PASS when its evidence is attached to the exact APK SHA. Emulator, CI, static checks and APK export do not count as physical-device validation.

| # | Test | Required evidence |
|---:|---|---|
| 1 | Install, first launch, app identity and clean startup | APK SHA, Android version, launch result, startup log |
| 2 | Cold/warm launch, background/resume and interruption recovery | lifecycle event log, state integrity |
| 3 | Touch controls, camera gestures, safe areas and readability | screen recording/screenshots, input event log |
| 4 | Nominal Starship ascent and powered flight | complete telemetry, phase events, fuel/mass trace |
| 5 | Engine-out and degraded-control response | failure injection, attitude/control telemetry, outcome |
| 6 | Full-stack launch, hot staging and stage handoff | staging event journal, separation state and mass continuity |
| 7 | Orbital insertion, orbit display and deorbit setup | orbital state, periapsis/apoapsis, repeatability |
| 8 | Starship entry, belly-flop, flip and landing | entry/flip/touchdown events, vertical/horizontal touchdown speed |
| 9 | Super Heavy return, tower catch attempt and safe abort/divert | booster trajectory, relative speed, contact/catch outcome |
| 10 | Save/load, diagnostics export and sustained performance/thermal soak | save integrity, exported logs, frame-time, memory and temperature samples |

For every test record: tester, date, device model, Android build, APK SHA-256, app version, exact steps, PASS/FAIL/BLOCKED, evidence files, logs, frame-time summary, memory and temperature. If a gameplay system is not implemented, mark its test BLOCKED; do not replace it with a mock success.

## Current status
All ten flight-system tests are pending. The repository contains an interactive 2D flight view, manual and autopilot controls, staged ascent, orbital insertion, deorbit/entry/landing guidance, flight snapshots and a configured Android export workflow. Physical-device testing must wait for a successfully exported APK and the relevant gameplay systems to reach their acceptance gates.
