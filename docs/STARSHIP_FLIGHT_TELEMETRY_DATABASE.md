# Starship Flight Telemetry and Autonomous Flight Reconstruction Database

**Project:** Starship Flight Simulator  
**Research baseline:** 5 December 2026  
**Status:** Development reference; initial source index and reconstruction specification.

> This document does not claim that SpaceX has released its internal flight-computer data. Public timelines, visible telemetry, imagery and flight reports support partial reconstruction. Exact internal guidance laws, high-rate state histories and actuator commands are generally not public. Unknown values must remain unknown or be explicitly estimated.

## 1. Purpose

Build a structured, versioned dataset for Starship and Super Heavy test flights. It will support:

- Historical mission profiles as engineering reference scenarios (not a player-facing replay mode).
- Reconstruction of position, velocity, attitude and major manoeuvre phases where evidence permits.
- Engine start, shutdown, relight and cutoff event sequencing.
- Visible aerodynamic control-surface behaviour, including flap movement where measurable.
- Autonomous boostback, entry, belly-flop, flip, landing-burn, splashdown and tower-catch development.
- Fault injection, off-nominal recovery and regression testing.
- Comparison of historical vehicles with player-modified sandbox configurations.

The database is a research reference, not an executable autopilot and not a substitute for the simulator's physics model.

## 2. Evidence and confidence policy

Every datum must have a source, time basis, unit, confidence class and, where possible, an uncertainty interval.

| Label | Meaning |
|---|---|
| PRIMARY_PUBLISHED | Explicitly published by SpaceX, FAA, NASA or another responsible primary authority |
| DIRECTLY_OBSERVED | Visible in attributable footage, imagery or published telemetry |
| MACHINE_EXTRACTED | Extracted from telemetry graphics using OCR/computer vision; requires validation |
| RECONSTRUCTED | Calculated from observations using stated geometry, physics or numerical methods |
| ESTIMATED | Approximation where evidence is incomplete; never present as fact |
| INFERRED | Interpretation supported by evidence but not explicitly stated |
| UNKNOWN | No defensible public value located; leave null |

Confidence and importance are separate. A critical event can still have uncertain timing.

### Time conventions

- Store mission elapsed time as seconds from liftoff.
- Store UTC timestamps separately when reliably sourced.
- Preserve source precision. Do not add false millisecond precision to approximate event times.
- Distinguish planned timeline, webcast callout, observed event and post-flight report.
- For estimates, store an interval or uncertainty rather than a falsely exact timestamp.
- Never combine a planned mission timeline with an actual flight timeline without labelling the difference.

### Units and coordinate conventions

- Use SI internally: metres, seconds, kilograms, newtons, pascals, kelvin and radians.
- Preserve source units alongside converted values when transcribing.
- Define a single project coordinate convention before importing trajectories. Earth-centred inertial, Earth-centred Earth-fixed, local ENU/NED and vehicle body axes must not be mixed.
- Store attitude as a documented quaternion or explicitly defined Euler convention, including axis order, handedness and reference frame.
- Store latitude/longitude/altitude with datum and altitude type (ellipsoid, geoid/MSL or source-reported).
- Store flap angles with a defined hinge reference, zero position and sign convention.

## 3. Public data sources and limitations

### SpaceX flight reports and webcast footage

Primary sources for published mission objectives, event timelines, configuration statements, engine events and outcomes.

- Flight archive: https://www.spacex.com/launches/
- Flight 5: https://www.spacex.com/launches/starship-flight-5/
- Flight 6 official video/report: https://www.youtube.com/watch?v=CMGiNKcVSek
- Flight 13: https://www.spacex.com/launches/starship-flight-13
- Flight 14: https://www.spacex.com/launches/starship-flight-14
- Updates: https://www.spacex.com/updates

Limitations: public timelines are sparse compared with a flight data recorder; webcast overlays show selected telemetry, not every sensor; camera cuts, lens distortion, perspective, compression and occlusion complicate visual measurements. A webcast callout may not be the exact instant of an internal command or state transition.

### APOGEE – Starship Flight Profiles

https://apogee.davidtphung.com/

A third-party reconstruction covering Starship flights and stages. Useful for cross-checking event sequences, plotted paths and estimated timelines.

Limitations: it is not SpaceX telemetry; some events and values are estimated or inferred. Preserve its provenance and confidence notes. Verify important values against primary sources before using them as hard validation targets.

### Starship telemetry OCR project

https://github.com/osajus/starship_telemetry

A public project extracting telemetry displayed in early Starship test videos using OCR and exporting CSV.

Potential use: recover displayed altitude, velocity or other values at sampled frames and build time series from webcast overlays.

Limitations: OCR, frame alignment and time alignment errors are possible; extracted values are not independently validated. Preserve raw OCR output, frame number, video timestamp and manually corrected value separately.

### Government and technical sources

- USTRANSCOM FOIA high-altitude test summary: https://www.ustranscom.mil/foia/docs/USTRANSCOM%20update--SpaceX___Redacted.pdf
- NASA OIG HLS report: https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf
- FAA Starship documents: https://www.faa.gov/space/stakeholder_engagement

These sources are useful for mishap findings, programme context and operational constraints. They do not provide a complete high-rate flight telemetry stream.

## 4. What can and cannot be reconstructed

| Parameter | Public evidence outlook | Treatment |
|---|---|---|
| Major event sequence | Often good | Record event and source |
| Mission elapsed time | Often good at event level | Preserve approximate precision |
| Altitude and speed | Sometimes visible in webcast overlays | Extract and validate samples |
| Ground track / trajectory | Broadly reconstructable | Store reconstructed path with uncertainty |
| Stage separation | Usually well documented | Record event and observed geometry |
| Engine start/shutdown events | Some published or visible | Per-engine only when identifiable |
| Individual engine thrust history | Generally unavailable | Model-derived only; never label measured |
| Full attitude history | Incomplete | Reconstruct only where camera geometry supports it |
| Angular velocity | Rarely published directly | Estimate from attitude samples with uncertainty |
| Flap deflection | Sometimes visually observable | Frame-based estimate with camera notes |
| Internal actuator commands | Not public | Unknown |
| Flight-computer control law | Proprietary/not public | Develop original game controller |
| Sensor noise / estimator state | Not public | Simulator design parameters, not historical facts |
| Catch-system criteria | Some public descriptions; full logic unavailable | Build an original plausible interlock model |

The objective is not to reverse-engineer proprietary software. It is to reproduce observable vehicle behaviour credibly with an independently designed simulation.

## 5. Initial historical flight reference index

This is an index of useful reference cases, not a claim that every flight has already been digitised. Add time-series data flight-by-flight after source inspection.

### Starhopper and SN-series high-altitude programme

**Starhopper:** early low-altitude Raptor-powered test article. Useful for basic vertical flight, thrust response, attitude control and low-altitude landing behaviour. Treat its geometry and mass properties as prototype-specific.

**SN5 and SN6:** single-engine low-altitude hops. Useful for simple vertical ascent/descent, throttle response and landing control. Do not apply later multi-engine landing logic to these vehicles.

**SN8:** first high-altitude prototype flight with the major belly-flop/flip profile; reached approximately 12.5 km in commonly reported accounts. Landing loss was associated with insufficient fuel header-tank pressure and engine underperformance during the landing burn. Simulation case: header-tank pressure, feed system, thrust shortfall and landing-burn margin.

**SN9:** high-altitude belly-flop and flip profile. Landing failed after an engine did not successfully reignite for the landing burn. Simulation case: relight availability and asymmetric thrust.

**SN10:** completed its landing sequence but touched down hard; vehicle was subsequently lost in a post-landing fire. Simulation case: touchdown velocity, structural response and delayed post-landing failure.

**SN11:** lost during landing sequence following an engine hard-start. USTRANSCOM summary attributes the hard-start to a small in-flight fire that damaged engine-controller avionics. Simulation case: fire-to-avionics fault propagation and engine-start failure.

**SN15:** first successful high-altitude prototype soft landing. Key successful belly-flop, flip, relight and touchdown reference.

Sources:
- USTRANSCOM high-altitude test summary: https://www.ustranscom.mil/foia/docs/USTRANSCOM%20update--SpaceX___Redacted.pdf
- NASA HEO Committee report (includes SN8/SN15 imagery): https://www.nasa.gov/wp-content/uploads/2023/07/heo-committee-report-january-2023-final.pdf

### Integrated flights 1–6

**Flight 1:** first integrated Starship/Super Heavy flight. Useful for staging, vehicle/pad interaction, early ascent failure chains and flight termination context; not a successful recovery reference.

**Flight 2:** hot staging demonstrated. Useful for event sequencing and separation dynamics; booster and Ship were lost, so it is not a recovery reference.

**Flight 3:** included an in-space propellant-transfer demonstration between tanks within Starship. Useful for cryogenic transfer system design, not proof of a complete operational depot-transfer architecture.

**Flight 4:** first successful controlled ocean splashdowns of both stages. Major reference for independent booster and Ship descent, landing-burn and water-contact profiles.

**Flight 5:** first successful Super Heavy tower catch. Booster completed ascent, separation, boostback, coast and landing burn before being caught. Ship completed controlled reentry, flip, landing burn and Indian Ocean splashdown. SpaceX states thousands of vehicle and pad criteria had to be met before the catch attempt. Primary source: https://www.spacex.com/launches/starship-flight-5/

**Flight 6:** booster began return-to-launch-site boostback, but automated health checks of critical tower hardware triggered a catch abort. Booster performed a pre-planned divert and soft-splashed down in the Gulf of Mexico. Ship performed an in-space single-engine relight demonstration, then reentry, flip, landing burn and soft splashdown in the Indian Ocean. Key case: recovery decision logic must consider tower readiness and divert to a safe alternate zone. Primary source: https://www.youtube.com/watch?v=CMGiNKcVSek

### Later integrated flights

Flights 7–11 introduced the next Ship generation and further developed booster/Ship systems. Use the existing vehicle-development and failure-analysis research documents as configuration and mishap cross-references. Each flight still needs its own sourced event record before detailed telemetry is entered.

**Flight 12:** first V3 / Raptor 3 and Pad 2 flight according to the project's current research baseline. Useful for V3 propulsion, revised vehicle systems, engine-out behaviour and Ship atmospheric guidance. Verify each event against the official flight report before adding numeric profile data.

**Flight 13:** second V3 flight. SpaceX reported a modified booster directional-flip and engine-start sequence designed to be more robust to timing variability. Booster completed the high-thrust portion of boostback with all 33 Raptor 3 engines before the burn ended early. Ship used its four flaps to guide toward a pre-planned Indian Ocean splashdown zone, relit three engines and completed a landing flip and soft splashdown. Excellent reference for booster flip sequencing and Ship flap-guided atmospheric trajectory. Primary source: https://www.spacex.com/launches/starship-flight-13

**Flight 14:** first orbital Starship flight and first meaningful payload delivery, according to SpaceX. Booster had one engine shutdown during ascent; 31 of 33 planned engines relit for boostback. SpaceX described the boostback as intentionally using remaining LOX to test booster performance limits ahead of future return-to-launch-site missions. Do not misclassify an intentional experimental trajectory as a failed tower catch attempt. Primary source: https://www.spacex.com/launches/starship-flight-14

**Flight 15:** the Ship deployed 26 Starlink V3 satellites and completed the first Starship upper-stage tower catch at Starbase. The booster ended boostback early after a low-fuel-mass alarm was reported as an initial indication; guidance then correctly aborted the catch after detecting an off-corridor state and diverted the booster offshore, where it was lost. The low-fuel alarm's underlying cause remained under investigation in available reporting. Preserve this as a distinct two-stage outcome. The SpaceX mission page contains stale prelaunch wording; corroborate actual outcomes with post-flight coverage. Sources: https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/ and https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt.

## 6. Reconstruction work packages

### WP-1: Source collection and evidence ledger
For every flight collect the official SpaceX launch page, webcast/video, FAA mishap findings where applicable, government/technical reports and corroborating secondary sources. Record publisher, publication date, access date, claim supported, source type and confidence.

### WP-2: Event timeline
Record liftoff, Max Q, MECO, hot-stage ignition/separation, booster flip, boostback start/end, landing-burn start/end, Ship cutoff/coast/relight/deorbit, entry, transonic/subsonic milestones, belly-flop, landing flip, engine transitions, splashdown/catch, aborts, diverts and anomalies. Identify stage and whether the event is commanded, observed or inferred.

### WP-3: Telemetry digitisation
Extract webcast overlays frame-by-frame. Preserve original frame number and video timestamp. Store raw OCR separately from corrected data. Manually inspect critical samples, estimate uncertainty and sample rate, and mark interpolation across gaps explicitly.

### WP-4: Photogrammetry and attitude reconstruction
Calibrate camera geometry where possible. Track visible vehicle landmarks. Estimate pitch, yaw and roll only where camera pose and vehicle geometry support it. Record camera cuts, zoom, lens distortion and perspective uncertainty. Track visible flap positions relative to defined hinge/chord references. Derive angular rates only from sufficiently dense attitude samples. Never infer an exact actuator command from a visible flap angle.

### WP-5: Dynamics reconstruction
Compare observed trajectory against vehicle mass and propellant mass, engine configuration and plausible thrust envelopes, atmospheric density and wind assumptions, aerodynamic coefficients and control-surface effectiveness, gravity/Earth rotation, and staging/separation conditions. A fitted trajectory is an estimate, not direct telemetry. Record model version and assumptions.

### WP-6: Autonomous controller validation
Build scenario tests for ascent guidance and engine-out handling; hot-staging and independent stage control; booster directional flip and boostback; return-to-launch-site guidance; tower-readiness interlock and divert; atmospheric entry and flap control; belly-flop stability; landing flip and engine relight; thrust asymmetry; ocean splashdown; and tower-catch alignment/contact.

Historical data validates observable outcomes and event timing. The game's controller must be independently designed.

## 7. Recommended data model

Use versioned machine-readable JSON or CSV as the authoritative data source; Markdown explains methodology and links to datasets.

Suggested future layout:
- data/flight_profiles/manifest.json
- data/flight_profiles/sn08/ship_events.json
- data/flight_profiles/ift05/booster_events.json
- data/flight_profiles/ift05/ship_events.json
- data/flight_profiles/ift06/booster_events.json
- data/flight_profiles/ift06/ship_events.json
- data/flight_profiles/ift13/booster_events.json
- data/flight_profiles/ift13/ship_events.json

Example event record:

~~~json
{
  "schema_version": 1,
  "flight_id": "IFT-06",
  "vehicle_configuration_id": "v1_reference",
  "stage": "super_heavy",
  "mission_time_s": null,
  "event_id": "catch_abort",
  "event_name": "Tower catch attempt aborted",
  "event_class": "recovery_decision",
  "value": null,
  "unit": null,
  "confidence": "PRIMARY_PUBLISHED",
  "time_precision": "approximate",
  "source_ids": ["spacex_ift06_video"],
  "notes": "Tower hardware health checks triggered an abort; booster diverted to Gulf of Mexico splashdown."
}
~~~

Example sampled telemetry record:

~~~json
{
  "schema_version": 1,
  "flight_id": "IFT-06",
  "stage": "ship",
  "mission_time_s": null,
  "video_id": "official_webcast",
  "video_timestamp_s": null,
  "frame_number": null,
  "state": {
    "altitude_m": null,
    "velocity_m_s": null,
    "latitude_deg": null,
    "longitude_deg": null,
    "attitude_quaternion": null,
    "angular_velocity_rad_s": null
  },
  "control_surfaces": {
    "forward_left_flap_rad": null,
    "forward_right_flap_rad": null,
    "aft_left_flap_rad": null,
    "aft_right_flap_rad": null
  },
  "engines": [],
  "confidence": "UNKNOWN",
  "method": null,
  "uncertainty": null,
  "source_ids": []
}
~~~

Null means unknown/not digitised, not zero. Use stable engine identifiers only when sources support identifying an engine. If only a count of engines shutting down is known, store the count and leave individual identities unknown.

## 8. Applying data to the simulator

### Historical and custom configurations
Historical records preserve the known engine layout, tank arrangement, aerodynamic surfaces, mass properties and flight-control capabilities of the relevant test vehicle. Custom sandbox modifications create a new configuration identity. Adding engines, increasing tank volume, changing header tanks, moving control surfaces or upgrading avionics must change the simulated vehicle model and controller inputs; it must not overwrite the historical reference.

### Configuration-aware autonomous flight
The autopilot must use the actual configuration: engine count/location/type/thrust envelope/gimbal limits/restart capability; propellant capacity/reserves/tank pressure/feed limits; mass/inertia/centre-of-gravity movement; flap geometry/hinge limits/actuator speed/failure state; grid-fin authority; thermal-protection condition; sensor availability and navigation quality.

### Independent recovery choices
Support return-to-launch-site and tower catch, planned ocean splashdown, alternate ocean divert after catch abort, and custom landing targets when vehicle hardware and scenario allow. Booster and Ship choose and execute their own recovery plans. Tower catch is conditional on tower readiness, vehicle health, trajectory, alignment, velocity and interface compatibility.

### Performance architecture
Rendering can be reduced or disabled for off-screen vehicles, but an active returning stage must continue required physics, guidance, propulsion, fault handling and navigation. Do not reduce critical landing simulation to a scripted animation or teleport. Use fixed-step simulation and reproducible test scenarios where practical.

## 9. Validation metrics

Every autonomous test should log:
- Position and velocity error against the reference profile.
- Attitude and angular-rate error where reference data exists.
- Event timing error and source uncertainty.
- Engine start/stop timing and engine-out response.
- Propellant consumed and landing reserve.
- Peak dynamic pressure, heating estimate and structural loads.
- Flap command versus simulated flap response.
- Landing/catch position error, lateral and vertical velocity, and attitude.
- Tower-relative alignment and catch-interface clearance.
- Failure reason and fault-propagation chain.

Do not score the controller against unknown proprietary values. Validate observable trajectory and outcomes, then use engineering constraints and sensitivity studies for unobservable internals.

## 10. Development order

1. Create schema, source ledger and flight manifest.
2. Digitise SN8–SN15 high-altitude event timelines.
3. Build Flight 4–6 booster and Ship timelines, including Flight 6 catch abort/divert.
4. Add Flight 7–11 events and configuration differences.
5. Add Flight 12–15 V3 profiles, verifying post-flight outcomes.
6. Extract selected telemetry-overlay samples from available footage.
7. Reconstruct attitude and flap motion for well-observed manoeuvres.
8. Fit and validate trajectory models.
9. Use reference cases to tune and regression-test independent GNC/autopilot.
10. Expand coverage only when source quality supports it.

## 11. Immediate implementation priority

Start with a small, defensible reference dataset rather than trying to populate every possible parameter for every flight.

Recommended first cases:
- SN8: header-tank pressure / landing-thrust shortfall.
- SN9: engine relight failure.
- SN10: hard touchdown and post-landing fire.
- SN11: fire-damaged engine-controller avionics / hard start.
- SN15: successful high-altitude landing.
- Flight 5: booster catch and Ship ocean splashdown.
- Flight 6: automated catch abort, booster divert and Ship splashdown.
- Flight 13: modified booster flip/boostback sequencing and Ship flap-guided descent.

**No exact internal SpaceX control laws, per-engine command traces or high-rate flight-recorder data are assumed to be public.** The database must grow from traceable evidence and explicit reconstruction, not invented precision.

## 12. Source register

1. SpaceX, Starship's Fifth Flight Test: https://www.spacex.com/launches/starship-flight-5/
2. SpaceX, Starship Flight 6 official video/description: https://www.youtube.com/watch?v=CMGiNKcVSek
3. SpaceX, Starship's Thirteenth Flight Test: https://www.spacex.com/launches/starship-flight-13
4. SpaceX, Starship Flight 14: https://www.spacex.com/launches/starship-flight-14
5. SpaceX, Starship updates: https://www.spacex.com/updates
6. USTRANSCOM FOIA, Summary of Starship High-Altitude Tests: https://www.ustranscom.mil/foia/docs/USTRANSCOM%20update--SpaceX___Redacted.pdf
7. NASA OIG, NASA's Management of the Human Landing System Contracts (IG-26-004): https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf
8. NASA HEO Committee Report, January 2023: https://www.nasa.gov/wp-content/uploads/2023/07/heo-committee-report-january-2023-final.pdf
9. APOGEE, Starship Flight Profiles (third-party reconstruction): https://apogee.davidtphung.com/
10. osajus, Starship Telemetry OCR project: https://github.com/osajus/starship_telemetry

Recheck source register entries when expanding the database. Add publication dates, page/section references and access dates to individual evidence-ledger records.

## 13. Machine-readable implementation package

The research has been converted into initial structured content under the repository's `data/` directory:

- `data/manifest.json` — package index and initial record counts.
- `data/schemas/data_contract.json` — evidence classes, SI conventions, coordinate conventions and source register.
- `data/vehicles/vehicle_catalog.json` — prototype, V1/V2/V3, provisional V4 and HLS/tanker/depot roles.
- `data/engines/engine_catalog.json` — early Raptor, pre-V3 Raptor, Raptor 3 and future placeholder definitions.
- `data/facilities/launch_complexes.json` — Starbase, two existing tower references, provisional Tower 3, legacy test stands, LC-39A and SLC-37.
- `data/recovery/recovery_profiles.json` — prototype hops, ship/booster ocean returns, tower catches and catch-abort diverts.
- `data/flight_profiles/flight_manifest.json` — SN8–SN15 and IFT-01–IFT-15 high-level event/outcome records.
- `data/failures/failure_scenarios.json` — documented failure cases and clearly marked game-design fault chains.
- `data/orbital/orbital_operations.json` — current NASA HLS architecture and cryogenic transfer stages.
- `data/worlds/world_schema.json` — exactly four isolated persistent Worlds.
- `data/simulation/simulation_systems.json` — GNC modes, independent stage autonomy, rendering/simulation separation and mission-control event groups.

Run `python tools/validate_game_data.py` from the repository root to validate JSON structure and cross-references. The package is not yet connected to the Android app. Detailed numerical flight telemetry remains a future extraction task; no proprietary control commands or fabricated sample values are included.

