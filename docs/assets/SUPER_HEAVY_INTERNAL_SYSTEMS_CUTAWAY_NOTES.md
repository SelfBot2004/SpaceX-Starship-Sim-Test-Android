# Super Heavy internal systems cutaway notes

## Purpose and status

This is a procedural inspection study for the simulator asset gallery. It exposes broad internal relationships that are useful for vehicle familiarisation and visual debugging. It is **not** a dimensioned engineering model, manufacturing drawing, propellant-capacity model, or verified internal arrangement.

The cutaway deliberately omits the exterior pressure shell so that the tank-volume proxies, intertank interface, longitudinal structural proxies, feed/vent routing studies, thrust structure, engine interfaces and generation-specific hot-stage interface can be inspected.

## Evidence discipline

Public SpaceX material establishes the broad vehicle architecture: a stainless-steel booster stage, cryogenic propellant tanks, an aft engine section, grid-fin hardware and an upper-stage interface. Public photographs and video provide external evidence of engine count/arrangement and changes to the upper interface across booster generations. They do not provide a complete, dimensioned internal assembly drawing.

Accordingly:

- Tank volumes are generic visual envelopes. Their lengths, dome profiles and relative proportions are illustrative.
- The intertank bulkhead and support rings are schematic structural proxies, not verified joint details.
- Longitudinal members represent the idea of axial load paths, not a measured stringer count or section.
- Feed trunks and vent lines are routing studies. Their exact paths, diameters, valves and penetrations are not asserted.
- The thrust puck and aft thrust structure are simplified load-transfer representations.
- Engine mount locations are an arrangement proxy to aid visual inspection. The engine envelope is not a detailed Raptor model.
- The V3 integrated hot-stage interface is represented as a simple ring. It is not a detailed vent, thermal, or separation system.
- COPVs are intentionally excluded. Available public imagery does not establish a complete generation-specific count, location, plumbing, or installation arrangement suitable for a faithful cutaway.

## Generation handling

The preview defaults to the V3-style integrated hot-stage interface proxy. Earlier booster variants use a legacy interstage interface proxy when selected in the generator. This is a visual distinction only; the underlying tank layout remains a generic study until generation-specific, reliable evidence supports a more detailed split.

## LOD and performance

The cutaway preview currently uses a single medium-detail procedural pass rather than the full exterior five-LOD stack. This avoids duplicating dense internal geometry across invisible LOD holders in the gallery. Engine-interface count is retained in the close-up study; later optimisation should replace repeated detailed engine envelopes with instanced meshes and a distance-dependent simplified cluster.

No Android frame-time or memory claim is made. Profile the scene on the target Galaxy A15 after Godot import and runtime validation.

## Required next calibration work

1. Collect orthogonal, dated imagery for the specific booster generation being modelled.
2. Separate confirmed external geometry from inferred internal systems in the evidence register.
3. Obtain authoritative dimensioned data before setting tank lengths, dome radii, bulkhead thicknesses, or line diameters.
4. Replace visual proxies with modular meshes and explicit collision/physics interfaces only after geometry review.
5. Validate scene import, gallery interaction, draw calls and memory on device.

## Reference policy

Use the project's photographic reference register as a discovery index. Third-party photographs remain reference-only until each file's licence and attribution requirements are checked. Do not bake or redistribute an image merely because it is publicly viewable.
