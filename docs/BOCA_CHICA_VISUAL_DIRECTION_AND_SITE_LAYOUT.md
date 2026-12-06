# Boca Chica Primary Launch Complex — Visual Direction and Site Design

**Status:** Approved design direction; not yet implemented in the Godot scene.
**Applies to:** Phase 4 — true-scale facilities and locations, with groundwork/layout work pulled forward as a prerequisite.
**Primary site:** Boca Chica / Starbase, Texas, USA.
**Design objective:** A coherent, authored launch campus whose layout reads as an intentional industrial facility rather than a procedural prop collection.

## 1. Visual quality bar: authored, not assembled

Every visible asset must have a defined functional or environmental purpose, a deliberate location, a believable scale, and a reason for its visual treatment. Do not fill empty space by duplicating towers, tanks, buildings, vehicles or miscellaneous props.

Each placed object must have:
- A site-plan role (operations, access, safety, utilities, storage, production, transport, viewing or environmental context).
- A measured or explicitly estimated footprint, height, orientation and clearance envelope.
- A relationship to nearby roads, pipe/cable routes, pads, work areas and vehicle movement.
- A material and weathering rationale appropriate to coastal South Texas.
- A documented LOD/collision policy and Android performance cost.
- A provenance/licence record if sourced externally; original procedural geometry must be identified as project-created.

Use intentional negative space. Large clear safety zones, vehicle transport corridors and open coastal landscape are preferable to decorative clutter. Repetition is allowed only where a real modular system justifies it, with controlled variation in wear, orientation and state. Avoid random rotations, floating props, intersecting structures, repeated identical clusters and scale inconsistencies.

## 2. Boca Chica as the main launch site

Boca Chica is the default/main launch and recovery location in the sandbox. It receives the highest level of site-specific detail and is the reference layout against which other launch complexes are built.

This is a redesigned, game-authored interpretation informed by public references, not a claim that the real facility has this exact arrangement. Clearly distinguish real-world reference features from proposed/gameplay-only additions.

### Site planning zones

1. **Primary orbital launch zone**
   - Dedicated Starship/Super Heavy launch mount and flame-management infrastructure.
   - A primary full-height Starship tower with its own foundations, access, lift/service systems and clear arm operating envelope.
   - Vehicle and tower alignment controlled by a surveyed local site datum.
   - Explicit keep-out zones for plume, debris, emergency response and vehicle movement.

2. **Secondary launch/capture zone**
   - Additional tower capacity is provided as a separate, deliberately planned pad/tower complex, not by stacking multiple towers into one footprint.
   - Tower count and type are configurable in the site layout.
   - A second full-size Starship tower is appropriate where independent launch cadence, vehicle staging or recovery capacity justifies it.
   - The smaller Falcon-derived Chopstick installation is an alternative or supplementary facility with its own compatible test-article/vehicle profile; it is not a universal Starship catch tower.

3. **Groundwork and pad apron**
   - Extend the playable/constructed ground footprint before placing more vertical structures.
   - Establish graded terrain, engineered hardstand, drainage fall, perimeter berms, service roads, turning radii, access gates and marked safety boundaries.
   - Use distinct surface treatments for compacted ground, concrete, steel decking, road asphalt, sand and disturbed construction areas.
   - Provide enough clear apron for stacking, transport, crane access, maintenance and emergency vehicle circulation.
   - Keep the coastal wetlands, dunes and shoreline visually distinct from engineered site surfaces; do not pave the entire island.

4. **Vehicle processing and production**
   - Production/assembly buildings, high-bay storage and integration areas sit in a coherent logistics relationship to the pads.
   - Provide believable wide-load routes between production, storage, staging and launch positions.
   - Tanks, pipe racks, cable trays and utility corridors follow service logic and do not cut through roads or vehicle envelopes.

5. **Propellant and utilities**
   - Cryogenic storage and conditioning equipment is grouped into a fenced utility compound with pipe runs routed to the pad.
   - Separate electrical substations, generators, water/fire protection, communications and backup utility areas.
   - Provide access for inspection and maintenance; tanks must not be scattered as decorative cylinders.

6. **Operations and support**
   - Mission/launch operations, workshops, stores, crew support, security, parking and emergency response have clear access and sightline logic.
   - Buildings have varied but coherent footprints based on function, not arbitrary size variation.
   - Include lighting, signage, barriers and service equipment sparingly and consistently.

7. **Coastal context**
   - Preserve the low-lying coastal Texas character: flat horizons, wetlands, scrub, sandy margins, tidal water and humid/hazy atmospheric conditions.
   - Add wind exposure, salt/weathering and occasional standing water as environmental cues.
   - Use shoreline and access-road geometry to establish the site's geography rather than an isolated floating platform.

## 3. Tower architecture and configuration

The site layout must support a configurable tower roster. A tower is a complete facility object with a type, footprint, foundation, height, arm system, service interfaces, operating envelope and compatible vehicle profiles.

### Starship Mechazilla tower
- Full-size tower designed around Starship/Super Heavy geometry.
- Two chopstick arms, carriage travel, service access, cable/pipe routing, foundation and exclusion envelope.
- Render and collision geometry share the same measured transform and dimensions.
- Tower catch only succeeds through physical contacts and validated relative motion/load limits, as defined by the core simulation invariant.

### Falcon-derived compact Chopstick tower
- Separate compact tower archetype, inspired by the visual language and capture concept of Falcon 9-era launch/recovery infrastructure.
- Clearly smaller than the Starship tower, with a narrower capture span, shorter/appropriately scaled structure, lighter visual massing and a separate foundation.
- Its arms, carriage, access platforms and operating envelope are authored as a coherent smaller system; do not scale the Starship tower mesh uniformly and call it a Falcon tower.
- Compatible only with explicitly declared Falcon-derived simulator test articles or other validated profiles. It must reject incompatible Starship/Super Heavy assignments.
- Label the facility and supported vehicle as simulator-designed where the configuration is not a real operational SpaceX facility.

### Two-tower arrangements
- Default recommended Boca Chica layout: one primary full-size Starship tower plus a separately placed secondary full-size tower, subject to a site-clearance study.
- Alternative layout: one full-size Starship tower plus one compact Falcon-derived Chopstick tower.
- Do not place two Mechazillas on one shared tower by default. If a future modular dual-bay tower is designed, it must be a distinct tower variant with a structural, swept-volume, collision, servicing and access study—not two tower scenes occupying the same coordinates.
- Tower selection is a site configuration option. Every selected tower gets a unique facility ID, independent state, save data, service status and catch compatibility.

## 4. Groundwork-first implementation order

The next facility work should begin with the ground plane and site layout, not with more tower meshes.

1. Define the Boca Chica local site datum, scale, north/orientation, elevation baseline and playable boundary.
2. Build terrain/coastline and a broad terrain/groundwork extension around the existing playable area.
3. Add road hierarchy, pad aprons, graded hardstand, drainage, berms and keep-out zones.
4. Establish surveyed pad/tower foundations and vehicle centre-lines.
5. Add utility corridors and propellant compounds.
6. Place production, storage and support buildings according to logistics.
7. Add the primary tower, then a separately located secondary tower selected from the supported archetypes.
8. Add small props, markings, lighting, wear and environmental detail only after the large-scale layout passes review.
9. Add collision/physics envelopes and validate vehicle movement, tower arm sweeps, plume clearance and camera sightlines.
10. Run mobile LOD, draw-call, memory and frame-time checks before increasing detail density.

Each stage should be reviewable in an overhead site-plan view and at ground level. Do not move to decorative detailing while site circulation, foundations or clearances remain unresolved.

## 5. Asset authoring and placement standards

- Prefer a small, consistent set of high-quality modular kits over many unrelated downloaded assets.
- Establish shared scale, pivot, origin, axis, texel-density and material conventions.
- Use measured dimensions and reference photographs/imagery to guide silhouettes; do not trace protected branding or copy third-party models without rights.
- Use restrained material variation: stainless steel, painted structural steel, concrete, asphalt, compacted soil, sand, water and weathered utility equipment.
- Avoid exaggerated bevels, excessive emissive strips, gratuitous labels, generic sci-fi greebles and over-detailed noise textures.
- Keep signage legible and purposeful; avoid generated pseudo-text.
- Reuse modules only where real construction would repeat them, and vary only details that plausibly differ.
- Maintain an asset register with source, licence, attribution, dimensions, pivot, collider, LODs, texture sizes, authoring method and validation status.
- Review all assets in context, not only in an isolated beauty render.

## 6. Acceptance gates

Boca Chica is not considered visually complete until:
- The site reads as one coherent industrial campus from aerial and ground-level views.
- Every major structure has a documented function and deliberate placement.
- Terrain, coastline, roads, pads, production, utilities and support areas connect plausibly.
- Tower count/type is configurable and each tower has a unique persistent identity.
- The compact Falcon-derived tower is visibly and functionally distinct from the Starship tower.
- No accidental duplicate towers, intersecting foundations, floating objects, arbitrary prop scatter or vehicle/access conflicts remain.
- Full-size and compact tower operating envelopes pass clearance and swept-volume checks.
- The layout is legible at the target device's expected viewing distance and passes Android performance profiling.
- Real-world references, estimates and simulator-only additions are labelled accurately.

**Current status:** This is an approved design direction and implementation specification. It does not mean the terrain extension, new towers or revised Boca Chica scene have already been built.
