# Runtime Foundation Baseline

**Status:** Initial code baseline. The systems in this document are implemented as reusable Godot modules and have automated headless tests; they are not a claim that the complete feature register is implemented.

## Added modules

| Module | Responsibility | Deliberate boundary |
|---|---|---|
| `SimulationClock` | Fixed-step simulation clock, pause and bounded time acceleration | Does not silently advance while paused; limits catch-up work |
| `WorldEntityRegistry` | World-scoped entity identity and registry operations | Binding a different World clears the registry; persistence adapter still required |
| `TelemetryRecorder` | Bounded timestamped samples and event records | In-memory baseline; durable export and Flight Test Farm transport remain future work |
| `EnvironmentModel` | Baseline density, temperature, pressure, wind and dynamic pressure | Simplified exponential-density atmosphere; not a forecast or certified model |
| `OrbitalMechanics` | Earth central-gravity acceleration, circular speed and two-body propagation | Velocity-Verlet baseline; no Earth rotation, perturbations, n-body or precision ephemeris |
| `ComponentConditionStore` | Component health, explicit damage and repair state | Damage is event-driven; no fabricated random failures or material certification |
| `MissionPlanValidator` | Vehicle/facility/recovery/payload manifest checks | Validates declared compatibility only; does not claim trajectory feasibility |
| `SimulationKernel` | Shared runtime clock, World binding, entity/telemetry services and simulation signals | Integration point; existing gameplay controller is not replaced by this first baseline |

## Validation

The headless test `godot/tests/test_runtime_foundation.gd` checks:
- fixed-step clock, pause and simulation-time accounting;
- unique entity IDs and World isolation;
- bounded telemetry retention;
- atmosphere monotonicity and dynamic pressure;
- plausible 400 km circular orbital speed and finite propagation;
- explicit component damage/repair;
- mission-plan compatibility and actionable validation errors.

The gameplay QA workflow runs this suite alongside existing facility, flight model, autopilot, scene and ten-scenario gameplay tests.

## Integration rules

1. Existing `WorldStore` remains the persistence authority until a tested adapter migrates every entity type. Do not introduce a fifth World.
2. Existing `FlightModel` and `flight_vehicle.gd` remain active; do not create two competing sources of vehicle motion.
3. A future integration must make the kernel the single authoritative simulation clock/state owner and migrate incrementally with regression tests.
4. Orbital and atmosphere modules expose approximation labels. Replace them only with validated models and reference cases.
5. UI, audio, camera and effects must consume simulation events/state; they must not create mission outcomes.
6. A feature is not complete because a registry or interface exists. The full acceptance requirements remain in `MASTER_FEATURE_REGISTER.md`.

## Not yet implemented by this baseline

Super Heavy flight dynamics, true contact-driven Mechazilla capture, full two-stage staging, physically validated Ship aerodynamics/TPS, complete orbital manoeuvres/rendezvous/docking/refuelling, operational payload objects, persistent multi-vehicle World graph, terrain streaming, full facilities, damage derived from computed loads, refurbishment workflows, audio assets, UI integration, Flight Test Farm exporter and Galaxy A15 device validation remain separate implementation tasks.
