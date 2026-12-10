# Open-Source Code Reuse Audit

**Audit date:** 7 December 2026  
**Target project:** Godot 4.x, Android-first, 2D simulation / 2.5D presentation  
**Rule:** A public repository is not automatically safe or technically suitable to copy. Exact file, commit, licence, dependencies and asset provenance must be checked before reuse.

## Summary

| Candidate | Language / framework | Licence observed | Reuse decision |
|---|---|---|---|
| [Rocket-Launch-Simulation](https://github.com/donutTheJedi/Rocket-Launch-Simulation) | JavaScript, 2D browser sim | MIT | **Priority 1: selective port** |
| [Astrarium](https://github.com/XeIris/Astrarium) | GDScript, Godot 4.7 | MIT | **Priority 2: architecture and selected utility study** |
| [sfsim](https://github.com/wedesoft/sfsim) | Clojure/JVM, Jolt Physics, LWJGL | EPL-1.0 | **Study; selective reuse only after compatibility/licence review** |
| [HumanSpaceProgram](https://github.com/Katniss218/HumanSpaceProgram) | C#, Unity | AGPL-3.0 by default | **Architecture study only; do not copy code into this project** |
| [Skypiercer](https://github.com/MajorTazer/Skypiercer) | Python/Pyglet | No repository licence file observed in audited tree | **Study only; no code reuse without permission** |
| [orbitr](https://github.com/ofawx/orbitr) | C#, Unity | Apache-2.0 | **Low priority; small force/FixedUpdate example only** |
| [SFS New Physics Engine](https://github.com/ZZASZA/SFS-NewPhysicsEngine) | C#, Harmony mod | MIT | **Study equations only; do not reuse game-patched implementation** |
| [hue64/spaceflight-simulator](https://github.com/hue64/spaceflight-simulator) | README only | No usable source/licence evidence | **Not a real source-code candidate** |

## 1. Rocket-Launch-Simulation — highest immediate value

Repository: https://github.com/donutTheJedi/Rocket-Launch-Simulation  
Audited default branch: `main`  
Licence: MIT (retain copyright and licence notice if code is reused).

Relevant inspected files:
- `js/physics.js` — US Standard Atmosphere 1976 layer model, pressure/density, airspeed and force calculations.
- `js/orbital.js` — two-body orbit prediction, energy/angular momentum, apoapsis/periapsis and rocket-equation delta-v.
- `js/rocketBuilder.js` — schema-driven editable stage/payload/fairing properties.
- `js/guidance.js` — phase-based closed-loop ascent/orbit guidance.
- Repository tree also contains `js/state.js`, `js/rocketConfig.js`, `js/telemetry.js`, `js/structural.js`, `js/events.js`, `js/cubicGuidance.js` and renderer modules.

Why it is useful:
- It already organises the problem into separable modules.
- It demonstrates dynamic mass/CoM, variable thrust, atmosphere, drag, aerodynamic torque, gimbal response and a configurable rocket.
- Its builder uses a data schema rather than hard-coding every UI field.

Limitations to retain in the audit:
- It is a 2D browser implementation, not a Godot library.
- The README reports known manual-engine/UI bugs, no inclination changes, no wind/weather, instant stage separation and no structural failure model.
- The repository author notes the GitHub code is not identical to all code on the live website.
- Its model is Falcon-like; Starship parameters and flight profiles must come from our preserved research, not its default rocket.

Action: port only well-understood equations and data patterns to GDScript, preserve MIT notice, and add independent unit tests. Do not copy the whole JavaScript app.

## 2. Astrarium — best Godot architecture reference

Repository: https://github.com/XeIris/Astrarium  
Audited default branch: `main`  
Licence: MIT.  
Engine: Godot 4.7.x; the current project baseline is Godot 4.4.1, so compatibility must be checked before porting.

Inspected:
- `core/body.gd` — typed simulation-body state and explicit separation of simulation and rendering state.
- `core/sim_state.gd` — central typed simulation state, camera mode, time control and body registry.
- `docs/godot.md` — module layout, GDScript pitfalls, double-precision world positions, floating-origin and render-pipeline contracts.
- Repository contains a dedicated `sim/flight/` area, tests, CI and a documented Godot architecture.

Useful patterns:
- Domain modules separated from scene orchestration.
- Typed state objects and clear simulation/render boundaries.
- Explicit numerical precision policy and regression checks.
- Camera and presentation treated as separate systems.

Do not import the full project. It is a sophisticated orrery/spaceflight application with a large custom render pipeline, not a lightweight SFS-style game. Port small patterns only after testing against Godot 4.4.1 or after a separately approved engine upgrade.

## 3. sfsim — closest serious open-source flight-simulator reference

Repository: https://github.com/wedesoft/sfsim  
Licence: Eclipse Public License 1.0 (EPL-1.0).  
Stack: Clojure/JVM, LWJGL/OpenGL, Jolt Physics and supporting native libraries; it is not built on Godot.

Inspected repository structure and documentation:
- `src/clj/sfsim/aerodynamics.clj`
- `src/clj/sfsim/physics.clj`
- `test/clj/sfsim/t_aerodynamics.clj`
- `test/clj/sfsim/t_physics.clj`
- README and licence notes.

Value:
- Useful study reference for flight physics, aerodynamic testing, orbital/re-entry control, flight displays and test discipline.
- The project has a long development history and a real end-to-end flight objective.

Why it is not the base:
- Different language/runtime and rendering stack.
- Its documented desktop build requires a substantial toolchain and Jolt wrapper; the published requirements are not an Android-ready Godot route.
- Porting its architecture wholesale would likely cost more than adapting a small subsystem.

Licence note: EPL-1.0 is weak copyleft. If source code is copied or modified, comply with its terms and keep EPL-covered modifications under the required licence. Prefer studying algorithms and independently implementing them unless a specific component is approved for direct reuse.

## 4. Human Space Program — useful modular-game architecture, not code to copy

Repository: https://github.com/Katniss218/HumanSpaceProgram  
Stack: Unity/C#.  
Licence: AGPL-3.0 by default, with possible per-directory/file exceptions.

The repository is large and pre-alpha. Its public description highlights modular rockets, nested parts and replaceable systems. The inspected tree contains distinct aerodynamics, celestial-body, control-system and particle-effect modules.

Use it to study:
- Part/module boundaries.
- Data-driven vehicle composition.
- Control-system input/output separation.
- Effects pooling and LOD-oriented scene organisation.

Do not copy its code into this project under the current licensing strategy. AGPL obligations are incompatible with the intended permissive/reusable code base unless a separate legal/licensing decision is made. Individual files may have exceptions, which would require checking their exact headers and directory licence files.

## 5. Skypiercer — physics study only

Repository: https://github.com/MajorTazer/Skypiercer  
Stack: Python/Pyglet.  
Audited files: `Rocket.py`, `Body.py`, `Game.py`, `constants.json`, `README.md`.  
No repository-level licence file was present in the inspected file tree.

Use it to compare 2D/3-body modelling and orbital manoeuvre concepts. Do not copy source, assets or data unless the author grants permission or a suitable licence is added.

## 6. orbitr — small example, not a foundation

Repository: https://github.com/ofawx/orbitr  
Stack: Unity/C#.  
Licence: Apache-2.0.

Inspected `Assets/RocketBehaviour.cs`: a small FixedUpdate example applying gravity and thrust at a nozzle position, with gimbal input. It is too small and Unity-specific to serve as the project foundation. It may be useful as a simple force-at-position teaching reference. Preserve Apache notices if any code is reused.

## 7. SFS New Physics Engine — mod, not game source

Repository: https://github.com/ZZASZA/SFS-NewPhysicsEngine  
Licence: MIT.  
This is a Harmony runtime patch for the proprietary SFS game and references original SFS/Unity assemblies. It describes N-body gravity, aerodynamic lift/drag and simplified entry heating.

Use it only to compare published modelling ideas. Do not import its Harmony hooks, references to original game DLLs or mod implementation as our own simulation foundation.

## 8. Original SFS source-code claim

Repository: https://github.com/hue64/spaceflight-simulator  
The inspected public listing contains a README only and one commit; no usable source tree or licence was visible. Do not treat it as authentic source or as a code-reuse candidate.

## Reuse gate — mandatory for every future candidate

Before code is copied or ported, record:
1. Repository URL and exact commit SHA/tag.
2. Exact source file paths.
3. Licence and any file/subdirectory exceptions.
4. Required notices and whether modifications must be identified.
5. Dependencies and engine/runtime requirements.
6. Whether code, data, models, textures and sound have separate rights.
7. What is copied verbatim, adapted or independently reimplemented.
8. Destination files and tests added.

No licence means no copying. A repository being public, a mod existing, or a source URL being accessible does not grant permission. This register is an engineering screening, not legal advice.


## 9. Starship-specific repositories added to the audit

These are more directly relevant to the new product than generic rocket projects. They were inspected after the first audit pass.

### stevederico/starship-sim — best match for the first playable 2D loop

Repository: https://github.com/stevederico/starship-sim  
Audited branch: `master`  
Licence: MIT (copyright Steve Derico, 2026).  
Stack: TypeScript, React, Three.js, browser.

Inspected files:
- `src/game/physics.ts` — shared SI-unit pure functions, simplified atmosphere, gravity, dynamic pressure, orbit elements and steering response.
- `src/game/ascent.ts` — compact 2D ascent state, fixed-step update, mass/fuel, dynamic pressure, drag, steering, damage and staging gate.
- `src/game/catch.ts` — booster landing-burn guidance, catch envelope, wind and terminal speed/attitude checks.
- `src/game/orbit.ts` — ship orbital insertion, orbit closure and loss states.
- `src/game/catch.test.ts` — deterministic catch behaviour tests.

Decision: **Priority 1 for selective porting.** Its phase-separated pure TypeScript flight model is a close match for the proposed 2D simulation plane. Port the state-machine structure, basic equations and catch-envelope concepts into GDScript, preserving the MIT notice. Do not blindly retain its tuned vehicle numbers, simplified exponential atmosphere, constant drag-area approximation or simplified recovery assumptions. Replace those with our evidence-tagged Starship data and test each port independently.

### wjacobs20301/Starship-Simulator — detailed Starship system reference

Repository: https://github.com/wjacobs20301/Starship-Simulator  
Audited branch: `main`  
Licence: MIT.  
Stack: TypeScript, Web Workers, Three.js, browser; 318 files in the inspected tree.

Inspected modules include:
- `src/sim/dynamics.ts`, `vehicle.ts`, `engine.ts`, `aero.ts`, `atmosphere.ts`, `gravity.ts`.
- `src/sim/boosterReturn.ts`, `shipReturn.ts`, `shipReentry.ts`, `sequencer.ts`, `guidance.ts`, `control.ts`, `tower.ts`.
- `src/sim/config/starshipV3.ts` and associated simulation tests.

The README describes an isolated 6-DOF simulation worker, variable mass/CoM/inertia, individual Raptors, control surfaces, hot staging, recovery, orbital operations and a large 3D rendering stack. This is highly relevant to the subject matter, but its 6-DOF fidelity and renderer are not the SFS-style low-cost route.

Decision: **Priority 2 as a technical reference, not a wholesale port.** Study the engine, vehicle, sequencer, booster-return, re-entry and tower interfaces. Borrow only small, well-tested ideas that fit the simpler 2D model. Treat its real-flight data as approximations and cross-check against our preserved research.

### DionisMuzenitov/starship-catch-sim — catch and controller reference

Repository: https://github.com/DionisMuzenitov/starship-catch-sim  
Audited branch: `main`  
Licence: MIT.  
Stack: TypeScript monorepo with a 6-DOF physics package, PID/MPC/RL controller package and browser presentation.

Inspected files:
- `packages/physics/src/integrator.ts` — classical RK4 rigid-body integration with quaternion attitude and angular dynamics.
- `packages/physics/src/catch.ts` — distinct caught, near-miss, tower-collision and crash outcomes with explicit capture volume and structure geometry.
- `packages/controllers/src/pidController.ts` — cascaded altitude, horizontal-position and attitude control with actuator limits and debug telemetry.

Decision: **Priority 3 for specific algorithms/tests.** Use it to study robust catch classification, collision ordering, terminal metrics, PID saturation and deterministic controller testing. The 6-DOF math and MPC/RL stack are outside V1. Do not import its monorepo or neural/MPC systems wholesale.

## 10. Revised source selection

For the first implementation, use the smallest compatible sources first:
1. `stevederico/starship-sim` for a simple Starship-specific 2D phase/state loop, MIT.
2. `donutTheJedi/Rocket-Launch-Simulation` for builder schema, atmosphere and orbit calculations, MIT.
3. Our retained `data/` and `docs/research/` as the source of Starship-specific configuration and evidence.
4. `wjacobs20301/Starship-Simulator` and `DionisMuzenitov/starship-catch-sim` as cross-checks for advanced Starship systems and catch behaviour, MIT.
5. `Astrarium` as a Godot architecture reference, not a game foundation.

No upstream code has yet been copied into the clean branch. The audit is a selection record, not an integration or test claim.
