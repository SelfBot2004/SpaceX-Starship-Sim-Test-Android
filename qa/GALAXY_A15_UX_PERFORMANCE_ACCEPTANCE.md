# Galaxy A15 5G — usability, Android integration and performance acceptance

**Scope:** Physical-device QA for Asterion Launch Simulator on the user's Samsung Galaxy A15 5G, model family SM-A156U1/DS.  
**Target hardware:** MediaTek Dimensity 6100+ (2× Cortex-A76 + 6× Cortex-A55), Mali-G57 MC2 GPU, 4 GB RAM, 128 GB storage.  
**Display target:** Portrait; device panel is nominally 6.5-inch FHD+ (1080 × 2340) with a centred front-camera cutout and up to 90 Hz refresh. The Godot project renders a 720 × 1280 logical viewport; QA must verify real-device scaling, density and usable insets rather than assuming logical pixels equal physical pixels.  
**Navigation:** Test both Android gesture navigation and 3-button navigation. The active mode is an OS/user setting and must be recorded for every run.  
**Status:** TEST PLAN — no result is implied until executed on the exact APK and physical device.

## 1. Rules of evidence

A device test is PASS only when run on the physical SM-A156U1/DS and attached to the exact APK SHA-256. Record Android version/build, One UI version, display refresh setting, navigation mode, display/font scaling, battery state, free storage, app version, APK SHA-256, test steps, outcome and evidence. Include screenshots or recordings for visual/input tests and app/system logs for failures.

Use PASS, FAIL, BLOCKED or NOT APPLICABLE. A missing feature is BLOCKED, not PASS. CI, headless Godot, emulator, static analysis and a successful APK export do not count as physical-device validation. Repeat failures at least twice after a clean relaunch; preserve the first failure evidence.

Test on a cool device first, then repeat the performance/thermal run after sustained play. Do not compare runs with materially different battery saver, refresh-rate, brightness or background-app conditions without recording the difference.

## 2. Device setup and baseline capture

Before each acceptance cycle:
- Confirm model in Android Settings and record the full model identifier (expected SM-A156U1/DS); record Android and One UI versions.
- Record display resolution/refresh setting, font size, screen zoom, brightness, orientation lock and whether adaptive brightness is enabled.
- Record whether navigation is **Swipe gestures** or **Buttons**. For button mode, record whether the navigation bar is gesture-hint/transparent or opaque if configurable.
- Record battery percentage, charging state, battery saver state, device temperature if exposed, free internal storage and whether other apps are active.
- Enable developer diagnostics only where needed; do not change animation scales or force GPU settings for the baseline run.
- Install from a clean state for first-install tests. Keep a separate upgrade path for update tests.

## 3. Display cutout, safe areas and system navigation

The Galaxy A15 has a centred front-camera cutout at the top of the display. The exact status-bar/cutout and navigation insets must be read from Android at runtime; do not hard-code assumed pixel heights.

| ID | Scenario | Steps and acceptance criteria | Evidence |
|---|---|---|---|
| NAV-01 | Top cutout/status bar | Cold-launch and inspect the title, telemetry, menus and topmost controls. No text, icons, touch targets or critical HUD data may sit under the camera cutout or status bar. | Full-screen screenshot with bounds annotated |
| NAV-02 | Bottom safe area | Inspect lowest buttons, sliders and scroll content with gesture navigation and 3-button navigation. Nothing essential may sit behind the gesture handle or navigation bar. | Screenshot per navigation mode |
| NAV-03 | Gesture Home | Start a flight, swipe up using the system Home gesture, wait, then return from Recents. OS navigation must work; the app must resume without losing/corrupting flight state or duplicating simulation time. | Screen recording, lifecycle log |
| NAV-04 | Gesture Back | Use edge-swipe Back from both left and right edges where supported. It must not be swallowed by a game control or unexpectedly reset/exit an active flight. Any exit confirmation must be clear. | Screen recording |
| NAV-05 | Gesture conflict | Drag sliders and interact with controls near both screen edges and bottom corners. Normal app input must work without triggering Home/Back; system gestures must remain accessible. | Touch recording/log |
| NAV-06 | Three-button Home | Repeat active-flight Home/resume using the visible Home button. It must behave equivalently to gesture Home. | Screen recording |
| NAV-07 | Three-button Back/Recents | Test Back and Recents buttons. Back must not cause accidental destructive action; Recents return must restore the correct screen and state. | Screen recording |
| NAV-08 | Rotation and interruption | Keep portrait as the supported layout. Rotate device if auto-rotate is enabled, lock/unlock, receive a notification, open notification shade and return. No stretched UI, dead controls or state corruption. | Before/after screenshots, logs |
| NAV-09 | Immersive/fullscreen behaviour | If immersive mode is used, verify status/navigation bars can be revealed using the expected system gesture and do not trap the user. Prefer correct inset handling over hiding system UI unnecessarily. | Screen recording |
| NAV-10 | Display scaling | Repeat key screens at default and one larger font/display-size setting. Text must remain legible, not overlap, clip or make controls unreachable. | Screenshots and settings |

**Navigation pass condition:** Both navigation modes remain usable. App controls never impersonate Android Home/Back buttons. Home/Recents background the app; they do not reset a flight. Back behaviour is predictable and non-destructive. Insets are derived from the actual device/window configuration.

## 4. UI clarity and usability

Evaluate without coaching the tester. Give the tester a task, not instructions about which control to press. Record hesitation, wrong turns, repeated taps and any need to guess.

| ID | Scenario | Acceptance criteria |
|---|---|---|
| UX-01 | First launch comprehension | Within 15 seconds, tester can identify what the app does, where to start and how to begin a basic flight without external explanation. |
| UX-02 | Main navigation and screen hierarchy | Main menu, settings, vehicle selection, launch configuration, flight and pause/exit states have clear names and consistent navigation. No dead-end screen. |
| UX-03 | Control naming | IGNITE, FLIGHT PLAN, AUTOPILOT, HOT STAGE, SEPARATE, SHIP ENTRY, BOOSTER RETURN, ENGINE OUT, SAVE/LOAD and RESET are understandable in context. Ambiguous or specialist terms have concise help/tooltips. |
| UX-04 | Primary vs destructive actions | Start/ignite and routine actions are visually distinct from RESET, load-overwrite and exit. Destructive actions require confirmation or a safe undo path. |
| UX-05 | Feedback | Every tap produces immediate visible feedback: pressed/disabled/loading state, status message or value change. No button appears active but silently does nothing. |
| UX-06 | Disabled/inapplicable actions | Controls unavailable for the selected vehicle/profile or current flight phase are visibly disabled or explain why they cannot run. No misleading success message. |
| UX-07 | Readability | Text, telemetry, units, contrast and status colours remain readable at normal viewing distance in typical indoor lighting. Do not rely on colour alone to convey state. |
| UX-08 | Layout density | No overlapping panels, clipped labels, hidden controls or excessive scrolling to reach a critical flight action. Scroll position remains predictable. |
| UX-09 | Reachability | Primary actions and frequent sliders are reachable one-handed where practical; no critical target is placed flush against an edge or system gesture region. |
| UX-10 | Touch target size | Important buttons should target at least 48 × 48 dp, with spacing sufficient to avoid adjacent accidental taps. Sliders have a usable thumb/track and can be adjusted precisely. |
| UX-11 | Error recovery | Invalid configurations and failed actions explain the reason and the next corrective action. The user can recover without force-closing the app. |
| UX-12 | Help/discoverability | A new user can find basic control guidance, pause, reset, save/load and diagnostics without reading source code. |
| UX-13 | Terminology consistency | Same action/state uses the same label throughout menus, HUD, status messages and help. No legacy app name or package identity is visible. |
| UX-14 | No accidental touch-through | Opening a selector, dialog, confirmation or overlay blocks unintended taps on controls underneath it. |
| UX-15 | Scroll behaviour | Vertical controls panel scrolls smoothly; scrolling does not change slider values or trigger buttons. The currently focused control remains visible when the keyboard appears. |

For each UX task record task completion (success/fail), time to complete, wrong taps, backtracks, requests for help and tester comments. A task that succeeds only after coaching is not a clean PASS.

## 5. Button, selector and input reliability

Every visible interactive element must be inventoried and tested. Do not test only the headline buttons.

| ID | Control group | Test | Acceptance criteria |
|---|---|---|---|
| IN-01 | All buttons | Tap each button once, twice quickly and with a deliberate long press. | One intended action per tap; no duplicate launches, duplicate saves or stuck pressed states. Long press does not trigger unrelated actions. |
| IN-02 | IGNITE | Tap before launch, during powered flight, after shutdown and with invalid stage state. | Correct state gating and clear feedback; no false ignition. |
| IN-03 | FLIGHT PLAN / AUTOPILOT | Start, stop/disengage, switch to manual override, attempt invalid plan. | Correct ownership handoff; no simultaneous conflicting control or misleading “running” state. |
| IN-04 | HOT STAGE / SEPARATE | Test valid and invalid staging windows and repeated taps. | Separation occurs once only when valid; invalid attempts explain why. |
| IN-05 | PAUSE / TIME WARP | Cycle all time-warp levels, pause/resume repeatedly and tap rapidly. | Displayed rate matches actual simulation rate; paused simulation does not advance; no lost accumulator or runaway catch-up. |
| IN-06 | RESET | Cancel confirmation; confirm reset during idle and active flight. | Cancel leaves state unchanged; confirm resets all relevant state exactly once; no stale telemetry or old booster remains. |
| IN-07 | SAVE / LOAD FLIGHT | Save, change state, load, load twice, use missing/corrupt save. | State restores accurately; invalid save fails safely; user is told what will be overwritten. |
| IN-08 | Rocket/pad/profile selectors | Change each option, rapidly switch combinations, select incompatible combinations. | Dependent choices refresh correctly; invalid configurations are rejected with explanation; no stale selection metadata. |
| IN-09 | Tower selectors | Change Ship and Booster tower independently. | Correct selected tower is reflected in simulation and UI; selections do not overwrite one another. |
| IN-10 | Sliders | Drag slowly/quickly, tap track, drag to extremes, release outside control, repeat. | Value follows finger, range clamps correctly, label matches value, release does not leave input stuck. |
| IN-11 | Flight-plan editor | Change step/action/altitude, apply/save/load; test min/max and invalid values. | No off-by-one step, stale editor value or silent failed apply. |
| IN-12 | Scroll container | Swipe through full controls list and tap items after scrolling. | Correct item receives touch; no coordinate offset or scroll/tap race. |
| IN-13 | Touch multitasking | Two-finger touch, fast alternating taps, finger leaving screen and interrupted drag. | No stuck controls, phantom input or unexpected reset. |
| IN-14 | Accessibility/input | Test Android back, keyboard dismissal, focus traversal where available and large font. | All functions remain reachable; keyboard/system navigation do not trap the user. |

Create a control inventory with control ID, screen, expected action, valid states, disabled states, feedback, test result and evidence. Every visible button/selector/slider must have an entry before sign-off.

## 6. Loading, responsiveness and performance

Capture frame-time distributions, not just average FPS. A 60 FPS target is 16.7 ms/frame; 30 FPS is 33.3 ms/frame. On this 4 GB device, stable frame pacing and no multi-second freezes matter more than a high peak FPS.

Suggested acceptance targets for the first physical-device baseline (revise only with measured evidence):
- Cold start to interactive screen: median ≤ 5 s, worst of 5 runs ≤ 8 s.
- Warm resume to responsive controls: ≤ 2 s.
- Tap-to-visible-feedback: ≤ 100 ms for ordinary controls; ≤ 250 ms for heavier actions with a clear progress state.
- Sustained gameplay: target 60 FPS where practical; minimum stable floor 30 FPS. Record median, 95th and 99th percentile frame time and counts of frames > 33.3 ms, > 100 ms and > 250 ms.
- No unexplained freeze > 1 s during ordinary gameplay; no ANR, crash or force-close.
- Memory must be sampled through a 20-minute session and after repeated scene/flight resets. Watch for monotonic growth, low-memory kills and texture reload spikes; record Android process PSS/RSS if available.
- No performance claim based only on the editor, emulator or a single short run.

| ID | Scenario | Steps |
|---|---|---|
| PERF-01 | Cold start | Force-stop, launch, repeat 5 times. Time from tap to first usable screen; record slowest and median. |
| PERF-02 | Warm start/resume | Home/Recents away for 10 s, 1 min and 5 min; return. Record time to responsive input and state continuity. |
| PERF-03 | Asset/content loading | Select each available vehicle/pad/profile and observe stalls, blank frames, missing textures and repeated import/load delays. |
| PERF-04 | Normal flight frame pacing | Record 5 minutes at 1× with active vehicle, HUD, trajectory and background. Capture frame-time percentiles and spikes. |
| PERF-05 | High-load flight | Use the busiest supported scene, stage separation, booster and ship visible, telemetry history growing and effects active. |
| PERF-06 | Time warp | Test 2×, 5× and 10×. Simulation may run faster, but UI must remain responsive and frame-time spikes must be recorded. |
| PERF-07 | UI stress | Repeatedly open selectors, scroll, move sliders and switch screens during flight. Check for dropped input and stutters. |
| PERF-08 | Repeated reset/replay | Run 10 consecutive reset/start cycles. Watch load time, stale nodes, memory growth and progressively worse performance. |
| PERF-09 | Long session | 20-minute continuous session including menu, flight, pause/resume and save/load. Record memory, frame times and temperature every 2 minutes. |
| PERF-10 | Background pressure | Run with ordinary background apps, receive notifications and return from Recents. Record reloads, pauses and memory-related termination. |
| PERF-11 | Storage pressure | Record free storage; test with normal available space and a low-space condition only if safe. App must report storage failures rather than corrupt saves. |
| PERF-12 | Battery/thermal | Compare cool start with sustained session. Record brightness, charging, battery saver, temperature/thermal warnings, FPS and throttling. |
| PERF-13 | Network independence | Use airplane mode after install. Core local simulation, menus and save/load should work unless a clearly disclosed online feature is invoked. |
| PERF-14 | Diagnostics overhead | Compare normal run with diagnostics enabled. Logging must not create significant frame-time spikes or unbounded log growth. |

For every run retain raw frame-time samples or a profiler trace where possible, not just a handwritten FPS estimate. Report median, p95, p99, worst frame and spike counts. Record whether a spike aligns with content loading, save/load, garbage collection, background/resume or thermal throttling.

## 7. Stability, lifecycle and recovery

- Repeatedly background and resume during menu, active ascent, staging, orbit, entry, pause and save/load.
- Lock/unlock the phone and open/close notification shade, Quick Settings, volume overlay and incoming-call interruption where practical.
- Test app process death while backgrounded; relaunch and verify safe recovery or an explicit fresh-start message.
- Test low-memory pressure by switching to several ordinary apps and returning.
- Test save interruption: background/terminate during save only in a controlled test copy; verify atomic save or recoverable previous save.
- Test app update over an existing install and clean uninstall/reinstall. Confirm app identity, save migration and permissions.
- Check Android crash/ANR logs. A silent restart, blank screen or reset flight counts as a failure even if no crash dialog appears.

## 8. Visual and touch regression matrix

At minimum capture these screens in both navigation modes:
1. First launch / main menu.
2. Vehicle and launch-site selection.
3. Mission profile / flight-plan editor.
4. Flight console before ignition.
5. Powered ascent with telemetry.
6. Staging / separated vehicles.
7. Orbit / entry / landing state where implemented.
8. Pause state.
9. Save/load confirmation and error state.
10. Reset confirmation.
11. Diagnostics/help/settings screens when implemented.

For each screenshot check top cutout, status bar, bottom navigation inset, clipping, contrast, font scaling, overlapping content and reachable touch targets. Capture a screen recording for gesture conflict and scrolling tests.

## 9. Severity and release gates

- **S0 — Critical:** data loss/corruption, unsafe OS interaction, app cannot launch, repeated crash/ANR, or flight state destroyed unexpectedly. Blocks all release.
- **S1 — High:** primary control does not work, accidental reset/exit, core task impossible, major UI obscured by cutout/navigation, sustained severe lag/freezes. Blocks release.
- **S2 — Medium:** secondary action unreliable, confusing labels/workflow, intermittent stutter, layout clipping that has a workaround. Must be fixed or explicitly accepted before release.
- **S3 — Low:** cosmetic inconsistency or minor non-blocking polish issue. Track for follow-up.

Release candidate gate:
- All S0/S1 defects closed and regression-tested.
- All primary UI tasks completed without coaching.
- Every visible control has a recorded result.
- Both navigation modes pass all applicable safe-area/system-gesture checks.
- No crash/ANR or unexplained >1 s freeze in the 20-minute soak.
- Startup/resume and frame-time targets measured and reported; any misses have an explicit disposition.
- Existing flight-system acceptance suite passes on the same APK SHA.
- Evidence and test report identify exact device, OS, navigation mode and APK SHA.

## 10. Per-run report template

```text
Run ID:
Date/time:
Tester:
Device: Samsung Galaxy A15 5G / SM-A156U1/DS
Android version/build:
One UI version:
App version:
APK SHA-256:
Install type: clean / upgrade
Navigation: gesture / 3-button
Display refresh / resolution:
Font size / screen zoom:
Battery % / charging / saver:
Free storage:
Ambient/device thermal state:
Test IDs:
Result: PASS / FAIL / BLOCKED / NOT APPLICABLE
Task completion time / wrong taps / help required:
Cold start / warm resume:
FPS median / p95 / p99 / worst:
Frames >33.3 / >100 / >250 ms:
Memory at start / 5 / 10 / 15 / 20 min:
Temperature samples:
Crash / ANR / log references:
Screenshots / recordings / profiler files:
Defects opened:
Notes:
```

Never invent a PASS, performance result or device observation. If the required hardware or measurement is unavailable, mark the test BLOCKED and state what evidence is missing.


## 11. Repeated-test and improvement campaign

A single successful run is not sufficient. The purpose of this section is to expose intermittent defects, measure whether fixes actually improve the experience, and prevent a fix in one area from breaking another. Run this campaign on a fixed APK first to establish a baseline, then repeat the affected tests after every fix and the full regression set before release.

### 11.1 Repeat counts and stopping rules

| Test family | Minimum repeat count | Distribution |
|---|---:|---|
| Cold launch | 20 launches | 10 after force-stop; 5 after reboot; 5 after a prior crash/recovery simulation where safe |
| Warm resume | 30 resumes | 10 each after 10 s, 1 min and 5 min in background |
| Primary buttons | 100 activations per button | Across all valid states; include 20 rapid double-tap attempts per action |
| Secondary buttons | 50 activations per button | Include valid, invalid and boundary states |
| Selectors | 50 changes per selector | Cycle every option, reverse direction and random order |
| Sliders | 50 full-range sweeps per slider | Slow drag, fast drag, track tap, boundary hold and interrupted drag |
| Gesture navigation | 30 Home/return cycles and 30 Back attempts | Test both edge directions where supported and each major app state |
| 3-button navigation | 30 Home/return cycles and 30 Back/Recents cycles | Include active flight, menu, dialogs and editor |
| Save/load | 50 cycles | Save, mutate state, reload, verify state; include invalid/corrupt test copies |
| Reset/replay | 30 cycles | Alternate normal launch, abort, reset and relaunch |
| Screen/layout regression | 3 captures per screen/state/mode | Fresh install, warm return and after font/display scaling change |
| Long-session soak | 3 × 60 minutes | Separate runs, starting from cool device; record metrics every 2 minutes |
| Background/lifecycle | 50 interruption cycles | Notifications, shade, lock/unlock, Recents and return |
| Low-memory recovery | 10 controlled trials | Background Asterion, apply ordinary memory pressure, return; do not use destructive system hacks |
| Network-offline test | 5 cold starts + 5 resume cycles | Airplane mode after installation |
| Update/install regression | 5 clean installs and 5 upgrade installs | Preserve logs and validate app identity/save migration |

These are minimums, not a requirement to blindly repeat every test forever. If a test fails, preserve the failure, create a defect, fix it, and rerun the failed scenario at least 10 times. Then run its entire related family at the original count. If the failure is intermittent, continue to 50 additional attempts or until the failure is reproduced and root-caused; do not call it fixed merely because a later run passes.

For any crash, ANR, data loss, unintended reset/exit, missed primary input or system-navigation trap, stop the current run, preserve logs and classify severity before continuing. Never hide a failure by averaging it with successful attempts.

### 11.2 Deterministic and randomized input stress

Build a repeatable interaction harness for controls where automation is possible. Each run must record a seed, action sequence, current screen/state, expected result and actual result. Keep a set of fixed regression seeds so a bug can be reproduced after a code change.

Randomized sequences should include:
- Opening and dismissing menus/dialogs; switching tabs and returning.
- Changing vehicle, pad, tower and mission profile in varied orders.
- Moving sliders to min, max, midpoint and random in-range values.
- Repeatedly tapping controls at state boundaries, including disabled actions.
- Scrolling while opening/closing panels; tapping after a scroll; interrupting a drag.
- Background/resume and Home/Back/Recents between otherwise valid actions.
- Pause/resume/time-warp transitions and reset/abort/restart.
- Save/load around valid phase transitions.

Run at least 100 seeded interaction sequences per candidate build, each with 100–300 actions, subject to safe state constraints. Add 20 longer sequences of 1,000 actions for soak/stability. Reject impossible or destructive random actions only when the harness records why they were skipped. The harness must not generate unbounded save files or destructive device settings changes.

For every action assert invariants: no duplicate action dispatch from one tap, no stuck pressed/touch state, no NaN/Inf in displayed or persisted numeric values, no invalid phase transition, no stale selection, no lost save integrity, no UI control outside its safe bounds and no unexpected app exit. A failed invariant is a defect, not a flaky test to discard.

### 11.3 Measurement quality and comparisons

- Collect at least 5 valid samples for exploratory timing, then use the full repeat counts above for candidate acceptance.
- Report median, p90, p95, p99, maximum and sample count. For cold/warm launch, also report minimum and standard deviation.
- Keep test conditions matched between baseline and candidate: same phone, OS build, refresh rate, brightness, font/display scaling, navigation mode, battery-saver state, charging state and background load.
- Run a cool-device baseline and a sustained/thermally warmed run. Do not compare a cool baseline with a hot candidate run without labelling the difference.
- Record frame-time histograms and individual worst spikes with timestamps and app events. Averages must never conceal a freeze or severe tail-latency regression.
- Treat any crash, ANR, data corruption, lost input, incorrect flight transition or navigation failure as a zero-tolerance failure regardless of pass percentage.
- For non-critical intermittent UI defects, target at least 99% successful interactions over the complete sample and zero repeatable failures. Any missed primary action requires investigation even if the overall percentage is high.
- For performance improvements, require repeatable measurements across at least 3 matched runs. A claimed improvement must exceed normal run-to-run variation and must not regress memory, stability, touch latency or another major metric.
- Keep raw logs and reports for every build. Never overwrite the baseline report; link each candidate report to its parent baseline and source commit.

### 11.4 Fix-and-retest loop

1. Establish the baseline on a known APK SHA and complete the defined repeat counts.
2. Sort findings by severity and user impact. Group symptoms only after proving they share a root cause.
3. Reproduce each defect with exact steps, state, seed and logs.
4. Change one logical cause at a time where practical; record the source commit and expected effect.
5. Rerun the exact reproduction case at least 10 times.
6. Rerun the full affected test family at its minimum repeat count.
7. Rerun the full smoke, launch, navigation, button and performance regression suite.
8. Compare candidate metrics to baseline; document both improvements and regressions.
9. If a fix causes a new S0/S1 or worsens a key metric materially, revert or correct it before proceeding.
10. Only close the defect after evidence is attached and the regression run is green.

Do not optimise based on a visual impression alone. First identify the bottleneck (CPU, GPU, draw calls, texture upload, allocation/GC, file I/O, simulation step, layout/input processing or thermal throttling), then measure the effect of the change.

### 11.5 Campaign completion

The campaign is complete only when:
- All required repeat counts have executed on the exact target device and candidate APK.
- All S0/S1 issues are closed and regression-tested.
- Every intermittent failure has a reproducible explanation or remains open/blocked.
- The 3 × 60-minute soak tests complete without crash, ANR, data loss or unexplained freeze.
- Both navigation modes pass the full navigation sample counts.
- No primary action is missed or dispatched more than once.
- Performance results include distributions, worst spikes and matched baseline comparisons.
- Raw evidence, test seeds, APK SHA and source commit are retained.

If time or access prevents completing a repeat count, mark that test BLOCKED with the completed/required count (for example, 18/30); do not lower the threshold after seeing a failure.


## 12. Hard time limit — accelerated QA policy

**This section overrides any longer duration, repeat count or soak requirement elsewhere in this document. No individual QA run, automated job, test batch or requested wait may exceed 10 minutes of wall-clock time.** Do not schedule 20-minute sessions, 60-minute sessions, 1,000-action sequences or other long-running work as a single test. The ten-minute ceiling is a hard limit, not an average.

### 12.1 Per-build time budget

Target a total of 8 minutes, with 2 minutes reserved for reporting and unexpected delays. Stop the run at 10 minutes even if a batch is incomplete; record its progress and continue in a later run.

| Time budget | Work |
|---|---|
| 0:00–1:00 | Launch, startup sanity, crash/error check |
| 1:00–3:00 | Core smoke tests: menu, flight console, ignition path, pause, reset |
| 3:00–5:00 | Rotating control/navigation batch: buttons, selectors, sliders, gesture or 3-button mode |
| 5:00–7:00 | Short randomized interaction batch and state/invariant checks |
| 7:00–8:00 | Short performance sample: frame-time spikes, input response, memory snapshot |
| 8:00–10:00 | Save logs, screenshots, report and any incomplete test counts |

Where possible, independent CI jobs should run in parallel, each with its own 10-minute timeout. Parallelism must not overload the target phone or distort device performance measurements. Only one performance-intensive physical-device test should run on the phone at a time.

### 12.2 Distribute repeat counts across runs

The earlier repeat counts are cumulative coverage targets, not a demand to complete every repetition in one sitting or on every build. Split them into short batches over successive builds and maintain a persistent count per test ID, device and APK SHA.

- Every build: run the core smoke suite and tests affected by the code change.
- Rotate test families between builds so all controls, navigation modes, selectors, sliders, lifecycle paths and save/load cases receive repeated coverage over time.
- Run randomized interaction sequences in short bounded batches (for example, 50–150 actions, subject to the 10-minute ceiling). Save the seed and resume with a new bounded batch later.
- Replace each 60-minute soak with multiple independent sessions of no more than 10 minutes. Accumulate evidence across separate sessions/builds; never keep the app running past the limit to satisfy an old soak target.
- Track cumulative launch, button, selector, slider, navigation, save/load and interruption attempts. Do not silently reset counts between builds.

### 12.3 Fast failure-triggered retesting

When a failure occurs, stop the current batch, capture the evidence and prioritise the affected test. Do not waste the remaining time blindly repeating the entire suite.

1. Preserve the first failure, APK SHA, source commit, test seed, state and logs.
2. Reproduce only the smallest relevant scenario within the current time budget.
3. After a fix, run the exact reproduction case in a short batch, then the affected test family.
4. Run the core smoke suite and a rotating regression batch.
5. Accumulate the longer repeat count over later runs. Keep the defect open until the evidence is sufficient; a time limit is not permission to mark it passed.

### 12.4 Coverage and reporting rules

Maintain a cumulative QA ledger with test ID, required cumulative attempts, completed attempts, pass/fail count, latest result, APK SHA, device/navigation mode and evidence link. Report coverage as completed/target (for example, 18/30), and mark incomplete work BLOCKED or IN PROGRESS rather than PASS.

Use risk-based prioritisation: crashes, data loss, primary controls, flight-state transitions, Android system navigation and severe frame-time spikes take priority. Rotate lower-risk cosmetic and edge-case checks through later runs. Do not reduce the total planned coverage merely to make a report look complete.

**Acceptance rule:** every QA run ends within 10 minutes. Broader confidence comes from cumulative short runs, deterministic reproduction and targeted regression—not from long unattended tests.
