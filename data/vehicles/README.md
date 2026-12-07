# Vehicle development folders

These are documentation-first scaffolds for future rocket-family work. **None of the family scaffolds below is registered in the runtime content catalogue or selectable in the flight planner.** The existing Starship base content pack remains the only current runtime vehicle family.

## Family-level scaffolds

| Folder | Family | Coverage / notes |
|---|---|---|
| `atlas/` | Atlas | Atlas I, II, III and V; Atlas LV-3B lineage |
| `saturn/` | Saturn | Saturn I, IB and V; existing `saturn_v/` is the Saturn V variant scaffold |
| `falcon/` | Falcon | Falcon 1, 9 and Heavy; existing `falcon_9/` and `falcon_heavy/` are variant scaffolds |
| `delta/` | Delta | Thor-Delta, Delta II, III and IV |
| `titan/` | Titan | Titan I–IV; existing `gemini_titan_ii_glv/` is the Gemini launch-vehicle variant |
| `ariane/` | Ariane | Ariane 1–6 |
| `r7/` | R-7 | Sputnik, Vostok, Voskhod, Soyuz and Molniya lineage; cross-reference dedicated folders |
| `proton/` | Proton | Proton, Proton-K and Proton-M |
| `energia/` | Energia | Energia and Buran launch configuration; proposed Energia-M clearly labelled |
| `long_march/` | Long March / Chang Zheng | CZ-1 through later numbered families; development status must be sourced |
| `kosmos/` | Kosmos | Kosmos launch-vehicle designations; confirm lineage before consolidating |
| `vostok/` | Vostok | Vostok launch-vehicle variants; spacecraft/payload remains separate |
| `vulcan/` | Vulcan | Vulcan Centaur configurations |
| `firefly_alpha/` | Firefly Alpha | Alpha baseline and verified revisions |
| `terran/` | Terran | Terran 1 and Terran R (development status labelled) |
| `starship/` | Starship | Ship and Super Heavy generations; research scaffold only, runtime base pack remains authoritative |
| `space_launch_system/` | Space Launch System | SLS Block 1, 1B and 2 |
| `thor/` | Thor | Thor and derivatives; cross-reference overlapping Delta lineage |
| `redstone/` | Redstone | Redstone, Mercury-Redstone and related derivatives |

## Existing variant-specific scaffolds

| Folder | Vehicle / family | Type |
|---|---|---|
| `saturn_v/` | Saturn V | Historical super-heavy orbital launcher |
| `falcon_9/` | Falcon 9 | Partially reusable orbital launcher |
| `falcon_heavy/` | Falcon Heavy | Heavy-lift orbital launcher |
| `gemini_titan_ii_glv/` | Titan II GLV | Gemini crewed orbital launch vehicle |
| `soyuz/` | Soyuz family | Orbital launcher family |
| `n1/` | N1 | Soviet lunar super-heavy launcher |
| `new_glenn/` | New Glenn | Heavy-lift orbital launcher |
| `new_shepard/` | New Shepard | Reusable suborbital system |
| `neutron/` | Neutron | Rocket Lab medium-lift launcher |
| `electron/` | Electron | Rocket Lab small orbital launcher |

## Standard family folder layout

Each family-level scaffold contains `definition/`, `variants/`, `sprites/`, `references/` and `flight_profiles/`, with a README in each directory describing its intended contents. Existing variant-specific folders are retained and linked rather than duplicated.

- Definitions must use stable IDs, schema versions and SI units.
- Distinguish source-confirmed values, observations, engineering estimates and game-tuned values. Unknown values remain unknown.
- Record operational, retired, cancelled, proposed and in-development status accurately.
- Reference records must include source, URL, access date, vehicle generation, evidence class, confidence and rights status.
- Shipped art must be original or rights-cleared and follow the strict 2D sprite-only pipeline. Reference photographs must not be redistributed or converted into shipped textures without verified rights.
- Flight profiles must state their assumptions, units, provenance and whether values are game-tuned.

## Naming and separation notes

- The Soviet lunar rocket is **N1**. Its existing `n1/` scaffold remains separate.
- Rocket Lab's larger launcher is **Neutron**; **Electron** is its smaller orbital launcher. HASTE is a suborbital Electron-derived vehicle and remains a separate future content item.
- Gemini's launch vehicle is **Titan II GLV**. The Gemini spacecraft itself is separate spacecraft/payload content.
- R-7, Vostok, Soyuz, Molniya, Kosmos, Thor and Delta have overlapping design lineage. Use explicit cross-references rather than duplicating a variant definition in multiple family folders.
- The Starship family folder is for future research organisation only. Do not duplicate or replace the current base runtime pack.

See [Modular Content and Extension Architecture](../../docs/MODULAR_CONTENT_AND_MOD_API.md).
