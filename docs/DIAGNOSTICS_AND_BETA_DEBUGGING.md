# Diagnostics and Beta Debugging

**Purpose:** produce compact, privacy-conscious evidence for diagnosing Android shell and Godot flight-test issues.

## Native Android title-screen app

The Kotlin app stores its logs privately in its own application sandbox:

- `session.txt` — app/package version, session ID, UTC start time, Android release/API level, device manufacturer/model/ABI, heap limit and process uptime
- `events.txt` — structured lifecycle and UI actions
- `errors.txt` — exceptions, messages and full stack traces
- `debug.txt` — combined event breadcrumbs, runtime snapshots, thread names and elapsed process time

All records use UTC timestamps and a per-launch SESSION_ID. Each file is capped at 512 KiB with old records trimmed. Logging is best-effort and has no network upload. The logger deliberately avoids location, contacts, account identifiers and message content.

On the title screen, **OPEN ERROR LOG IN FILES** opens Android's document picker so the user can save `errors.txt`; after saving, Android offers an app to view the text file. The **Diagnostics & logs** menu can export any individual log or share a combined report. Exporting is always user-initiated.

## Godot flight-test app

The standalone Godot flight-test APK has a separate Android package and cannot read the Kotlin app's private files. Its flight recorder writes `user://flight_debug.log` in the Godot app's private user-data directory.

The recorder writes:
- One sample per second: UTC, altitude, speed, vertical speed, current mass, propellant, throttle, thrust, running-engine count, control mode, autopilot phase, air density, Mach, dynamic pressure, peak max-Q, target miss distance, attitude, angular rates, individual flap angles, individual engine gimbal angles, wind speed, FPS and static memory use
- Event breadcrumbs when the autopilot phase, control mode or running-engine count changes
- Godot version, OS/device model and session start time

The in-flight **COPY FLIGHT DEBUG LOG** control copies the report to the Android clipboard. Paste it into the project conversation when reporting a flight issue. The file is capped at approximately 1 MiB by starting a fresh log when it grows beyond the limit.

## Suggested beta additions

Prioritise these after the first on-device flight tests:

1. Flight recorder export/share that works directly from the Godot APK, ideally through a small Android native bridge to the Storage Access Framework.
2. Flight replay/telemetry graph for a single current test session (not a career-mode replay system).
3. Landing report: target miss distance, lateral/vertical touchdown speed, attitude error, remaining fuel and leg contact state.
4. Pause and simulation-rate controls for repeatable inspection; keep physics substeps stable when changing simulation rate.
5. Engine/flap/gimbal health and actuator saturation indicators.
6. Performance overlay with frame time, FPS, memory, thermal state where Android exposes it, and graphics preset.

Do not collect continuous high-frequency telemetry by default. One sample per second plus state-change events is sufficient for initial beta diagnostics; increase sampling only for a specific reproducible issue.
