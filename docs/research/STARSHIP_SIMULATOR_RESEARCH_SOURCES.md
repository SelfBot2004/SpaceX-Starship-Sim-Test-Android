# Starship Simulator — Research Source Catalogue

**Snapshot:** 7 December 2026. Sources are technical references and public evidence, not endorsements or evidence of SpaceX internal data.

| Source | Domain | Research use | Limitation |
|---|---|---|---|
| [SpaceX — Starship updates](https://www.spacex.com/updates/) | Vehicle revisions, public configuration statements | Published V3/booster change notes and public flight updates | Company statements are not a full engineering specification; exact internal parameters remain unavailable |
| [NASA JSC — Guidance, Navigation & Control](https://www.nasa.gov/reference/jsc-guidance-navigation-control-subsystems/) | GNC, trajectories, navigation | Separate guidance/navigation/control responsibilities; mission trajectory and flight envelope concepts | General spacecraft guidance reference, not Starship flight software |
| [NASA JSC — Spaceflight Operations](https://www.nasa.gov/reference/jsc-spaceflight-operations/) | Operations, RPO | Manual piloting, collision avoidance and rendezvous operational concepts | General NASA operations expertise |
| [NASA JSC — RPO & Docking](https://www.nasa.gov/reference/jsc-rendezvous-prox-ops-docking-subsystems/) | Relative navigation, docking, contact dynamics | 6-DOF simulation, contact loads, interface compatibility, fault injection | Not a Starship-specific docking interface |
| [NASA — 2026 ISAM State of Play](https://assets.science.nasa.gov/content/dam/science/missions/isam/ISAM_State_of_Play_2026.pdf) | In-space assembly and servicing | Distinguishes RPO, capture, docking, mating, servicing and refuelling | Broad industry state-of-play; individual systems differ |
| [NASA SmallSat Institute — Integration, Launch & Deployment](https://www.nasa.gov/smallsat-institute/sst-soa/integration-launch-and-deployment/) | Payload integration | Payload interfaces, dispenser/separation-system selection and compatibility | SmallSat guidance; not proof of Starship payload-bay hardware |
| [NASA — Architecture Standards](https://www.nasa.gov/architecture-standards/) | Interface standards | IDSS docking standard context | Do not imply Starship uses IDSS absent specific evidence |
| [NASA — Conjunction Assessment Best Practices](https://www.nasa.gov/wp-content/uploads/2026/08/ca-handbook-volume1-nasa-sp-20205011318-rev2-vol1.pdf) | Orbital traffic | Ephemeris, trackability, orbit selection and collision risk process | Not operational tracking data for player-created objects |
| [NASA JSC — Thermal Protection Systems](https://www.nasa.gov/reference/jsc-thermal-protection-systems/) | TPS and hot structures | Testing of materials, gaps, seals, attachment, thermal gradients | Other spacecraft TPS programmes; not Starship material disclosure |
| [NASA JSC — Vibration & Shock](https://www.nasa.gov/reference/jsc-vibration-shock/) | Structures, loads, fatigue | Load, strain, vibration and fatigue measurement discipline | Does not provide Starship allowable loads |
| [NASA — Mars EDL atmospheric perspective](https://academic.oup.com/edited-volume/62111/chapter-abstract/549097909) | Mars atmosphere and EDL | Thin CO2 atmosphere and environmental uncertainty | Mars mission context, not Starship landing performance |
| [NASA — 2024 ACR White Papers](https://www.nasa.gov/wp-content/uploads/2024/12/acr24-compiled-white-papers.pdf) | Lunar/Mars EDL differences | Moon airless retropropulsive landing; Mars thin-atmosphere heating/uncertainty | Concept and research papers, not final vehicle design |
| [Godot — Large World Coordinates](https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html) | Precision and coordinate strategy | Large-world precision options and mobile cost caveat | Engine guidance; target-device benchmark still required |
| [Godot — CPU Optimisation](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) | Physics performance | Simplified collision, object budgets, physics tick and interpolation | General engine guidance; profile actual project |
| [Godot — 3D Performance Optimisation](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) | Scene streaming and rendering | LOD, streaming and large-scene techniques | General engine guidance |
| [NASA — Launch processing operations](https://ntrs.nasa.gov/api/citations/20190000736/downloads/20190000736.pdf) | Ground processing | Rollout, integration, interface checks, cryogenic loading and launch commit flow | SLS processing reference, adapt concepts rather than copy vehicle procedures |
| [NASA — Launch Commit Criteria history](https://www.nasa.gov/history/rogersrep/v6ch9.htm) | Countdown and readiness | Criteria, rationale, violation response and controlled procedural workarounds | Shuttle-era context, not current Starship launch rules |
| [FAA — Starship/Super Heavy environmental review](https://www.faa.gov/media/94336) | Launch site/environment context | Public site, operations and environmental constraints | Environmental review, not engineering design drawings |
| [OpenStreetMap copyright](https://www.openstreetmap.org/copyright) | Terrain/geospatial data | OSM data attribution and ODbL obligations | Must comply with ODbL; imagery tiles have separate terms |
| [USGS 3D Elevation Program](https://www.usgs.gov/3d-elevation-program) | Terrain elevation | Public elevation data discovery for US locations | Check product-specific licence, resolution and attribution |
| [DLR/CEAS Starship TPS paper](https://doi.org/10.1007/s12567-025-00625-8) | TPS geometry and test article | Public early tile dimensions and stack observations already captured in TPS study | Describes an early configuration, not current V3 |
| [Ringwatchers — upgraded TPS](https://ringwatchers.com/article/s33-tps) | V2 TPS image analysis | Visual reference for retention, insulation, seals and tile transitions | Article image rights vary by photographer; reference-only until cleared |
| [NASA SmallSat Institute — GNC](https://www.nasa.gov/smallsat-institute/sst-soa/guidance-navigation-and-control/) | Navigation and RPO | Sensors, relative navigation and proximity operations | General small-satellite guidance |

## Source-use rules

- Primary sources take precedence for published facts.
- Secondary specialist analysis may inform reconstruction but must be attributed and cross-checked.
- A source that explains a general engineering method does not establish Starship-specific values.
- Every numeric parameter should carry source, units, date/revision, confidence and uncertainty.
- Public images may be used as visual references only within their rights status. See the TPS photographic atlas for image-specific permissions.
- Revisit current sources when a vehicle revision changes; do not overwrite historical profiles with current estimates.
