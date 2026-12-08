# Family-specific flight and guidance behaviour

| Family / vehicle | Flight behaviours | Recovery system | Explicitly excluded behaviours |
|---|---|---|---|
| Starship Ship | Raptor ascent, coast, bellyflop, flap control, landing flip and landing burn | Powered landing / catch reference | No Falcon grid-fin or parachute guidance |
| Saturn V | Roll/pitch program, gravity turn, F-1 centre/outboard cutoffs, S-IC/S-II staging, J-2 restart and TLI | Expendable | No bellyflop, grid fins, booster landing or capsule parachutes |
| Falcon 9 | MECO, stage separation, cold-gas flip, boostback, entry burn, grid fins, landing burn | Powered booster landing | Second stage has no landing guidance |
| Falcon Heavy | Three-core ascent, side booster separation, centre-core continuation and independent recovery plans | Side boosters and centre core, selected separately | Side and centre recovery are not one shared stage |
| Titan II missile | Ballistic ascent and reentry test profile | None | No orbital insertion or booster recovery |
| Titan II GLV | Gemini crewed orbital/suborbital sequence, capsule separation and parachute return | Capsule parachutes | No powered booster landing |
| Soyuz | Strap-on/core staging, third-stage ignition, fairing and payload separation | Mission-specific upper-stage/capsule procedures | No Starship/Falcon recovery modes |
| N1 | Historical test-flight profile with KORD engine-cluster monitoring | None | No claim of successful orbital insertion |
| New Shepard | Vertical suborbital ascent, capsule separation, booster coast/flip/powered landing, capsule parachutes | Booster powered landing + capsule parachutes | Capsule parachutes do not control booster |
| New Glenn | Two-stage ascent and first-stage landing procedure | Booster landing on Jacklyn | 9x4 design recovery remains announced/design-only |
| Electron | Two-stage orbital insertion, Kick Stage/Photon operations | Experimental first-stage parachute and aerial/ocean recovery | No powered booster landing |
| HASTE | Suborbital hypersonic payload delivery | Mission-specific | No orbital insertion or booster recovery |
| Neutron | Announced reusable first-stage design profile | Planned booster recovery | No flown telemetry or operational performance claim |

The runtime planner filters flight types by the selected variant and autopilot modes by the selected variant's flight profile. The table is a behaviour contract, not a claim that every family has full six-degree-of-freedom flight validation.
