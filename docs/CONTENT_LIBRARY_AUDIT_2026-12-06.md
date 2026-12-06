# Content-library audit and integration plan

**Audit date:** 6 December 2026  
**Repository:** `SelfBot2004/SpaceX-Starship-Sim-Test-Android`  
**Branch:** `phase/01-scale-and-asset-foundation`  
**Scope:** all machine-readable JSON catalogues under `data/`, their manifest and validator, the documented runtime boundary, and the Godot prototype architecture. This is a content/schema and repository-integration audit, not aerospace certification or physical-device acceptance testing.

## Executive finding

The repository has a useful and reasonably broad data foundation, but it is not yet a runtime content library. The original manifest and validator registered only the first ten data files. Four later catalogues were present in the tree but invisible to the manifest and therefore absent from automated validation: historical Ship variants, selectable vehicle profiles, the Starship location catalogue and dual capture systems.

This update registers those four catalogues, adds their record counts and cross-reference checks to the validator, and documents the complete content-library boundary. It does not claim that Godot loads these files. The existing prototype still uses a single prototype Ship configuration and its own simplified runtime logic.

## Catalogue inventory

| Catalogue | Current records | Purpose | Assessment |
|---|---:|---|---|
| Vehicle configurations | 22 | Historical prototypes, Ship/booster configurations, mixed-generation pairings and mission roles | Good foundation; IDs are not yet explicitly mapped to runtime profile IDs |
| Engine families | 4 | Early Raptor, pre-V3 Raptor, Raptor 3 and future placeholder | Good family-level abstraction; not detailed engine hardware/performance models |
| Launch sites | 3 | Starbase, Kennedy LC-39A and Cape Canaveral SLC-37 | Site-level structure; only Starbase currently contains nested facility records |
| Nested facility records | 7 | Pads, towers, integration and legacy test stands at Starbase | Useful initial inventory; Florida sites have no nested facility entries yet |
| Historical Ship variants | 8 | Starhopper, Mk1/Mk2, SN-series grouping and V1–V4 studies | Useful chronology; V4 is explicitly speculative; serial directory is not one record per article |
| Historical test-flight presets | 9 | Early hop and high-altitude test profiles | Useful scenario seeds; preset vehicle labels need to remain linked to historical article IDs |
| Runtime vehicle profiles | 11 | Selectable Ship, booster, HLS and Falcon-derived test geometry/roles | Valuable separation from configuration catalogue; no direct mesh/asset binding yet |
| Locations | 17 | Historic, operational-reference, simulated, manufacturing, test, landmark and splashdown destinations | Good variety and careful status labelling; incomplete scene coordinates and crosswalk to site/facility IDs |
| Capture systems | 2 | Wide Starship pair and narrow Falcon-derived pair | Strong constraints and test requirements; geometry remains estimated/incomplete |
| Flight/prototype records | 20 | SN8–SN15 and IFT-01–IFT-15 high-level event sequences | Useful chronology; event timelines are mostly sequence-only, not digitised numeric telemetry |
| Recovery profiles | 7 | Hop, ocean, tower catch, RTLS, divert and experimental ground landing | Good coverage; experimental profiles must remain visibly game-designed |
| Failure scenarios | 8 | Historical failure cases and explicitly game-designed propagation chains | Useful for scenario gameplay; inferred causes must not be presented as confirmed root causes |
| Orbital operations | Present | Tanker, depot, HLS and cryogenic transfer concepts | Good systems outline; needs operation state machines and quantitative resource/thermal models |
| Simulation systems | Present | GNC/autonomy, fidelity and mission-control event definitions | Good high-level contract; not yet connected to runtime modules |
| World schema | 4 slots | Exactly four independent persistent Worlds | Contract is clear; live save implementation currently covers a narrower object set |
| Shared data contract | 1 | SI units, evidence classes, coordinate frames and provenance sources | Strong foundation; per-record provenance and cross-file references need improvement |

The manifest now records all fourteen JSON content files. Its counts are validation targets, not claims that any catalogue is historically exhaustive.

## Cross-catalogue findings

### 1. Vehicle configuration vs runtime profile identity

The two catalogues are complementary, not duplicates:
- `vehicle_catalog.json` contains 22 engineering/configuration records such as `v1_ship`, `v1_booster`, `v2_ship`, `v3_ship`, provisional V4 entries and mission-role entries.
- `vehicle_profiles.json` contains 11 selectable runtime profiles such as `starship_v1_ship`, `super_heavy_v3_booster` and `starship_hls_lander`.

Their IDs are not interchangeable. Several profiles describe the same broad version as configuration entries but have no explicit `vehicle_catalog_id` link. Add that link where the relationship is one-to-one; use an explicit relationship type where a runtime profile aggregates, simplifies or combines multiple configuration records. Do not auto-match by display name.

### 2. Historical Ship chronology vs vehicle configurations

The historical Ship catalogue has eight broad variants and directories of Ship/booster articles. It overlaps conceptually with the configuration catalogue by design, but it is not a duplicate runtime vehicle list. The SN series is grouped and the numbered Ship articles are directory strings, not individual fully specified configurations. Do not spawn every directory entry as a unique, dimensionally verified vehicle. Create an individual article record only when a distinct configuration/history and adequate evidence exist.

### 3. Launch complexes vs location destinations

The three site records and seventeen location records serve different levels:
- A site is a complex or geographic facility grouping.
- A location is a selectable destination, landmark, activity area or mission-dependent recovery zone.

There are naming overlaps such as `kennedy_lc39a`, while Starbase pad/tower identifiers differ between catalogues. Add explicit `site_id` and, where applicable, `facility_id` references to location records. Do not assume the strings are a reliable crosswalk. Kennedy and Cape Canaveral site records currently have no nested facility records; their future Starship infrastructure must remain marked planned/simulated unless verified.

The location catalogue currently has descriptive regions and status labels but no complete coordinate, datum, scene-resource or spawn/interaction binding. It is not yet sufficient to instantiate every location as a navigable 3D destination. Mission-dependent ocean splashdown zones must remain dynamic regions rather than hard-coded single points.

### 4. Vehicle profile vs capture-system compatibility

The 11 vehicle profiles currently reference two capture-system IDs consistently:
- `starship_wide_pair` supports the Starship family.
- `falcon_narrow_pair` supports Falcon and the explicitly named Falcon simulation-test family.

The new validator checks that every non-null profile capture-system reference exists and that the profile family is listed as supported. It also checks that every declared supported family has at least one profile. This validates data consistency only; it does not validate real catch loads or physical feasibility.

The capture catalogue correctly calls for independent bays, profile-driven spacing, swept-volume checks, collision/contact-driven capture, load limits and abort behaviour. Some geometry remains null or estimated, including arm length. Keep those values unknown/estimated until supported by measured geometry and uncertainty bounds.

### 5. Flight history vs numeric telemetry

There are 20 flight/prototype records: five early high-altitude test records and IFT-01 through IFT-15. They provide useful stage-scoped event order and lessons. They are not yet a numerical telemetry database: most mission times remain null and the event records are sequence-only. Do not fabricate timestamps, attitude, engine commands, thrust histories or control-surface angles from sequence order.

Flight 15 is represented as a split outcome: Ship completed the orbital mission, deployed payload and achieved a tower catch; Super Heavy's boostback ended early after a reported low-fuel-mass alarm, then guidance aborted an off-corridor catch and diverted offshore. The available reporting does not establish the underlying cause of the alarm. Preserve that distinction in scenarios and UI.

### 6. Failure scenarios

The eight scenarios combine historical event references with deliberately game-designed propagation chains. This is appropriate for gameplay provided each scenario distinguishes:
- observed event,
- documented failure or public statement,
- inferred causal mechanism,
- game-designed fault injection.

A fault chain created for playability is not evidence that the real vehicle failed in that way. The SN10 case should retain the audit's distinction between observed touchdown/fire and an inferred intermediate leak/damage mechanism.

### 7. Evidence and licensing

The shared contract has a useful evidence vocabulary and a source register. The newer location and capture catalogues use a mix of global `source_urls` and per-record `evidence`, while vehicle profiles have evidence labels but lack consistent per-record source IDs. Global bibliography links are not enough to support every location or dimension.

Before runtime release, give each factual record stable source IDs, identify the exact field(s) supported by each source, record access/retrieval date and licence/redistribution status, and preserve uncertainty. A citation does not grant permission to redistribute third-party models, textures, telemetry or code.

## Runtime integration boundary

The repository's own README and data-package notes state that the JSON package is not loaded by the Android application. The Godot project is a separate prototype. The current runtime configuration is a single prototype Ship; the broader catalogues are not yet wired into vehicle selection or facility spawning.

The current tower-catch path is a critical mismatch with the content contract: the prototype's touchdown routine accepts coordinate-envelope conditions, snaps the Ship to a fixed position, zeros velocity and freezes the rigid body. The dual-capture contract explicitly requires actual rigid-body contact, relative-velocity and structural/load checks, and prohibits snap-to-position success. The content contract should be treated as the target specification; the prototype catch routine and its tests need replacement before a catch can be described as physically simulated.

The four-World save store is a useful foundation, but the current live state is narrower than the complete sandbox object graph. It currently saves a prototype Ship and associated state rather than all independently placed vehicles, facilities, payloads, damage, servicing, weather and orbital objects. Extend persistence object-by-object with migration and isolation tests.

## Changes made in this audit

1. Registered `historical_ship_catalog.json`, `vehicle_profiles.json`, `starship_location_catalog.json` and `dual_capture_systems.json` in `data/manifest.json`.
2. Added count checks for historical variants/presets, runtime profiles, locations, capture systems and nested facility records.
3. Extended `tools/validate_game_data.py` to validate new catalogue IDs, evidence vocabulary, capture-system references and family compatibility, historical preset vehicle references, and configuration pairing references.
4. Updated `data/README.md` to describe all catalogues, distinguish their scopes and state the runtime integration boundary.
5. Added this audit as the central content-library assessment.

## Recommended implementation sequence

### Phase A — make the content package a dependable contract
- Complete per-record provenance and evidence mapping.
- Add explicit crosswalks between configuration IDs, runtime profile IDs, historical article IDs, site IDs, facility IDs and location IDs.
- Add JSON Schema files for each catalogue (the current shared data contract is descriptive, not a full schema validator).
- Add validator tests for malformed fixtures, missing references, invalid evidence labels, duplicate IDs and manifest drift.
- Keep the validator in CI as a mandatory content gate.

### Phase B — runtime loader and content browser
- Implement a versioned Godot loader for `data/manifest.json` and every registered file.
- Parse into typed resources; fail safely on unknown schema versions and missing required references.
- Add a runtime content registry that exposes vehicles, profiles, engines, facilities, locations, recovery profiles, flight scenarios and orbital operations.
- Add a content browser/selection layer with status and evidence labels; planned/simulated facilities must be visually distinct from operational references.
- Keep unknown values null; the simulation may use separately labelled game-tuning defaults, never silently overwrite the research record.

### Phase C — instantiate the world from data
- Map location records to scene resources, coordinate frames, origin transforms, spawn points, interaction anchors and mission-dependent regions.
- Map site/facility records to modular 3D facility scenes and persistent facility state.
- Instantiate vehicles from runtime profiles with configuration links, mesh bounds, collision bounds, centre of mass, engine mounts, flap/catch-pin datums and camera framing.
- Make capture-system selection compatibility-driven and reject unsupported combinations before launch.

### Phase D — replace prototype catch and expand persistence
- Replace coordinate-envelope snap/freeze with physical contact detection, relative-velocity envelopes, collision filtering, contact impulses, structural limits, abort/divert and deterministic replay tests.
- Test wide/narrow bay separation, arm-to-arm and cross-bay interference, swept volumes, save/restore arm positions and simultaneous vehicle/control/camera use.
- Expand four-World persistence to all active sandbox objects using stable IDs, schema versions, transactional writes and migration tests.

### Phase E — flight-test and device validation
- Digitise telemetry only from traceable sources; retain raw extracted samples, extraction method, calibration, unit conversion, uncertainty and validation notes.
- Maintain the planned 40–80 automated flight-test runs as reproducible datasets, retaining raw telemetry/results and categorising playability and failure modes.
- Benchmark Mobile/Vulkan and Compatibility/OpenGL ES on the Galaxy A15; a successful CI build is not a physical-device test.

## Status discipline

The catalogue registration and static validation are repository changes. The runtime loader, content browser, data-driven spawning, contact-driven catch, complete sandbox persistence, numeric telemetry digitisation, 40–80 flight-test corpus and Galaxy A15 device testing remain planned/in development until implemented and tested. Do not promote a task to implemented, automated-tested, device-tested or released without its corresponding evidence.
