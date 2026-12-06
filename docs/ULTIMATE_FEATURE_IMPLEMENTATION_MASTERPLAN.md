# Ultimate Feature Implementation Masterplan — Mega Idea Bank

> **Purpose:** A large, expandable idea bank for future GPT planning, engineering sessions and prioritisation.  
> **Branch:** `feature/flight-test-farm-cloudflare`  
> **Catalogue size:** 405 initial ideas across 27 systems.  
> **Status:** Ideas only. This is not a promise, implementation claim, or approved scope.

## How future planning sessions should use this document

Treat this as a persistent backlog to return to, expand, challenge and refine. Do not attempt to implement everything at once. First compare ideas against the actual repository, existing canonical design documents, technical constraints and test evidence. Keep useful ideas even when deferred. Merge duplicates, split oversized ideas into buildable tasks, and add newly discovered opportunities.

**Status meanings:** Idea = unassessed; Research = needs evidence; Designed = specification agreed; Ready = dependencies and acceptance criteria known; In progress = actively being built; Implemented = code exists; Verified = tests and evidence pass; Deferred = intentionally postponed; Rejected = reason recorded.

**Project guardrails:** Android-first Godot 4; sandbox-first; exactly four independent persistent Worlds; no career progression; no player replay system; physically separate Ship and Super Heavy; catches require real contact and valid loads; no teleport/snap-to-catch shortcuts; mark approximations and unknown real-world data honestly. A deterministic QA re-simulation is a developer test tool, not a player replay feature.

**Planning rule:** Every selected idea must eventually have a feature ID, current-state audit, scope, dependencies, implementation notes, Android/performance impact, acceptance criteria, automated tests, manual tests and evidence. Do not mark a feature implemented because it appears in this list.

## Flight planning and mission setup

- [ ] **IDEA-001** — Visual mission builder with draggable flight-phase blocks
- [ ] **IDEA-002** — Preset editor with duplicate-and-customise workflow
- [ ] **IDEA-003** — Custom launch azimuth and heading
- [ ] **IDEA-004** — Target orbit altitude and inclination planning
- [ ] **IDEA-005** — Eccentricity and argument-of-periapsis targets
- [ ] **IDEA-006** — Multi-burn mission planning
- [ ] **IDEA-007** — Launch window calculator
- [ ] **IDEA-008** — Ground-track preview before launch
- [ ] **IDEA-009** — Payload mass and centre-of-mass planning
- [ ] **IDEA-010** — Propellant budget and reserve estimator
- [ ] **IDEA-011** — Booster/ship role assignment
- [ ] **IDEA-012** — Recovery destination selection
- [ ] **IDEA-013** — Launch-site suitability warnings
- [ ] **IDEA-014** — Mission constraints and go/no-go checklist
- [ ] **IDEA-015** — Save and load named mission templates

## Launch countdown and operations

- [ ] **IDEA-016** — Configurable countdown timeline
- [ ] **IDEA-017** — Hold, resume and recycle countdown operations
- [ ] **IDEA-018** — Automated terminal-count sequence
- [ ] **IDEA-019** — Launch commit criteria and automatic scrub
- [ ] **IDEA-020** — Engine chilldown and conditioning sequence
- [ ] **IDEA-021** — Tank pressurisation milestones
- [ ] **IDEA-022** — Ground umbilical disconnect sequence
- [ ] **IDEA-023** — Water deluge activation and timing
- [ ] **IDEA-024** — Launch mount release logic
- [ ] **IDEA-025** — Engine-by-engine ignition sequencing
- [ ] **IDEA-026** — Ignition confirmation and abort logic
- [ ] **IDEA-027** — Range safety status and simulated flight termination
- [ ] **IDEA-028** — Launch weather constraints
- [ ] **IDEA-029** — Pad-clearance and keep-out checks
- [ ] **IDEA-030** — Post-launch pad safing sequence

## Starship vehicle systems

- [ ] **IDEA-031** — Mass properties and moving centre of mass
- [ ] **IDEA-032** — Realistic propellant tank geometry and capacities
- [ ] **IDEA-033** — Separate header and main tank behaviour
- [ ] **IDEA-034** — Cryogenic propellant transfer
- [ ] **IDEA-035** — Tank pressure and temperature telemetry
- [ ] **IDEA-036** — Autogenous pressurisation simulation
- [ ] **IDEA-037** — Feed-line and valve state model
- [ ] **IDEA-038** — Engine gimbal animation tied to control commands
- [ ] **IDEA-039** — Grid-fin or flap actuator limits and rate
- [ ] **IDEA-040** — Aft and forward flap aerodynamic authority
- [ ] **IDEA-041** — Reaction-control system thruster layout
- [ ] **IDEA-042** — RCS propellant consumption
- [ ] **IDEA-043** — Avionics power buses and redundancy
- [ ] **IDEA-044** — Thermal protection tile condition map
- [ ] **IDEA-045** — Vehicle structural load and fatigue model

## Raptor engines and propulsion

- [ ] **IDEA-046** — Sea-level and vacuum Raptor variants
- [ ] **IDEA-047** — Per-engine thrust and throttle curves
- [ ] **IDEA-048** — Engine start and shutdown transients
- [ ] **IDEA-049** — Mixture ratio and propellant flow telemetry
- [ ] **IDEA-050** — Turbomachinery spool-up approximation
- [ ] **IDEA-051** — Engine chill and ignition reliability model
- [ ] **IDEA-052** — Engine-out detection and compensation
- [ ] **IDEA-053** — Gimbal actuator failure scenarios
- [ ] **IDEA-054** — Engine-specific temperature limits
- [ ] **IDEA-055** — Combustion stability and shutdown events
- [ ] **IDEA-056** — Vacuum nozzle expansion visualisation
- [ ] **IDEA-057** — Plume lighting and atmospheric interaction
- [ ] **IDEA-058** — Engine bay thermal soak
- [ ] **IDEA-059** — Restart envelope and coast restart logic
- [ ] **IDEA-060** — Engine maintenance and inspection state

## Super Heavy booster

- [ ] **IDEA-061** — Independent Super Heavy rigid body
- [ ] **IDEA-062** — Booster tank and propellant state
- [ ] **IDEA-063** — Booster engine cluster layout
- [ ] **IDEA-064** — Per-engine booster ignition sequencing
- [ ] **IDEA-065** — Booster thrust vector control
- [ ] **IDEA-066** — Booster grid-fin steering
- [ ] **IDEA-067** — Booster aerodynamic loads
- [ ] **IDEA-068** — Booster boostback burn planning
- [ ] **IDEA-069** — Booster entry burn planning
- [ ] **IDEA-070** — Booster landing burn logic
- [ ] **IDEA-071** — Booster hot-stage separation interface
- [ ] **IDEA-072** — Booster catch hardpoints and load paths
- [ ] **IDEA-073** — Independent booster telemetry and HUD
- [ ] **IDEA-074** — Booster damage and engine-out response
- [ ] **IDEA-075** — Booster servicing and turnaround state

## Stack integration and stage separation

- [ ] **IDEA-076** — Physical two-vehicle launch stack assembly
- [ ] **IDEA-077** — Ship-to-booster attachment constraints
- [ ] **IDEA-078** — Stack centre-of-mass and inertia calculation
- [ ] **IDEA-079** — Stack flex and bending approximation
- [ ] **IDEA-080** — Hot-staging ring geometry and collision envelope
- [ ] **IDEA-081** — Hot-staging ignition interlocks
- [ ] **IDEA-082** — Separation force and impulse model
- [ ] **IDEA-083** — Separation timing and attitude constraints
- [ ] **IDEA-084** — Collision avoidance after separation
- [ ] **IDEA-085** — Independent post-separation guidance handover
- [ ] **IDEA-086** — Booster return and ship ascent concurrent simulation
- [ ] **IDEA-087** — Stage separation camera sequence
- [ ] **IDEA-088** — Failed-separation fault scenarios
- [ ] **IDEA-089** — Umbilical and mechanical disconnect state
- [ ] **IDEA-090** — Stack assembly inspection checklist

## Flight dynamics and atmosphere

- [ ] **IDEA-091** — Altitude-varying atmospheric density
- [ ] **IDEA-092** — Temperature and pressure profile by altitude
- [ ] **IDEA-093** — Mach-dependent aerodynamic coefficients
- [ ] **IDEA-094** — Dynamic pressure telemetry
- [ ] **IDEA-095** — Angle-of-attack and sideslip telemetry
- [ ] **IDEA-096** — Lift and drag coefficient curves
- [ ] **IDEA-097** — Centre-of-pressure movement
- [ ] **IDEA-098** — Transonic aerodynamic effects
- [ ] **IDEA-099** — Supersonic shock and heating approximation
- [ ] **IDEA-100** — Wind shear by altitude
- [ ] **IDEA-101** — Turbulence and gust models
- [ ] **IDEA-102** — Crosswind and tailwind profiles
- [ ] **IDEA-103** — Atmospheric rotation and Coriolis options
- [ ] **IDEA-104** — Earth curvature and rotating reference frame
- [ ] **IDEA-105** — Numerical integration quality and adaptive timestep

## Guidance, navigation and control

- [ ] **IDEA-106** — Attitude hold controller
- [ ] **IDEA-107** — Rate damping and angular-rate limits
- [ ] **IDEA-108** — Powered ascent guidance
- [ ] **IDEA-109** — Gravity-turn guidance
- [ ] **IDEA-110** — Max-Q throttle management
- [ ] **IDEA-111** — Target-orbit insertion guidance
- [ ] **IDEA-112** — Closed-loop orbital circularisation
- [ ] **IDEA-113** — Rendezvous and proximity operations
- [ ] **IDEA-114** — Entry interface targeting
- [ ] **IDEA-115** — Bank and lift-vector guidance
- [ ] **IDEA-116** — Flip manoeuvre controller
- [ ] **IDEA-117** — Landing divert and retarget capability
- [ ] **IDEA-118** — Booster boostback guidance
- [ ] **IDEA-119** — Booster landing-point guidance
- [ ] **IDEA-120** — Controller tuning and stability diagnostics

## Orbit and spaceflight

- [ ] **IDEA-121** — Two-body orbital propagation
- [ ] **IDEA-122** — Atmospheric drag decay
- [ ] **IDEA-123** — Orbital elements display
- [ ] **IDEA-124** — Ground-track and orbit map
- [ ] **IDEA-125** — Apogee/perigee targeting
- [ ] **IDEA-126** — Inclination change planning
- [ ] **IDEA-127** — Plane-change burn calculator
- [ ] **IDEA-128** — Hohmann transfer planner
- [ ] **IDEA-129** — Phasing orbit planner
- [ ] **IDEA-130** — Orbital coast clock and event triggers
- [ ] **IDEA-131** — Multi-orbit time acceleration
- [ ] **IDEA-132** — Orbital sunlight and eclipse model
- [ ] **IDEA-133** — Earth limb and horizon visualisation
- [ ] **IDEA-134** — Payload deployment mechanism
- [ ] **IDEA-135** — Orbit insertion accuracy scoring without career progression

## Re-entry and thermal protection

- [ ] **IDEA-136** — Entry interface targeting corridor
- [ ] **IDEA-137** — Peak heating telemetry
- [ ] **IDEA-138** — Convective heating approximation
- [ ] **IDEA-139** — Radiative heating approximation
- [ ] **IDEA-140** — Tile-by-tile thermal state
- [ ] **IDEA-141** — Tile damage and missing-tile effects
- [ ] **IDEA-142** — Flap hinge and actuator thermal limits
- [ ] **IDEA-143** — Plasma blackout visual effect
- [ ] **IDEA-144** — Dynamic-pressure management during entry
- [ ] **IDEA-145** — Bank reversal and cross-range control
- [ ] **IDEA-146** — Entry guidance corridor visualisation
- [ ] **IDEA-147** — Asymmetric damage-induced lift
- [ ] **IDEA-148** — Thermal soak after landing
- [ ] **IDEA-149** — Inspection heatmap after recovery
- [ ] **IDEA-150** — Entry failure and breakup scenarios

## Landing, catch and recovery

- [ ] **IDEA-151** — Contact-driven tower catch validation
- [ ] **IDEA-152** — Ship catch hardpoint alignment sensors
- [ ] **IDEA-153** — Booster catch hardpoint alignment sensors
- [ ] **IDEA-154** — Relative velocity and angular-rate capture limits
- [ ] **IDEA-155** — Mechazilla chopstick motion planning
- [ ] **IDEA-156** — Chopstick synchronisation and load balancing
- [ ] **IDEA-157** — Tower carriage vertical travel
- [ ] **IDEA-158** — Catch load telemetry and peak-force analysis
- [ ] **IDEA-159** — Catch abort and safe-clearance logic
- [ ] **IDEA-160** — Missed-catch divert procedure
- [ ] **IDEA-161** — Landing burn ignition window
- [ ] **IDEA-162** — Engine-out landing compensation
- [ ] **IDEA-163** — Ship landing-leg experimental configuration
- [ ] **IDEA-164** — Water landing contact and buoyancy approximation
- [ ] **IDEA-165** — Post-recovery safeing and vehicle handover

## Mechazilla and ground equipment

- [ ] **IDEA-166** — Independent tower structure and collision geometry
- [ ] **IDEA-167** — Tower wind loading and sway approximation
- [ ] **IDEA-168** — Chopstick arm articulation
- [ ] **IDEA-169** — Chopstick grip pad compliance
- [ ] **IDEA-170** — Tower carriage winch and rail system
- [ ] **IDEA-171** — Quick-disconnect arm animation
- [ ] **IDEA-172** — Ship propellant transfer arm
- [ ] **IDEA-173** — Booster propellant transfer interfaces
- [ ] **IDEA-174** — Cryogenic storage farm and pumps
- [ ] **IDEA-175** — High-pressure gas storage and distribution
- [ ] **IDEA-176** — Water deluge reservoir and pumps
- [ ] **IDEA-177** — Flame trench or deflector infrastructure variants
- [ ] **IDEA-178** — Launch mount and hold-down clamps
- [ ] **IDEA-179** — Ground power and data umbilicals
- [ ] **IDEA-180** — Ground equipment fault and maintenance states

## Launch sites and geography

- [ ] **IDEA-181** — Boca Chica / Starbase terrain and coastal setting
- [ ] **IDEA-182** — Kennedy Space Center / Cape Canaveral region
- [ ] **IDEA-183** — NASA Vehicle Assembly Building landmark
- [ ] **IDEA-184** — Distant static Artemis/SLS display prop
- [ ] **IDEA-185** — Separate Kennedy-area Starship facilities
- [ ] **IDEA-186** — Dedicated Florida Falcon 9 launch complex
- [ ] **IDEA-187** — Florida booster landing and recovery zones
- [ ] **IDEA-188** — Experimental compact Falcon 9 catch-arm at Boca Chica
- [ ] **IDEA-189** — Landing zones and exclusion areas
- [ ] **IDEA-190** — Roads, access gates and security perimeter
- [ ] **IDEA-191** — Coastal water depth and shoreline variation
- [ ] **IDEA-192** — Regional terrain elevation data
- [ ] **IDEA-193** — Launch-site selectable weather profiles
- [ ] **IDEA-194** — Site-specific launch constraints
- [ ] **IDEA-195** — Future optional sites through data-driven definitions

## World simulation and persistence

- [ ] **IDEA-196** — Exactly four independent persistent Worlds
- [ ] **IDEA-197** — World creation, naming and deletion safeguards
- [ ] **IDEA-198** — Continuous autosave with crash-safe checkpoints
- [ ] **IDEA-199** — Per-World vehicle and facility ownership
- [ ] **IDEA-200** — Per-World damage and repair persistence
- [ ] **IDEA-201** — Per-World weather and environment state
- [ ] **IDEA-202** — Per-World mission and flight state
- [ ] **IDEA-203** — Per-World time and celestial state
- [ ] **IDEA-204** — World snapshot integrity checks
- [ ] **IDEA-205** — Save migration between game versions
- [ ] **IDEA-206** — Corrupt-save detection and recovery copy
- [ ] **IDEA-207** — Autosave status and last-save indicator
- [ ] **IDEA-208** — World isolation automated test suite
- [ ] **IDEA-209** — World-specific scenario setup
- [ ] **IDEA-210** — World reset with explicit confirmation

## Sandbox activities and scenarios

- [ ] **IDEA-211** — Free-flight sandbox scenarios
- [ ] **IDEA-212** — Launch rehearsal scenarios
- [ ] **IDEA-213** — Booster-only flight experiments
- [ ] **IDEA-214** — Ship-only flight experiments
- [ ] **IDEA-215** — Integrated stack test campaigns
- [ ] **IDEA-216** — Engine-out challenge scenarios
- [ ] **IDEA-217** — High-wind launch scenarios
- [ ] **IDEA-218** — Off-nominal staging experiments
- [ ] **IDEA-219** — Tower catch precision practice
- [ ] **IDEA-220** — Water recovery practice
- [ ] **IDEA-221** — Orbital insertion practice
- [ ] **IDEA-222** — Rendezvous and docking sandbox
- [ ] **IDEA-223** — Payload deployment experiments
- [ ] **IDEA-224** — Ground operations and servicing sandbox
- [ ] **IDEA-225** — User-authored scenario definitions

## Mission control and telemetry

- [ ] **IDEA-226** — Mission control wall display
- [ ] **IDEA-227** — Live countdown and mission elapsed time
- [ ] **IDEA-228** — Vehicle status and phase banner
- [ ] **IDEA-229** — Per-engine thrust and health grid
- [ ] **IDEA-230** — Tank pressure and propellant gauges
- [ ] **IDEA-231** — Attitude and angular-rate instruments
- [ ] **IDEA-232** — Altitude, velocity and acceleration plots
- [ ] **IDEA-233** — Dynamic pressure and heating plots
- [ ] **IDEA-234** — Orbit map and ground track
- [ ] **IDEA-235** — Stage separation event timeline
- [ ] **IDEA-236** — Recovery destination and catch status
- [ ] **IDEA-237** — Event callouts and caution/warning/advisory hierarchy
- [ ] **IDEA-238** — Telemetry channel selection
- [ ] **IDEA-239** — Custom telemetry page layouts
- [ ] **IDEA-240** — Exportable mission telemetry logs

## Cameras and broadcast presentation

- [ ] **IDEA-241** — Chase camera with damped tracking
- [ ] **IDEA-242** — Long-lens ground tracking camera
- [ ] **IDEA-243** — Tower-mounted launch camera
- [ ] **IDEA-244** — Pad camera with selectable viewpoints
- [ ] **IDEA-245** — Booster return camera
- [ ] **IDEA-246** — Ship entry camera
- [ ] **IDEA-247** — Mechazilla catch camera
- [ ] **IDEA-248** — Orbital external camera
- [ ] **IDEA-249** — Cockpit or internal camera concept
- [ ] **IDEA-250** — Camera director with event-based cuts
- [ ] **IDEA-251** — Picture-in-picture camera feeds
- [ ] **IDEA-252** — Camera shake driven by physical events
- [ ] **IDEA-253** — Lens focal length and focus controls
- [ ] **IDEA-254** — Broadcast-style lower thirds and event cards
- [ ] **IDEA-255** — User-configurable livestream-inspired overlay theme

## World visuals and environment

- [ ] **IDEA-256** — Physically based terrain materials
- [ ] **IDEA-257** — Coastal water and shoreline interaction
- [ ] **IDEA-258** — Volumetric cloud layers
- [ ] **IDEA-259** — Dynamic cloud shadows
- [ ] **IDEA-260** — Sunrise, daylight, dusk and night cycles
- [ ] **IDEA-261** — Physically plausible sky and atmospheric scattering
- [ ] **IDEA-262** — Moon and starfield rendering
- [ ] **IDEA-263** — Weather fronts moving across the map
- [ ] **IDEA-264** — Rain and wet-surface response
- [ ] **IDEA-265** — Lightning and storm visibility
- [ ] **IDEA-266** — Dust, smoke and ground debris
- [ ] **IDEA-267** — Launch plume lighting on nearby structures
- [ ] **IDEA-268** — Heat distortion near engines
- [ ] **IDEA-269** — Night lighting and facility illumination
- [ ] **IDEA-270** — Seasonal or regional environment variations

## Vehicle visuals and animation

- [ ] **IDEA-271** — Procedural stainless-steel material response
- [ ] **IDEA-272** — Tile layout and tile seam detail
- [ ] **IDEA-273** — Ship flap hinge and actuator animation
- [ ] **IDEA-274** — Booster grid-fin deployment animation
- [ ] **IDEA-275** — Landing and catch interface detail
- [ ] **IDEA-276** — Engine gimbal animation
- [ ] **IDEA-277** — Cryogenic frost and condensation
- [ ] **IDEA-278** — Ice shedding and falling debris
- [ ] **IDEA-279** — Surface soot and heat staining
- [ ] **IDEA-280** — Damage decals tied to actual events
- [ ] **IDEA-281** — Panel deformation and missing tile visuals
- [ ] **IDEA-282** — Vehicle inspection camera mode
- [ ] **IDEA-283** — LOD tiers for vehicle and engine detail
- [ ] **IDEA-284** — Shadow and reflection quality tiers
- [ ] **IDEA-285** — Asset scale and origin validation tooling

## Audio and communications

- [ ] **IDEA-286** — Engine start sequence audio layers
- [ ] **IDEA-287** — Raptor thrust audio by throttle and distance
- [ ] **IDEA-288** — Doppler shift for moving vehicles
- [ ] **IDEA-289** — Atmospheric muffling and occlusion
- [ ] **IDEA-290** — Structural tower and chopstick mechanical audio
- [ ] **IDEA-291** — Cryogenic venting and pump audio
- [ ] **IDEA-292** — Water deluge and flame deflector audio
- [ ] **IDEA-293** — Radio loops with original fictional callouts
- [ ] **IDEA-294** — Mission control event tones
- [ ] **IDEA-295** — Warning and caution sound priorities
- [ ] **IDEA-296** — Wind and storm ambience
- [ ] **IDEA-297** — Interior vehicle vibration audio
- [ ] **IDEA-298** — 3D spatial audio sources
- [ ] **IDEA-299** — Audio mix presets for headphones and speakers
- [ ] **IDEA-300** — Captions and visual equivalents for key audio cues

## User interface and accessibility

- [ ] **IDEA-301** — Touch-first flight control layout
- [ ] **IDEA-302** — Repositionable HUD panels
- [ ] **IDEA-303** — Scalable text and telemetry density
- [ ] **IDEA-304** — Colour-blind-safe status indicators
- [ ] **IDEA-305** — High-contrast instrument mode
- [ ] **IDEA-306** — Left-handed control layout
- [ ] **IDEA-307** — Customisable button mapping
- [ ] **IDEA-308** — Separate camera and flight-control sensitivity
- [ ] **IDEA-309** — Contextual tooltips for aerospace terms
- [ ] **IDEA-310** — On-screen control hints
- [ ] **IDEA-311** — Pause and simulation-speed controls
- [ ] **IDEA-312** — Accessible warning captions
- [ ] **IDEA-313** — Minimal HUD and expert HUD modes
- [ ] **IDEA-314** — Tutorial overlays without career progression
- [ ] **IDEA-315** — Settings search and reset-to-default controls

## Android performance and device support

- [ ] **IDEA-316** — Galaxy A15 5G performance baseline
- [ ] **IDEA-317** — Renderer comparison benchmark
- [ ] **IDEA-318** — Dynamic resolution scaling
- [ ] **IDEA-319** — Adaptive render scale based on frame time
- [ ] **IDEA-320** — Vehicle and environment LOD streaming
- [ ] **IDEA-321** — Distance-based shadow quality
- [ ] **IDEA-322** — GPU particle budget controls
- [ ] **IDEA-323** — Thermal throttling-aware quality profile
- [ ] **IDEA-324** — Memory budget and leak monitoring
- [ ] **IDEA-325** — Background/resume simulation handling
- [ ] **IDEA-326** — Touch input latency measurement
- [ ] **IDEA-327** — Battery and frame pacing profile
- [ ] **IDEA-328** — Low-memory asset fallback
- [ ] **IDEA-329** — Device capability detection
- [ ] **IDEA-330** — Automated APK smoke-test instrumentation

## Ground operations and servicing

- [ ] **IDEA-331** — Vehicle arrival and transport to pad
- [ ] **IDEA-332** — Stacking and destacking operations
- [ ] **IDEA-333** — Engine inspection and replacement
- [ ] **IDEA-334** — Tile inspection and replacement
- [ ] **IDEA-335** — Flap actuator servicing
- [ ] **IDEA-336** — RCS system inspection
- [ ] **IDEA-337** — Propellant loading and drain operations
- [ ] **IDEA-338** — Cryogenic vent and purge operations
- [ ] **IDEA-339** — Booster engine bay inspection
- [ ] **IDEA-340** — Ship engine bay inspection
- [ ] **IDEA-341** — Ground support equipment setup
- [ ] **IDEA-342** — Post-flight damage assessment
- [ ] **IDEA-343** — Repair queue and service duration simulation
- [ ] **IDEA-344** — Vehicle readiness state and checklists
- [ ] **IDEA-345** — Persistent turnaround state per World

## Payloads, cargo and future missions

- [ ] **IDEA-346** — Generic payload mass and geometry editor
- [ ] **IDEA-347** — Payload fairing or adapter concepts where appropriate
- [ ] **IDEA-348** — Satellite deployment fixtures
- [ ] **IDEA-349** — Cargo bay layout editor
- [ ] **IDEA-350** — Payload centre-of-mass visualisation
- [ ] **IDEA-351** — Payload separation impulse configuration
- [ ] **IDEA-352** — Multiple payload deployment sequence
- [ ] **IDEA-353** — Orbital payload release telemetry
- [ ] **IDEA-354** — Uncrewed cargo mission scenarios
- [ ] **IDEA-355** — Lunar transfer mission planning
- [ ] **IDEA-356** — Lunar lander interface concept
- [ ] **IDEA-357** — On-orbit propellant transfer demonstration
- [ ] **IDEA-358** — Depot and tanker vehicle roles
- [ ] **IDEA-359** — Long-duration orbital storage scenarios
- [ ] **IDEA-360** — Payload collision and clearance validation

## Science, realism and educational tools

- [ ] **IDEA-361** — Real-world versus gameplay approximation labels
- [ ] **IDEA-362** — Source and confidence field for vehicle parameters
- [ ] **IDEA-363** — Unit conversion and dimensional checks
- [ ] **IDEA-364** — Orbital mechanics explainer panels
- [ ] **IDEA-365** — Flight phase educational annotations
- [ ] **IDEA-366** — Aerodynamic force vector display
- [ ] **IDEA-367** — Propulsion cycle schematic
- [ ] **IDEA-368** — Engine performance comparison tool
- [ ] **IDEA-369** — Launch site reference overlays
- [ ] **IDEA-370** — Historical test-flight configuration library
- [ ] **IDEA-371** — Realistic uncertainty ranges for unknown values
- [ ] **IDEA-372** — Simulation fidelity settings by subsystem
- [ ] **IDEA-373** — Physics experiment recording
- [ ] **IDEA-374** — Parameter sweep and sensitivity analysis
- [ ] **IDEA-375** — Instructor-configurable sandbox demonstrations

## Cloud QA, analytics and developer tools

- [ ] **IDEA-376** — 40-role specialist QA agent architecture
- [ ] **IDEA-377** — Deterministic scenario seeds
- [ ] **IDEA-378** — Agent-specific mission objectives
- [ ] **IDEA-379** — Independent agent run isolation
- [ ] **IDEA-380** — Structured telemetry batch ingestion
- [ ] **IDEA-381** — Cloudflare Worker health and readiness checks
- [ ] **IDEA-382** — D1 run and bug index
- [ ] **IDEA-383** — R2 immutable raw telemetry storage
- [ ] **IDEA-384** — Bug fingerprinting and duplicate grouping
- [ ] **IDEA-385** — Automatic regression scenario generation
- [ ] **IDEA-386** — Failure replay through deterministic re-simulation (not a player replay mode)
- [ ] **IDEA-387** — Agent confidence and evidence scoring
- [ ] **IDEA-388** — Cross-run trend and anomaly detection
- [ ] **IDEA-389** — Human-reviewed patch proposal workflow
- [ ] **IDEA-390** — QA dashboard with run status and failure heatmaps

## Reliability, safety and release engineering

- [ ] **IDEA-391** — Crash-safe save writes
- [ ] **IDEA-392** — Simulation watchdog and hang detection
- [ ] **IDEA-393** — Telemetry schema versioning
- [ ] **IDEA-394** — Worker authentication and rate limiting
- [ ] **IDEA-395** — Secret-free diagnostic bundles
- [ ] **IDEA-396** — Offline-first operation when cloud services are unavailable
- [ ] **IDEA-397** — Network retry with bounded backoff
- [ ] **IDEA-398** — Data retention and deletion policy
- [ ] **IDEA-399** — Automated dependency and licence inventory
- [ ] **IDEA-400** — Asset provenance manifest
- [ ] **IDEA-401** — CI import and parse validation
- [ ] **IDEA-402** — CI headless flight regression suite
- [ ] **IDEA-403** — APK signing and checksum verification
- [ ] **IDEA-404** — Release candidate device test checklist
- [ ] **IDEA-405** — Known-limitations and evidence-backed release report

## Expansion template

Add new ideas using the next unused `IDEA-NNN` identifier. Use concise names here; promote selected items into full feature specifications with:
- Player or developer value
- Current implementation state and evidence
- Target behaviour and edge cases
- Technical design and affected files
- Dependencies and sequencing
- Complexity and risk
- Android performance/memory impact
- Acceptance criteria and regression tests
- Manual device verification
- Status and linked commits/issues

## Future GPT session instructions

When returning to this document:
1. Read the current repository state and canonical design docs before proposing implementation.
2. Check whether each idea already exists, is partially implemented, is only documented, is broken, or is absent.
3. Never overwrite verified project decisions with generic suggestions.
4. Add ideas freely, but label speculative or technically uncertain concepts.
5. Prioritise foundations and dependency chains over flashy isolated features.
6. Preserve the four-World contract and the explicit exclusions.
7. Keep all changes reviewable; do not merge pull requests or deploy services without explicit approval.
