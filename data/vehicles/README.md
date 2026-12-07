# Vehicle development folders

These directories are reserved for future rocket-family implementations. They are **not** registered in the runtime content catalogue and do not add selectable vehicles to the flight planner yet.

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

Each folder has `definition/`, `variants/`, `sprites/`, `references/` and `flight_profiles/` subfolders. Add evidence-tagged data first, then variant-specific sprite assets, then validated content-pack definitions. Keep the current Starship base pack separate.

Naming notes:
- The Soviet lunar rocket is **N1**. NASA describes it as the super-heavy launcher for the Soviet human lunar programme.
- Rocket Lab's larger launcher is **Neutron**. Its other principal orbital rocket is **Electron**, which is smaller. HASTE is a suborbital vehicle derived from Electron and can be added separately later.
- Gemini's launch vehicle is **Titan II GLV**. The Gemini spacecraft itself should be a separate spacecraft/payload content item, not mislabelled as the rocket.

See [Modular Content and Extension Architecture](../../docs/MODULAR_CONTENT_AND_MOD_API.md).
