# Ultimate Feature Implementation Masterplan — Mega Idea Bank

> **Purpose:** A large, expandable idea bank for future GPT planning, engineering sessions and prioritisation.  
> **Branch:** `feature/flight-test-farm-cloudflare`  
> **Catalogue size:** 650 initial ideas across 29 systems (including a 200-task deep Starship design expansion).  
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


## Heavy Ship design and visual fidelity

This is the dedicated design backlog for the **Starship upper stage (Ship)**. It is deliberately separate from the Super Heavy booster section: Ship has four aerodynamic body flaps, a windward thermal-protection system and a six-engine aft arrangement; Super Heavy has its own booster geometry, grid fins and engine layout. Do not transfer booster grid-fin details onto Ship.

**Existing project baseline:** the canonical [Starship V3 visual, recovery and camera reference](STARSHIP_V3_VISUAL_AND_CAMERA_REFERENCE.md) records the current 52.1 m × 9.0 m V3 envelope, ogive nose, four-flap arrangement, estimated flap geometry, windward tile coverage, aft-hinge details, six-engine arrangement, candidate asset research and licence caveats. The master game plan also records a procedural Godot prototype with a 52.1 m collision envelope and independently moving flap assemblies. These are the documented baseline, not proof that every visual detail below is finished or visually verified on the target phone. Future work must inspect the current mesh, textures, scenes and device captures before changing status.

**Accuracy and evidence rules:** use SpaceX first-party public updates for confirmed design changes and visible configuration; use the repository's existing reference document and cited public photo-measurement research for carefully labelled estimates; never present community measurements as SpaceX-issued CAD. Keep V1, V2, V3 and provisional future configurations distinct. Unknown dimensions must remain unknown or explicitly estimated. A recognisable silhouette and correct component placement take priority over decorative detail.

### Ship geometry, silhouette and generation accuracy

- [ ] **IDEA-406** — Generation-specific Ship model definitions for historically distinct V1, V2 and V3 configurations
- [ ] **IDEA-407** — V3 Ship master dimensions and proportion checks using the documented 52.1 m height and 9.0 m diameter envelope
- [ ] **IDEA-408** — Accurate ogive nose profile with a smooth, continuous transition into the cylindrical payload-bay barrel
- [ ] **IDEA-409** — Correct barrel length, shoulder transitions, tank-section proportions and aft-skirt silhouette
- [ ] **IDEA-410** — Separate forward and aft dome geometry represented beneath the exterior skin where visible or useful for inspection
- [ ] **IDEA-411** — Longitudinal alignment, radial orientation and consistent model origin/pivot conventions across all Ship components
- [ ] **IDEA-412** — Silhouette comparison views against dated, generation-matched public reference photographs

### Forward and aft flap construction

- [ ] **IDEA-413** — Forward flap panel outlines based on the V2/V3 swept, tapered, four-sided panel shape rather than generic triangular fins
- [ ] **IDEA-414** — Forward flap hinge placement and leeward-biased angular separation, using the repository's approximately 98°/262° photo-derived reference as an estimate
- [ ] **IDEA-415** — Aft flap panel outlines, larger span and taper, with the two hinges positioned opposite one another
- [ ] **IDEA-416** — Four independently articulated Ship flaps with correct hinge axes, travel limits, neutral positions and aerodynamic/visual orientation
- [ ] **IDEA-417** — Detailed forward and aft hinge assemblies, including root fairings, hinge stations, actuator links and camera/sensor proxies where supported by references
- [ ] **IDEA-418** — V3 aft-flap actuator visual architecture showing one actuator with three motors per flap, matching SpaceX's public V3 change description
- [ ] **IDEA-419** — Static aerodynamic strips and flap-to-hull transition geometry that close gaps without making the panels look like oversized boxes
- [ ] **IDEA-420** — Correct flap edge profiles, thickness, rounded edges and aft-panel taper, with forward and aft flap construction treated separately

### Heat shield and stainless-steel surface treatment

- [ ] **IDEA-421** — Correct windward-only heat-shield coverage boundaries for the selected Ship generation, including the wider wrap around the nose
- [ ] **IDEA-422** — Individually readable hexagonal thermal-protection tiles with consistent orientation, scale, stagger and curvature across the hull and nose
- [ ] **IDEA-423** — Small tile gaps, pin/attachment indications and expansion-aware seams without exaggerated black outlines
- [ ] **IDEA-424** — Ceramic tile material with restrained charcoal/black variation, realistic roughness and subtle per-tile surface differences
- [ ] **IDEA-425** — Special transition geometry at nose, dome, skirt and flap boundaries so tile rows terminate cleanly rather than stretching or clipping
- [ ] **IDEA-426** — Bare leeward stainless-steel surfaces kept visually distinct from the tiled windward side, including correct flap-face treatment
- [ ] **IDEA-427** — Brushed stainless-steel PBR material with directional grain, restrained roughness variation and physically plausible metallic response
- [ ] **IDEA-428** — Environment-dependent reflections that reveal the cylindrical form without turning the hull into a mirror or chrome tube
- [ ] **IDEA-429** — Believable weld seams, barrel-section joins, panel transitions and manufacturing marks placed from reference evidence rather than random procedural noise
- [ ] **IDEA-430** — Cryogenic frost, condensation, water streaks and transient ground-test weathering that respond to vehicle state and environment
- [ ] **IDEA-431** — Controlled soot, heat tint, tile discoloration and re-entry wear tied to simulated flight/thermal events rather than permanent decorative grime

### Aft end, docking and visible systems

- [ ] **IDEA-432** — Generation-appropriate external service details, access covers, vents, ports and attachment features with no invented pseudo-text
- [ ] **IDEA-433** — Four V3 docking drogue locations and visible recess/rim details on the leeward side, with deployment state only where supported
- [ ] **IDEA-434** — V3 propellant-transfer connection locations and covers represented distinctly from docking hardware
- [ ] **IDEA-435** — Aft reaction-control outlets and hinge-region routing shown as clearly labelled visual proxies wherever exact public geometry is unavailable
- [ ] **IDEA-436** — Clean V3 aft-end close-out and service routing, avoiding obsolete V1/V2 engine-shroud geometry where SpaceX's V3 updates show it has been removed
- [ ] **IDEA-437** — Correct V3 six-engine Ship arrangement: three sea-level Raptors and three larger vacuum Raptors, with historically appropriate alternatives for earlier generations
- [ ] **IDEA-438** — Engine mount, nozzle, skirt and plume-clearance geometry checked from underside and three-quarter reference views

### Texturing, asset pipeline and visual verification

- [ ] **IDEA-439** — Dedicated front, side, rear, top, underside and three-quarter visual review cameras for checking Ship proportions and flap placement
- [ ] **IDEA-440** — Clean UV layout and texture-atlas plan separating steel, tile, flap, hinge, aft-end and decal material regions
- [ ] **IDEA-441** — Consistent normal, roughness and metallic maps that preserve tile relief and steel grain without noisy or melted-looking surfaces
- [ ] **IDEA-442** — Non-destructive decal and marking layers for serials, test patches, warning labels and temporary markings only when a specific reference supports them
- [ ] **IDEA-443** — PBR material calibration under daylight, overcast, sunset, pad lighting and orbital lighting so the Ship remains recognisably stainless steel
- [ ] **IDEA-444** — Mobile-optimised Ship mesh LODs that preserve the nose, four-flap silhouette, tile boundary and engine arrangement at gameplay distances
- [ ] **IDEA-445** — Automated silhouette, proportion, flap-count, flap-position and tile-coverage checks against versioned reference measurements
- [ ] **IDEA-446** — Dated reference-photo board and measurement notes for each Ship generation, with camera angle and uncertainty recorded
- [ ] **IDEA-447** — Per-component evidence tags distinguishing SpaceX-confirmed details, measured estimates, inferred geometry and game-designed visual proxies
- [ ] **IDEA-448** — Asset-level licence and attribution checks before importing or redistributing any external Ship mesh, texture, photograph or reference-derived asset
- [ ] **IDEA-449** — Galaxy A15 texture-memory, material-count, draw-call and shader-cost budgets for the high-, medium- and low-detail Ship models
- [ ] **IDEA-450** — Ship inspection mode with close-up selectable views of nose, tile boundary, forward flaps, aft flaps, docking hardware and engine bay

**Reference set and source boundaries:**
- SpaceX official Starship vehicle page: https://www.spacex.com/vehicles/starship
- SpaceX official V3 update, including the aft-flap actuator redesign, removal of individual engine shrouds, improved RCS and docking/propellant-transfer additions: https://www.spacex.com/updates
- Existing project evidence and candidate-asset review: [Starship V3 visual, recovery and camera reference](STARSHIP_V3_VISUAL_AND_CAMERA_REFERENCE.md)
- Community dimension/photo-analysis reference used only for cross-checking estimated flap and tile geometry: https://github.com/spacecraft-models/starship
- Project rights policy: [Research Sources, Licences and Attribution](RESEARCH_SOURCES.md)

SpaceX public material is factual reference, not an asset licence. The spacecraft-models repository's geometry is not approved for redistribution by this project; use its published measurements as research only unless the author provides a clear applicable licence or permission. A visually accurate independent model should be built or sourced under a verified licence, then retopologised, textured and tested for Android.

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


## Deep Starship design and engineering backlog — 200 additional tasks

This expansion adds 200 detailed tasks to take the Ship design beyond a broad visual checklist. It covers reference research, generation control, hull construction, the four flaps, heat shield, the full V3 Raptor cluster, engine materials, animation, plume behaviour, propulsion physics, RCS, docking and propellant-transfer interfaces.

**Scope:** Starship upper stage / Ship only. Super Heavy remains a separate vehicle and must not inherit Ship flap, engine-count or hull assumptions. V3/Block 3 is the primary target; earlier generations must remain separate variants. SpaceX does not publish complete CAD or all internal dimensions/performance data, so estimates and simulator-only geometry must be labelled honestly.

### Reference research and configuration control
- [ ] **IDEA-451** — dated source register
- [ ] **IDEA-452** — generation matrix for V1 V2 V3
- [ ] **IDEA-453** — master coordinate frame
- [ ] **IDEA-454** — 52 m published height reconciliation
- [ ] **IDEA-455** — 9 m diameter validation
- [ ] **IDEA-456** — nose barrel skirt dimensional breakdown
- [ ] **IDEA-457** — uncertainty ranges for estimates
- [ ] **IDEA-458** — orthographic reference sheets
- [ ] **IDEA-459** — photo station map
- [ ] **IDEA-460** — prototype versus flight vehicle distinctions
- [ ] **IDEA-461** — source URL and capture date metadata
- [ ] **IDEA-462** — confirmed versus inferred feature tags
- [ ] **IDEA-463** — confidence score per dimension
- [ ] **IDEA-464** — prevent cross-generation geometry mixing
- [ ] **IDEA-465** — scale references for photo measurements
- [ ] **IDEA-466** — reference approval checklist
- [ ] **IDEA-467** — copyright-safe source thumbnails
- [ ] **IDEA-468** — generation-to-asset manifest
- [ ] **IDEA-469** — automated metadata validation
- [ ] **IDEA-470** — unresolved geometry research register

### Hull and primary structure
- [ ] **IDEA-471** — controlled multi-section ogive curve
- [ ] **IDEA-472** — nose tip radius comparison
- [ ] **IDEA-473** — nose-to-barrel tangent continuity
- [ ] **IDEA-474** — 9 m cylindrical barrel
- [ ] **IDEA-475** — separate outer skin and tank envelope
- [ ] **IDEA-476** — forward tank dome geometry
- [ ] **IDEA-477** — aft tank dome geometry
- [ ] **IDEA-478** — common dome representation where evidenced
- [ ] **IDEA-479** — separate methane and oxygen volumes
- [ ] **IDEA-480** — distinct aft thrust structure
- [ ] **IDEA-481** — aft skirt taper and ring transitions
- [ ] **IDEA-482** — V3 skirt lower rim geometry
- [ ] **IDEA-483** — longitudinal barrel weld seams
- [ ] **IDEA-484** — circumferential weld bands
- [ ] **IDEA-485** — subtle manufacturing panel variation
- [ ] **IDEA-486** — close-range circularity validation
- [ ] **IDEA-487** — nose barrel skirt orthographic checks
- [ ] **IDEA-488** — inspection cutaway internal surfaces
- [ ] **IDEA-489** — independent render and collision meshes
- [ ] **IDEA-490** — automated height diameter and centreline tests

### Four-flap geometry and mechanisms
- [ ] **IDEA-491** — generation-specific forward flap drawings
- [ ] **IDEA-492** — generation-specific aft flap drawings
- [ ] **IDEA-493** — ogive-conforming forward flap root
- [ ] **IDEA-494** — swept forward leading edge
- [ ] **IDEA-495** — forward trailing edge and tip chord
- [ ] **IDEA-496** — aft flap span and taper
- [ ] **IDEA-497** — distinct forward and aft thickness
- [ ] **IDEA-498** — realistic bevelled flap edges
- [ ] **IDEA-499** — curved forward flap skin
- [ ] **IDEA-500** — separate aft flap skin and ribs
- [ ] **IDEA-501** — forward hinge longitudinal stations
- [ ] **IDEA-502** — aft hinge multi-station layout
- [ ] **IDEA-503** — generation-specific hinge azimuths
- [ ] **IDEA-504** — hinge barrels pins and brackets
- [ ] **IDEA-505** — actuator housing scale and orientation
- [ ] **IDEA-506** — V3 three-motor aft actuator arrangement
- [ ] **IDEA-507** — actuator rods with extension travel
- [ ] **IDEA-508** — measured flap rotation envelopes
- [ ] **IDEA-509** — four independently articulated flaps
- [ ] **IDEA-510** — flap mesh hinge and telemetry synchronisation

### Flap dynamics and aerodynamic fidelity
- [ ] **IDEA-511** — separate visual and aerodynamic surfaces
- [ ] **IDEA-512** — commanded flap angle and rate limits
- [ ] **IDEA-513** — independent forward/aft aerodynamic authority
- [ ] **IDEA-514** — flap force application points
- [ ] **IDEA-515** — dynamic-pressure dependent effectiveness
- [ ] **IDEA-516** — angle-of-attack dependent response
- [ ] **IDEA-517** — actuator lag and response time
- [ ] **IDEA-518** — actuator saturation under load
- [ ] **IDEA-519** — asymmetric degraded actuator response
- [ ] **IDEA-520** — optional jam/failure scenarios
- [ ] **IDEA-521** — commanded versus measured flap telemetry
- [ ] **IDEA-522** — generation-specific tile coverage on flaps
- [ ] **IDEA-523** — steel leeward flap material
- [ ] **IDEA-524** — root fairings and transition strips
- [ ] **IDEA-525** — leading-edge cap geometry
- [ ] **IDEA-526** — hinge shadow gaps and clearances
- [ ] **IDEA-527** — full-envelope hull intersection tests
- [ ] **IDEA-528** — neutral and extreme pose silhouette tests
- [ ] **IDEA-529** — event-driven flap damage states
- [ ] **IDEA-530** — flap inspection view

### Thermal protection and tile engineering
- [ ] **IDEA-531** — V3 windward coverage map
- [ ] **IDEA-532** — distinct leeward bare steel
- [ ] **IDEA-533** — staggered hexagonal tile topology
- [ ] **IDEA-534** — curvature-aware tile dimensions
- [ ] **IDEA-535** — ogive-wrapped tile rows
- [ ] **IDEA-536** — continuous nose-to-barrel tile orientation
- [ ] **IDEA-537** — tile thickness and relief
- [ ] **IDEA-538** — realistic expansion gaps
- [ ] **IDEA-539** — tile attachment details where evidenced
- [ ] **IDEA-540** — forward flap root tile cut-outs
- [ ] **IDEA-541** — aft flap root tile cut-outs
- [ ] **IDEA-542** — clean skirt and nose tile terminations
- [ ] **IDEA-543** — restrained ceramic material variation
- [ ] **IDEA-544** — ceramic normal and roughness maps
- [ ] **IDEA-545** — local tile chip and crack damage
- [ ] **IDEA-546** — per-tile thermal state
- [ ] **IDEA-547** — heat-history-driven discoloration
- [ ] **IDEA-548** — missing tile with visible substrate
- [ ] **IDEA-549** — inspection overlay for tile identity and condition
- [ ] **IDEA-550** — multi-angle coverage validation

### Raptor cluster and external engine geometry
- [ ] **IDEA-551** — V3 underside engine reference sheet
- [ ] **IDEA-552** — exactly three V3 sea-level Raptors
- [ ] **IDEA-553** — exactly three V3 Raptor Vacuum engines
- [ ] **IDEA-554** — generation-specific earlier engine layouts
- [ ] **IDEA-555** — documented radial engine coordinates
- [ ] **IDEA-556** — cluster symmetry and clearance checks
- [ ] **IDEA-557** — separate engine mount assemblies
- [ ] **IDEA-558** — sea-level chamber silhouette
- [ ] **IDEA-559** — vacuum chamber and extended nozzle silhouette
- [ ] **IDEA-560** — generation-specific nozzle geometry
- [ ] **IDEA-561** — smooth throat-to-exit expansion profile
- [ ] **IDEA-562** — nozzle wall and rolled lip
- [ ] **IDEA-563** — engine gimbal rings and pivots
- [ ] **IDEA-564** — visible actuator hardware
- [ ] **IDEA-565** — publicly evidenced feedline proxies
- [ ] **IDEA-566** — engine-bay thermal protection
- [ ] **IDEA-567** — V3 removal of obsolete individual shrouds
- [ ] **IDEA-568** — V3 aft close-out geometry
- [ ] **IDEA-569** — independent engine nodes and animation
- [ ] **IDEA-570** — engine cluster measurement tests

### Raptor detail, materials and variants
- [ ] **IDEA-571** — distinct sea-level and vacuum materials
- [ ] **IDEA-572** — heat-resistant exterior material regions
- [ ] **IDEA-573** — dark nozzle interior material
- [ ] **IDEA-574** — restrained weld flange and fastener detail
- [ ] **IDEA-575** — turbomachinery housing silhouettes
- [ ] **IDEA-576** — evidenced harnesses and sensor cables
- [ ] **IDEA-577** — gimbal actuator attachment points
- [ ] **IDEA-578** — reference-backed engine markings
- [ ] **IDEA-579** — prohibit invented pseudo-text and logos
- [ ] **IDEA-580** — separate bell gimbal mount nodes
- [ ] **IDEA-581** — high medium low engine meshes
- [ ] **IDEA-582** — normal maps for micro-detail
- [ ] **IDEA-583** — pad-lighting and plume-lighting material checks
- [ ] **IDEA-584** — developer engine-bay cutaway
- [ ] **IDEA-585** — confirmed versus interpreted Raptor 3 features
- [ ] **IDEA-586** — separate Raptor 2 and Raptor 3 assets
- [ ] **IDEA-587** — neutral test-article engine variant
- [ ] **IDEA-588** — state-driven nozzle thermal tint
- [ ] **IDEA-589** — maintenance condition visuals
- [ ] **IDEA-590** — engine component manifest

### Raptor animation and plume behaviour
- [ ] **IDEA-591** — gimbal animation driven by flight controls
- [ ] **IDEA-592** — mechanical gimbal travel limits
- [ ] **IDEA-593** — engine ignition and ramp-up states
- [ ] **IDEA-594** — controlled shutdown transient
- [ ] **IDEA-595** — plume driven by thrust and throttle
- [ ] **IDEA-596** — distinct sea-level and vacuum plume expansion
- [ ] **IDEA-597** — ambient-pressure plume variation
- [ ] **IDEA-598** — altitude-dependent shock diamonds
- [ ] **IDEA-599** — plume illumination on nearby assets
- [ ] **IDEA-600** — engine-bay heat shimmer
- [ ] **IDEA-601** — staggered engine start timing
- [ ] **IDEA-602** — individual flameout visual state
- [ ] **IDEA-603** — restart visual state
- [ ] **IDEA-604** — engine-out asymmetric plume
- [ ] **IDEA-605** — thermal nozzle glow
- [ ] **IDEA-606** — plume particles separate from physics
- [ ] **IDEA-607** — near and distant plume LODs
- [ ] **IDEA-608** — orbital vacuum plume
- [ ] **IDEA-609** — temporary chilldown frost
- [ ] **IDEA-610** — shared engine state for audio telemetry gimbal and plume

### Raptor propulsion physics and telemetry
- [ ] **IDEA-611** — separate sea-level and vacuum performance sets
- [ ] **IDEA-612** — source confidence for thrust and Isp
- [ ] **IDEA-613** — ambient-pressure performance calculation
- [ ] **IDEA-614** — engine throttle limits
- [ ] **IDEA-615** — ignition delay and spool-up
- [ ] **IDEA-616** — per-engine propellant mass flow
- [ ] **IDEA-617** — thrust vector from gimbal orientation
- [ ] **IDEA-618** — apply thrust at physical mount coordinates
- [ ] **IDEA-619** — off-axis thrust torque
- [ ] **IDEA-620** — engine-out thrust imbalance
- [ ] **IDEA-621** — per-engine chamber pressure telemetry
- [ ] **IDEA-622** — per-engine temperature telemetry
- [ ] **IDEA-623** — engine health ignition throttle and gimbal status
- [ ] **IDEA-624** — cumulative firing time and thermal cycles
- [ ] **IDEA-625** — configurable restart approximation
- [ ] **IDEA-626** — post-shutdown thermal soak
- [ ] **IDEA-627** — invalid-state ignition inhibits
- [ ] **IDEA-628** — feed starvation fault scenario
- [ ] **IDEA-629** — gimbal fault injection QA
- [ ] **IDEA-630** — cluster thrust and torque regression tests

### RCS, docking and aft-system detail
- [ ] **IDEA-631** — V3 RCS external reference board
- [ ] **IDEA-632** — evidence-labelled improved RCS architecture
- [ ] **IDEA-633** — visible RCS outlet proxies
- [ ] **IDEA-634** — aft hinge-region manifold proxies
- [ ] **IDEA-635** — RCS nozzle scale hierarchy
- [ ] **IDEA-636** — individual thruster transforms
- [ ] **IDEA-637** — physically consistent attitude jet vectors
- [ ] **IDEA-638** — separate RCS propellant use
- [ ] **IDEA-639** — configurable pulse timing approximation
- [ ] **IDEA-640** — thruster firing plume states
- [ ] **IDEA-641** — individual RCS group fault states
- [ ] **IDEA-642** — four V3 docking drogue locations
- [ ] **IDEA-643** — drogue recess rims and covers
- [ ] **IDEA-644** — optional deployment animation
- [ ] **IDEA-645** — distinct docking and transfer interfaces
- [ ] **IDEA-646** — V3 propellant-transfer port locations
- [ ] **IDEA-647** — future transfer alignment markers
- [ ] **IDEA-648** — unknown internal routing labelled unknown
- [ ] **IDEA-649** — inspection camera targets
- [ ] **IDEA-650** — RCS docking and flap intersection validation

**Acceptance standard:** selected work must be checked against the actual Godot meshes, materials, scenes, scripts and Android captures. Every major detail must carry an evidence classification: SpaceX-confirmed, photo-derived estimate, inferred geometry or simulator-only. The V3 model is not accepted until its silhouette, flap arrangement, tile coverage, aft layout and six-engine cluster pass reference comparison and remain within the Galaxy A15 performance budget.
