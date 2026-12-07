# Raptor Generation Geometry and Calibration Notes

Status: **procedural study; not production geometry**

This document separates published performance/configuration facts from visual estimates. The current generator provides four selectable study configurations: Raptor 2 sea-level, Raptor 2 vacuum, Raptor 3 sea-level and Raptor 3 vacuum.

## Evidence-backed configuration facts

SpaceX's published Starship V3 update states:

| Attribute | Raptor 2 | Raptor 3 |
|---|---:|---:|
| Sea-level thrust | 230 tf | 250 tf |
| Vacuum thrust | 258 tf | 275 tf |
| Sea-level engine mass | 1,630 kg | 1,525 kg |

SpaceX also states that Raptor 3 integrates sensors and controllers internally beneath engine thermal protection, removing the need for the previous external engine shrouds on the vehicle. The Raptor 3 ignition system is redesigned.

These are published performance-level values, not dimensions for the engine mesh. The public source does not provide a complete dimensioned engine drawing, bell contour, turbomachinery arrangement or manufacturing CAD.

## Generator configuration mapping

| Gallery option | Generator enum | Visual study intent |
|---|---:|---|
| Raptor 2 sea-level | 0 | Shorter sea-level bell; external equipment proxies |
| Raptor 2 vacuum | 1 | Extended vacuum bell; external equipment proxies |
| Raptor 3 sea-level | 2 | Shorter sea-level bell; simplified integrated service appearance |
| Raptor 3 vacuum | 3 | Extended vacuum bell; simplified integrated service appearance |

The mesh now uses a revolved nozzle profile rather than a stack of cylinders. UV coordinates are generated along the circumference and profile. Triangle winding is selected for ascending or descending profiles so the generated normals face outward.

## What remains estimated

- Chamber and throat dimensions
- Nozzle expansion contour and exit diameter
- Turbopump location and casing geometry
- Injector-head and manifold details
- Gimbal ring dimensions and actuator placement
- Raptor 3 integrated controller housing silhouette
- Engine-to-engine mounting interfaces and service clearances

The current nozzle profile is deliberately an illustrative contour. It is not a measured Raptor bell. The Raptor 3 integrated housing is a visual simplification, not a claim about the actual internal packaging.

## Mechanical and rendering requirements for the next pass

1. Replace the single revolved surface with separate chamber, throat, regenerative cooling jacket and nozzle-bell material regions.
2. Add a configurable nozzle extension length and exit radius for SL/Vac variants, with the values kept in a versioned resource rather than hard-coded assumptions.
3. Build distinct turbopump, preburner, valve, igniter, sensor and controller subassemblies only where reference imagery supports them.
4. Add gimbal articulation pivots and collision proxies as separate nodes; visual mesh geometry must not become the authoritative collision shape.
5. Generate tangent-ready UV islands and material IDs for heat-darkened steel, bright machined alloy, insulation, flexible lines and thermal protection.
6. Validate the mesh winding, normal direction, UV seams and silhouette under the Godot 4.4.1 import/render path.
7. Keep a low-cost Android LOD with the nozzle as a single shell and omit small pipework beyond close inspection distance.

## Sources

- SpaceX, [Introducing Starship V3](https://new.spacex.com/updates), published February 2, 2026. Includes Raptor 3 thrust, mass, integrated sensor/controller and ignition-system changes.
- SpaceX, [Starship vehicle overview](https://new.spacex.com/vehicles/starship). Provides system-level engine counts and sea-level/vacuum engine roles.

Reference use does not grant permission to redistribute SpaceX photographs, illustrations or CAD. Each image must be checked individually for reuse rights before inclusion in the project.

## Acceptance criteria

- All four configurations load in the asset gallery.
- Raptor 2 options expose the legacy external equipment proxies; Raptor 3 options do not reuse those same proxies.
- All four use a continuous revolved nozzle mesh with non-zero UV coverage.
- Nozzle normals face outward and no inverted/backface-visible profile is accepted.
- The visual documentation labels dimensions as estimates until photo-calibrated.
- Automated smoke tests pass in Godot before the branch is described as validated.


## Additional procedural subassembly study

The close-up procedural engine now separates the following inspectable visual proxies: oxidizer-side and fuel-side turbopump housings, paired preburner envelopes, drive-shaft proxies, a main injector-dome proxy and a chamber-jacket envelope. They are grouped under `Turbomachinery_layout_study` and are generated only in the two closest LOD tiers.

These additions are deliberately not a claim about exact component placement, turbopump orientation, internal flow routing, preburner architecture, chamber wall thickness or engine dimensions. They provide named subassembly placeholders for later replacement with evidence-calibrated geometry. Raptor 2's external equipment proxies and Raptor 3's simplified integrated exterior treatment remain generation-specific presentation differences.

The new components are visual only. They are not thermodynamic volumes, pressure boundaries, animated rotating machinery, or engine-cycle simulation elements.
