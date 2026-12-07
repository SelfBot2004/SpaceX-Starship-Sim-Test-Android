# Starship Internal Systems Cutaway Notes

Status: **schematic blockout only; not an engineering layout**

The asset gallery now includes a separate Starship V3 internal-systems study. It intentionally removes the external pressure-hull mesh to expose two generic pressure-vessel volumes, a common-bulkhead proxy, longitudinal support members, COPV placeholders and feed/vent line proxies.

## Scope

- Two internal tank-volume studies with domed ends.
- A central common-bulkhead study.
- Eight longitudinal stringer proxies.
- Four COPV study placeholders near the forward region.
- Two main feed-trunk proxies and two forward vent/fill-line proxies.
- Reuses the same five-tier external vehicle generator only for the regular ship preview; the cutaway scene runs one high-detail study mesh to avoid redundant hidden LOD copies.

## Evidence and limits

SpaceX's V3 update discusses changes to aft-end fluid/electrical routing, high-voltage cryogenic recirculation, vacuum-jacketed header feed systems, propellant-transfer connections and long-duration propellant management. SpaceX's update also describes COPV inspection and protection changes after the 2025 test-stand incident.

Those public descriptions do not disclose a complete internal tank arrangement, detailed pressure-vessel dimensions, COPV rack layout, internal pipe routing or a dimensioned cutaway. Therefore the mesh uses neutral names ("volume A" and "volume B") and deliberately does not assign propellant identities or claim precise component locations.

## Next calibration requirements

1. Obtain perspective-correct external and internal references with known scale before assigning tank heights or radii.
2. Separate pressure-vessel skins, domes, common bulkhead, header tanks and support structures into independently selectable components.
3. Use transparent/sectioned hull material or a configurable clipping plane instead of omitting the hull entirely for an in-editor inspection mode.
4. Replace COPV placeholders with source-supported count, shape and placement; do not infer pressure ratings or internal plumbing.
5. Bind feed-line components to the flight propellant network only after the simulation's tank topology is defined.
6. Add collision only to components that participate in inspection or physical interaction; keep decorative lines non-colliding.

## References

- SpaceX, [Introducing Starship V3](https://new.spacex.com/updates), February 2, 2026.
- SpaceX, [Starship flight-test updates](https://www.spacex.com/launches/).

Reference descriptions are not permission to redistribute photographs, diagrams or CAD.
