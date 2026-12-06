# Repository logic audit and bug-fix record

**Audit date:** 5 December 2026  
**Repository:** `SelfBot2004/SpaceX-Starship-Sim-Test-Android`  
**Scope:** Android application source, Gradle/manifest/CI, APK tooling, JSON content package, validator, master plan, engineering/research documents, source register, credits and diagnostics documentation.

This is a targeted repository-wide consistency and defect audit. It is not a formal aerospace validation, security certification, or physical-device acceptance test.

## 1. Confirmed defects corrected

| Area | Finding | Correction |
|---|---|---|
| APK version parser | The installed-package version regexes were over-escaped. They did not correctly interpret whitespace/digit classes in `dumpsys package` output. Missing metadata could be confused with an absent installation, weakening the pre-install downgrade check. | Corrected the regexes, separated “package absent” from “metadata missing”, and added unit tests. |
| Android SDK tool discovery | Build Tools directories were sorted lexicographically, so a numerically older version could be selected over a newer one. | Added numeric version ordering and regression coverage. |
| Diagnostic correlation | Events/errors accumulated across app launches but records had no session identifier; the session header was overwritten on every launch. | Added `SESSION_ID` to event/error records and append-only delimited session records to `session.txt`. |
| Diagnostic storage | A log write or directory-creation failure could interrupt app startup or a normal UI action. | Logger writes are now best-effort and must not block application startup or normal execution. |
| Diagnostic path | Documentation described `files/diagnostics/`, while the original implementation used `Context.getDir()` and created a differently named private directory. | Logger now writes to `files/diagnostics/`, matching the documented export location. |
| Diagnostic retention | Truncation used character count rather than file-byte count and could cut records at arbitrary character positions. | Retention now works from UTF-8 bytes and advances to a line boundary where possible; truncation is explicitly marked. |
| Log export | The pending filename could be lost if Android recreated the Activity while the document picker was open. | Pending export state is saved and restored with the Activity instance state. |
| Android backup/privacy | App backup was enabled while diagnostic files were stored in app-private files. | Automatic app backup is disabled for V1. A future save system needs explicit backup rules that exclude diagnostics but can preserve World saves. |
| Android 15 edge-to-edge and short landscape layouts | The app targets SDK 35 but did not apply system-bar/display-cutout insets, and the fixed-height title stack could overflow on shorter landscape viewports. | Added safe-area padding, a scroll fallback for the title content and a footer margin while allowing the background to fill the screen. |
| Credits dialog | Kotlin strings contained escaped backslash-n text rather than line-break escapes. | Replaced with actual newline escapes. |
| Title background | The code/comment described a central vignette, but the paint drew a uniform dark overlay across the entire background. | Replaced the flat overlay with a radial gradient. |
| Content validator | The initial validator did not check manifest count drift, engine-family references, parent-configuration references, or uniqueness across several catalog types. | Expanded validation to cover manifest paths/counts, engine and parent references, facility/catalog IDs and ordered flight-event indices. |
| Coordinate contract | The data contract named coordinate frames and handedness but did not fully define their axes or the ENU-to-render-frame conversion. | Added world/body axes and an explicit ENU-to-world transform. |

## 2. Research and documentation inconsistencies corrected

### Flight 15

The earlier research/data treated the intended two-stage catch profile as though the post-flight outcome were still unverified. Corroborated post-flight reporting now records the actual split result:

- Ship deployed 26 Starlink V3 satellites, completed its orbital return and was caught at Starbase.
- Super Heavy ended boostback early after a low-fuel-mass alarm was reported as an initial indication.
- Guidance detected that the booster was outside the expected catch corridor, automatically aborted the catch and diverted offshore; the booster was lost.
- The underlying cause of the low-fuel-mass alarm was still under investigation in the available reporting.

The JSON flight manifest, failure scenarios, flight-history analysis, telemetry database, engineering deep dive and official-source addendum now distinguish the Ship and booster outcomes. The alarm is not represented as a confirmed hardware root cause.

Post-flight sources:
- https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/
- https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt

The dedicated SpaceX mission page still contains stale pre-launch wording and is retained only as a planned-profile/timeline source, not as the sole evidence for the actual outcome.

### NASA HLS architecture

The March 2026 NASA OIG architecture (more than ten tanker flights, the earlier NRHO rendezvous sequence and the up-to-100-day loiter case) was being mixed with NASA's October 2026 revised Earth-orbit rendezvous architecture. The older details are now explicitly historical programme context. The October 2026 NASA update remains the current planning baseline in the project data.

The OIG's 12–24 day pad-turnover discussion is likewise labelled as a planning requirement for the earlier campaign, not a universal measured turnaround time.

### Missing historical Godot archive

The game plan described a prior `starship_flight_simulator_source.zip`, but the current repository tree contains no such archive. The plan now labels its contents as a historical description and requires recovery/inspection before reuse; the immediate path can instead be a clean Godot project.

### SN10 failure evidence classification

The data failure scenario previously labelled the entire SN10 hard-touchdown/fire chain as documented, even though the touchdown and subsequent fire are observed but the exact intervening damage/leak mechanism is not established. The scenario is now labelled `INFERRED`, with an explicit note separating the observations from the proposed causal mechanism; the flight-history table likewise marks residual leak/fire as possible rather than confirmed.

### Renderer decision

Some documents prematurely treated Godot 4 Compatibility as a settled production renderer while the later performance plan required testing both Mobile and Compatibility on the Galaxy A15 5G. The master plan, README and engineering deep dive now keep the renderer decision open until actual device benchmarking.

### Android V1 status and signing

The Android V1 document now lists the implemented diagnostics functions and explains the current backup policy. It also records an important CI limitation: GitHub-hosted runners are disposable, so the default debug signing key can change between builds. A stable private signing key must be configured securely before dependable in-place updates can be promised. Do not put a keystore or its password in the repository.

## 3. Validation added or run

- APK manager regression tests cover installed package version parsing, missing metadata handling and numeric Build Tools version ordering.
- The Android Actions workflow runs these tests before assembling the APK.
- The content validator checks the four-World invariant, source references, vehicle references, engine-family and parent-configuration references, evidence classes, duplicate catalog IDs, event ordering and manifest counts.
- The data validation workflow completed successfully after the SI-unit and SN10 evidence-classification updates (run `47510189128`, commit `85dddc624c61f0ad61ecfd3d6ae291898f760352`).
- Android build workflow `47509847404` completed successfully after the edge-to-edge safe-area and radial-gradient changes, including APK manager unit tests, APK assembly, package/signature verification and artifact publication. That artifact is `starship-flight-simulator-v1-debug-apk` (825,307 bytes), with SHA-256 `a2aa82bbd3ada79cb901d7a054c9ebb71d50349903ae868c438f64fe50c84e36`. A short-landscape scroll fallback was added in app commit `052cc039d3b6318d9054b4a8498d12abd759b09a`. Its first CI build exposed an incorrect Android layout-parameter class; the first correction in app commit `006957625af1d6f176326b17c0f657aabd00553e` still left references to the nonexistent nested constants. Those were corrected in app commit `4678f6343ba5b9fa097900d7c771f661a9151750`. The corrected responsive-layout source then built successfully in run `47510111758`: APK manager tests passed, Android APK assembly passed, package/signature verification passed and the artifact was published. The artifact is `starship-flight-simulator-v1-debug-apk` (825,493 bytes), SHA-256 `6eb1f217fa8a618f3c97ed4cd934b743e4c12e73904fb52669f759abac9304b9`. No app source has changed after the built app commit `4678f6343ba5b9fa097900d7c771f661a9151750`; subsequent commits are documentation/data-only.

## 4. Known limitations — not represented as fixed

1. **No integrated 3D simulator yet.** The repository still contains a native Kotlin title-screen application, not a Godot runtime. No vehicle physics, touch flight controls, Worlds, runtime JSON loader or simulation save system is implemented.
2. **No Galaxy A15 physical-device test.** CI builds and APK verification do not establish install, launch, touch usability, safe-area appearance, thermal behaviour or frame rate on the phone.
3. **Renderer remains undecided.** Benchmark Godot Mobile/Vulkan and Compatibility/OpenGL ES on the actual A15 before selecting the production renderer.
4. **Debug signing continuity is not guaranteed.** Until a stable CI signing identity is configured, a later debug APK may require uninstalling the previous build. Uninstalling deletes app-private data.
5. **Backup is disabled.** When persistent Worlds are implemented, add Android backup/restore rules for save data while excluding diagnostic logs.
6. **Telemetry is not yet a numeric flight database.** Most event records remain sequence-only, with `mission_time_s: null`. Do not infer exact timestamps, attitude, engine commands or control-surface angles from sequence order.
7. **Flight 15 booster root cause remains unresolved in the sources used.** The alarm and autonomous catch-abort sequence are recorded, but the underlying cause must remain unknown unless new evidence establishes it.
8. **The JSON package is not loaded by the Android app.** The validator checks content consistency; it does not prove that a future runtime loader will interpret every field correctly.
9. **No automated Kotlin UI/logger tests yet.** The current CI compiles the Android app; diagnostics and insets behaviour still need emulator/device testing.

## 5. Next engineering gates

1. Confirm the latest Android workflow after the final title-screen/insets changes.
2. Install the APK on the Galaxy A15 5G and test title-screen layout, Android system-bar safe areas, credits, log export, crash capture and restart/session correlation.
3. Configure a stable development signing identity securely before relying on in-place updates.
4. Establish the Godot 4 Android project and export pipeline, then benchmark Mobile versus Compatibility.
5. Implement and test the runtime content loader against the validated JSON package.
6. Implement exactly four isolated Worlds and transactional save/migration tests before building complex mission content.
7. Build the first small 3D vehicle/flight prototype; only then expand the flight model and autonomous two-stage recovery.

## 6. Audit policy

Keep confirmed facts, observed behaviour, estimates, inferred mechanisms, game-design choices and unknowns distinct. A successful CI build is not a physical-device test. A passing content validator is not a flight-physics validation. Do not mark a finding resolved until the corresponding code/data change is committed and the relevant test has passed.


## 7. Follow-up Git and Godot audit — 6 December 2026

**Authoritative branch:** `phase/01-scale-and-asset-foundation`  
**Reviewed HEAD before this audit's documentation updates:** `18be54804886cf4f48d657a898f22c29828c0006`  
**Repository tree:** 109 entries; recursive Git tree was complete (not truncated).  
**Relationship to main:** 287 commits ahead, 0 behind at the reviewed snapshot.  
**Branch protection:** GitHub branch metadata reported the branch as unprotected, with required checks disabled. Keep the development branch isolated and review before any merge to `main`.

### Recent Git history

The latest commits on the reviewed branch add, in order, separate wide/narrow capture systems, data-driven vehicle profiles, vehicle-selection/full-preview/route-planner requirements, and satellite/payload planning requirements. These are predominantly data/documentation foundations; they do not mean the corresponding runtime systems have been implemented.

Four pull requests remain open (#1, #3, #4 and #5); PR #5 is a draft flight-deck summary and the master plan explicitly says it is not the active development branch. PRs should be compared against the current phase branch before merging; do not merge old feature branches just because they contain earlier implementation work. PR #2 is closed. No open issues were returned by the repository issue search.

### Godot source architecture reviewed

- `godot/project.godot`: Godot 4.4.1 project, version 0.3.0-beta, Mobile renderer configured, 60 FPS cap, 60 Hz physics and 85% 3D render scale. Renderer choice remains provisional until Galaxy A15 measurements.
- `godot/scripts/main.gd`: main scene orchestration, procedural site/tower, HUD wiring, camera, World save/load and diagnostics. At approximately 1,333 lines it is a large central coordinator.
- `godot/scripts/flight_vehicle.gd`: one `RigidBody3D` Starship test vehicle, procedural/external visuals, atmospheric forces, engine and flap controls, simplified guidance, orbital experiment and persistence. At approximately 1,548 lines it contains several systems that should eventually be separated behind tested interfaces.
- `godot/scripts/flight_hud.gd`: programmatic HUD, flight controls, planner, menus, settings, World selection and camera/time-warp controls.
- `godot/scripts/world_store.gd`: four-slot checksummed JSON envelope, temporary write/readback, atomic rename and one same-slot backup. This is a useful foundation, but the live main scene currently persists one Ship plus its flight/environment/camera/site state, not the complete sandbox object graph.
- `godot/config/prototype_ship.json`: the active runtime configuration is a single prototype Ship profile; the broader catalogues are not yet wired to runtime selection.
- `godot/tests/`: flight-model, scene smoke, autopilot and World-store tests. These cover useful deterministic behaviours but do not establish physical catch loads, real-device touch ergonomics or flight-model fidelity.

### Confirmed implementation boundary

The current catch path in `_update_autopilot_touchdown()` computes pin and pad coordinate envelopes. When the conditions pass, it sets a fixed Ship position, zeros linear/angular velocity and freezes the rigid body. The chopstick pads have collision shapes, but this success path does not verify an actual physics contact event or calculate impulses/load transfer. The flight guide has been corrected to state this accurately. The catch test currently expects the snap/freeze behaviour and must be rewritten when the implementation changes.

The four-World store is implemented for the prototype's single active Ship and associated settings. Facility placement, multiple active vehicle instances, damage/repair, servicing, weather progression, payloads and orbital objects are not fully interactive/persisted.

The machine-readable `data/manifest.json` and `tools/validate_game_data.py` validate the original content-package files. The newer historical Ship catalogue, vehicle profiles, expanded Starship location catalogue and dual-capture-system catalogue are separate files not yet registered in the manifest/validator. The new satellite/payload catalogue described by the latest commits is not yet present as a data file. Extend manifest and validation before treating these catalogues as runtime-ready.

### CI and Android install path

- Godot prototype validation passed at commit `ed135279`, workflow run 251, including project import and the four Godot test scripts.
- Content validation passed at commit `3f23dd77`, workflow run 21.
- A standalone Godot ARM64 APK was previously exported and verified on feature branch commit `eff351fa`, workflow run 220. The artifact was approximately 37.9 MB and had 14-day retention.
- The Godot Android APK workflow has now been updated to run on `main` and `phase/**` pushes and pull requests, and to run the same four headless test suites before export.
- Development-branch APK workflow run `47598524550` completed successfully for commit `f099b2b`. Project import, flight-model, scene smoke, autopilot and four-World persistence tests passed; ARM64 export, package/signature verification and artifact publication passed. The artifact is `starship-flight-test-android-arm64-beta` (37,891,387 bytes), GitHub artifact SHA-256 `0793d9f3f62e683a717a4fa1947662aff2d372aa6627224e12d9661e67536799`, expiring 20 December 2026. Physical-device installation remains outstanding.
- Standalone Godot APK identity: `com.selfbot.starshipflightsimulator.flighttest`, version `0.3.0-beta`, versionCode 3, ARM64 only. Kotlin V1 identity: `com.selfbot.starshipflightsimulator`. These are separate applications.
- The Godot Android workflow generates a fresh debug keystore per run. In-place updates between runs are not guaranteed until a stable development signing identity is configured securely. Never store signing keys/passwords in Git.
- The APK export workflow and physical Galaxy A15 install/test remain separate gates.

### Follow-up priorities

1. Install the verified artifact on the Galaxy A15 and record the first device smoke test.
2. Replace the catch coordinate-envelope snap/freeze routine with actual contact-driven physics and update the tests.
3. Register all current Phase 1 catalogues in the manifest and validator; add the satellite/payload catalogue only when its schema and evidence fields are defined.
4. Implement a runtime data loader and connect vehicle/facility profiles to runtime instances.
5. Add the independent Super Heavy rigid body, staging and two-stage recovery only after the solo-Ship path and test/build loop are repeatable.
6. Expand World persistence object-by-object with migration and four-slot isolation tests.
