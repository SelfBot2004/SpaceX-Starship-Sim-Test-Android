# QA, Android Device Validation and Release Guide

## 1. Testing philosophy

Use multiple test layers and name them accurately:
- **Static/data validation:** schemas, references, asset metadata, formatting.
- **Unit tests:** equations and isolated components.
- **State-machine tests:** phase transitions with controlled inputs.
- **Integration tests:** systems interacting in a test scene.
- **End-to-end simulation tests:** complete flights from defined initial conditions to recorded outcomes.
- **Android device tests:** actual Galaxy A15 behaviour.
- **Release tests:** installation, upgrade, save migration, crash and distribution.

A phase-transition test is not a complete flight. Ten QA scenarios do not mean ten end-to-end flights. CI success does not mean device success.

## 2. Continuous integration

Keep workflows for:
- JSON/schema and content validation;
- Godot import/headless project validation;
- unit and integration test suites;
- gameplay QA scenarios;
- Android ARM64 APK export and signature/package checks;
- artifact upload with commit SHA and expiry metadata.

Run workflows on relevant development pushes and PRs. Record exact commit SHA. Do not reuse an old APK without checking its source commit. Preserve workflow logs/artifacts long enough for diagnosis.

## 3. Galaxy A15 acceptance run

The Galaxy A15 is the primary initial device. Record:
- exact model identifier and Android version;
- APK version, package ID, build commit and workflow run;
- renderer/API and resolution scale;
- average, 1% low and worst sustained FPS/frame time;
- RAM peak and memory trend;
- device temperature/thermal throttling;
- battery drain and session duration;
- crashes, ANRs, visual corruption and input latency.

Test:
1. clean install and cold launch;
2. four World creation/load/reset and isolation;
3. manual and autopilot controls;
4. camera orbit, pinch, recenter and camera presets;
5. complete 6 km flight;
6. full return/landing/catch path and failed recovery paths;
7. pause, resume, app background/foreground and forced process termination;
8. save/load during flight and after recovery;
9. atmosphere and weather settings;
10. diagnostics/log export and Android file manager handoff;
11. sustained repeated flights to expose heat and memory leaks.

Target stable 60 FPS where possible; allow a stable 30 FPS quality tier. A 90 Hz display does not mean the simulator must run at 90 FPS. A 720p internal render target is not proven until measured. Record frame pacing, not just a momentary FPS counter.

## 4. Android package and signing

The current Kotlin shell and Godot test app are separate packages. Decide the long-term host architecture before integrating them. Avoid two confusing user-facing app entries in the final release.

The current CI may generate a fresh debug keystore for each build. This can block in-place updates and risk app-private saves if uninstall/reinstall is needed. Establish a stable signing identity securely before release. Never commit keystores, passwords, tokens or signing secrets. Back up World data before uninstalling any test build.

## 5. Diagnostics and bug reports

Every report must include:
- commit SHA / APK version / workflow run;
- device and Android version;
- World slot, vehicle, mission and flight phase;
- reproducible steps;
- expected and actual result;
- frequency and severity;
- diagnostic log and relevant telemetry.

Review logs for personal information before upload. Do not commit raw personal diagnostics to the public repository. Redact secrets, tokens, precise home locations and unrelated personal data.

Use deterministic random seeds for test scenarios. A bug report should be reproducible from configuration + seed wherever possible.

## 6. Regression matrix

Maintain tests for:
- save schema migration and corrupt-save recovery;
- all four World isolation;
- vehicle mass/propellant and engine failures;
- manual/autopilot handoff;
- suborbital and orbital state transitions;
- Ship/Booster independent state;
- catch contact and overload failures;
- payload deployment and persistence;
- site compatibility;
- mobile performance and thermal soak;
- app pause/resume and process death;
- Android update without save loss.

## 7. Release gate

Do not mark RELEASED until:
- all critical/high release blockers are resolved or explicitly accepted;
- automated suite passes on the release commit;
- A15 acceptance suite passes;
- signing/package/update path is stable;
- World migration and backup/restore are tested;
- asset licences and attribution are complete;
- credits, privacy/diagnostic disclosures and known limitations are present;
- release notes state supported features and unsupported/experimental systems accurately.
