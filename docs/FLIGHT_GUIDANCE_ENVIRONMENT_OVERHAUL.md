# Asterion flight guidance and environment foundation

## Scope

This branch delivers the first implementation slice of the data-driven autopilot and flight-dynamics overhaul. The ascent autopilot is upgraded and connected to environment telemetry; entry, orbital insertion, landing and booster-return controllers remain separate prototype controllers and still require their own state-aware redesign and validation.

## Guidance data contract

Guidance should consume a coherent state vector: local position and velocity; attitude, angular rate and acceleration; mass, propellant, thrust, specific impulse and engine state; atmospheric density, pressure, temperature, wind and dynamic pressure; orbital radius, gravity and target orbit; launch-site latitude, longitude, heading and surface rotation; flight phase and manual-override state.

Commanded and achieved values must be recorded separately. A requested pitch or throttle is not proof that the vehicle achieved it.

## Environment profiles

The flight environment provides standard Earth, hot/low-density, cold/high-density, high-pressure, low-pressure, crosswind, turbulent-wind and vacuum profiles. These are deterministic QA inputs, not weather forecasts. Overrides are validated and clamped. The simulator samples the selected profile each physics step and passes density, pressure, temperature and wind into both the active vehicle and detached booster dynamics. The selected profile is saved with flight snapshots.

The current flight model remains a simplified 2D local-plane model. These profiles do not make it a validated 3D atmosphere or CFD solver. Equations and coefficients require calibration against trusted reference data before physical-accuracy claims.

## Flight research recorder

The recorder is connected to simulator stepping and samples at a configurable interval, stores event markers and enforces a bounded in-memory history. It performs no disk I/O during physics stepping. JSON export is explicit and intended for QA/research sessions, not player save files.

## Global launch-location catalogue (data-only)

The global catalogue retains the original 13 sites and adds Vandenberg and Vostochny. Every facility points to one shared temporary SVG launchpad illustration. Vehicle-specific art can replace each image reference later without changing location identity or coordinates.

The current commercial candidate list is Saturn V, Soyuz / R-7, Atlas V, Ariane 6 and Electron; none is declared commercially cleared by this catalogue. Current mappings are Kennedy–Saturn V; Baikonur, Plesetsk and Vostochny–Soyuz / R-7; Cape Canaveral and Vandenberg–Atlas V; Kourou–Ariane 6 plus historical Soyuz; Māhia–Electron. Starbase, Wenchang, Jiuquan, SaxaVord, Tanegashima, Uchinoura and Arnhem remain visible global sites but have no current commercial-candidate assignment. Compatibility IDs are future content placeholders; they do not assert that the rocket family is implemented or commercially cleared.


## Runtime integration status

The 15-site catalogue and its registry are data foundations only. The current playable content selector still exposes the Starbase content-pack pads; the global catalogue is not yet connected to the mobile UI or launch-state initialization. Latitude/longitude are stored as catalogue metadata but are not yet applied to launch heading, planetary rotation, local gravity or orbital initial conditions.

The shared SVG is a temporary launchpad placeholder, not a site-specific or vehicle-specific launch complex. Custom pad/tower art, a globe with recognizable continents, a persistent Earth horizon, variable distant galaxies and the complete space-sky presentation remain unfinished renderer work. The current renderer is a Starbase-oriented 2D scene, not a geographically accurate view of every catalogue location.

The recorder can collect bounded telemetry in memory, but a player-facing export workflow is not yet wired into the mobile console. Save/load snapshots and telemetry research exports remain separate concerns.

## Next engineering stages

1. Complete the guidance/navigation/control split and add a state estimator.
2. Apply latitude-dependent planetary rotation to launch initial conditions and surface-relative telemetry.
3. Redesign orbital insertion, entry, landing and booster recovery around the same state-vector contract.
4. Build ascent, orbital insertion, entry, landing and recovery QA campaigns.
5. Compare controller changes against deterministic baselines; never auto-tune from synthetic tests alone.
6. Validate on the Galaxy A15. CI timing is not physical-device performance evidence.
