# Starship Flight Profiles and Launch-Site World Research

Status: research-backed implementation brief for the simulator. Public source data is not a substitute for SpaceX internal guidance, propellant budgets, CAD, or surveyed site coordinates.

## 1. Flight profile research

### Publicly observable mission sequence

SpaceX's published Starship flight-test timelines provide a useful event-order reference:
- Liftoff and ascent through maximum dynamic pressure.
- Super Heavy MECO and hot staging.
- Booster flip and boostback.
- Booster coast and landing burn / catch or water landing.
- Starship ascent, coast and payload operations where applicable.
- Entry, transition through transonic/subsonic flight, landing flip and landing burn.

Flight 10 publicly lists MECO at about 2:36, hot staging at 2:38, boostback start at 2:48, booster landing burn at 6:20, Starship engine cutoff at 8:57, entry at 47:29, and landing flip/landing burn in the final minutes. Flight 11 and later tests show that exact event times and objectives vary. Flight 13 reports all three landing engines relighting before a flip and controlled water landing. Flight 14 describes the first orbital flight and an intentional propellant-depletion experiment on the booster. These are event references, not a transferable propellant ledger.

Sources:
- https://www.spacex.com/launches/starship-flight-10
- https://www.spacex.com/launches/starship-flight-11/
- https://www.spacex.com/launches/starship-flight-13/
- https://www.spacex.com/launches/starship-flight-14/

### Simulator profiles to build and tune

1. **Pad-to-pad demonstration** — compact suborbital trajectory, powered descent and controlled touchdown. Primary demo profile.
2. **Low-energy return** — lower apogee and conservative lateral correction, preserving more landing reserve.
3. **High-energy demonstration** — higher target apogee / speed, tighter guidance, but only permitted when the online landing-reserve estimator predicts sufficient propellant.
4. **Booster RTLS / catch demonstration** — separate Super Heavy vehicle, boostback, entry and physical catch; must not be represented as Starship upper-stage flight.
5. **Orbital mission** — ascent, insertion, coast, deorbit, entry and landing; separate from the compact suborbital profile.

### Propellant policy

A 2–3% terminal residual is a *tuning objective*, not a fixed reserve rule. The autopilot must not target that number by cutting engines or falsifying fuel state. Add a reserve estimator that integrates:
- Remaining mass and propellant.
- Available engine count and thrust at current throttle.
- Vacuum / sea-level specific impulse model.
- Attitude rotation time and propellant used during flip.
- Braking impulse required from current vertical velocity and altitude.
- Lateral correction allowance, relight/start allowance, and contingency margin.
- Catch versus ground-touchdown terminal constraints.

The guidance should first satisfy a hard landing-reserve floor and only then optimise ascent cutoff to reduce residual. If the estimated landing requirement plus contingency exceeds remaining propellant, the vehicle should declare the profile infeasible and choose a safe divert / splashdown rather than chase the nominal 2–3% target.

A future QA matrix should sweep initial mass, engine-out state, thrust dispersion, Isp, descent velocity, wind, target offset, and flip delay. Acceptance should be based on no fuel starvation, bounded touchdown velocity, positive engine authority through the flip, no ground penetration, and terminal residual reported honestly. Ten repeatable nominal runs should be followed by off-nominal cases before labelling a profile error-free.

## 2. Boca Chica / Starbase site research

The FAA describes the Boca Chica Launch Site as a Vertical Launch Area (VLA) and Launch and Landing Control Center (LLCC). The LLCC is a two-storey building called Stargate, west of the VLA along State Highway 4 and adjacent to the manufacturing / production area. The setting is a coastal barrier-island environment with marsh, shallow open water, tidal flats, dunes, and sparse vegetation; it is not a dense tropical forest.

The FAA also documents the site as SpaceX-owned land near Brownsville and South Padre Island. The TCEQ permit site map labels facilities and infrastructure including Starhopper, Starship Test Stand A, the new bunker, OLP fuel-farm bunker, power/control building, vertical integration tower, retention basins, and drainage/discharge features.

Sources:
- https://www.faa.gov/space/stakeholder_engagement/spacex_starship/operations
- https://www.faa.gov/space/stakeholder_engagement/spacex_starship/starship_super_heavy
- https://www.tceq.texas.gov/downloads/permitting/wastewater/title-iv/tpdes/wq0005462000-spaceexplorationtechnologiescorp-starbaselaunchpadsite-cameron-tpdes-adminpackage-corrected2-081424.pdf

Implementation note: the current scenery pass adds a coarse, clearly named industrial campus, Stargate control-centre massing, tank farm, retention ponds, service roads, coastal scrub, low dunes and ocean backdrop. These are scale/readability proxies, not exact surveyed footprints. The launch pad and tower remain the primary close-up geometry. Future passes should use georeferenced imagery / elevation data and measured public site plans where licensing permits.

## 3. Kennedy Space Center research

KSC needs to read as a broad NASA launch complex rather than a single VAB prop. The facilities map identifies Launch Complex 39, LC-39B, the Crawlerway, the VAB / industrial area, turn basin and associated roads. The existing simulator VAB and static SLS stack are a first landmark pass only.

Recommended staged additions:
- VAB and crawlerway, with crawler-transporter-scale paving.
- LC-39B and SLS pad structures as a distinct NASA complex.
- LC-39A as a separate pad/industrial zone; do not imply SpaceX Starship infrastructure there without a distinct future-era scenario.
- KSC industrial area, turn basin, waterways, access roads, wetlands, pine flatwoods and palmetto scrub.
- NASA perimeter fences, service roads, lighting and signage.

Sources:
- https://public.ksc.nasa.gov/socs/wp-content/uploads/sites/31/2024/07/SOCS-Contract-Presolicitation-Conference-Photo-Tour-Presentation.pdf
- https://ntrs.nasa.gov/api/citations/20250006913/downloads/Revised_FS3_SAPR_2024%20Update_Rev0_202505.pdf

## 4. Terrain, satellite and data strategy

Use a layered world pipeline rather than a single flat plane:
1. Base elevation / terrain mesh from appropriately licensed elevation data.
2. Satellite or aerial imagery as a low-resolution albedo layer, with manual cleanup and mipmapped tiles.
3. Separate water bodies and shoreline geometry.
4. Roads / pads / hardstands as vector overlays.
5. Buildings from measured public footprints where available, otherwise explicitly approximate modular assets.
6. Biome-specific vegetation density: coastal scrub and dunes at Boca Chica; wetlands, pine flatwoods and palmetto at KSC.
7. Distance-based LOD, instancing and texture streaming for the Android performance budget.

Do not bundle Google Maps / Google Earth tiles or other imagery without checking its licence and attribution requirements. Keep source imagery metadata, resolution, date, coordinate reference system, and licence in an asset manifest. Prefer public-domain / permissively licensed USGS, NASA, NOAA and other government elevation or imagery sources where coverage and terms fit.

## 5. Accuracy and QA boundaries

- Publicly published event timelines are suitable for phase ordering and rough elapsed-time targets, not precise engine-level fuel flow.
- The current code models only the Starship upper stage; independent Super Heavy dynamics, hot staging and a physical booster catch remain separate work.
- The current landing/catch path must be validated with continuous physics runs before any profile is called successful.
- A scenery screenshot / Android device review is required before calling the camera and environment visually accepted.


## Residential landing-only demonstration: Princess House, Scunthorpe

Princess House is exposed as a **landing destination only**, not as a launch-site choice. The current prototype uses a procedural 20-storey / approximately 56.4 m central tower-block massing with two neighbouring blocks as collision obstacles. A compact residential Mechazilla configuration is placed alongside the central block; its chopsticks animate through a wider town-centre-facing sweep and its carriage catch plane is set to 47 m. The game uses an offset approach waypoint and a minimum 220 m flip-initiation altitude to keep the flip away from the building cluster.

This is a game-scale approximation, not a real-world engineering proposal or a survey-accurate model. The residential block and surrounding obstacles currently use simple collision volumes. The approach profile requires full trajectory testing; the 220 m gate is a conservative game-design starting value, not a real Starship flight rule. The destination must not be selectable as a launch origin.
