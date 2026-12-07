# Facilities, Research Evidence and Asset Pipeline Guide

## 1. World-building order

Build infrastructure only after scale, vehicle collision envelopes and core flight/recovery interactions are stable. Use a layered approach: blockout, navigation, operational geometry, collision, materials/lighting, detail and optimisation. A beautiful tower with incorrect scale or unusable catch geometry is not complete.

Use 1 metre per Godot unit in physical scenes. Every imported model must have its source units, conversion, pivot, orientation, bounds and collision approach recorded.

## 2. Starbase / Boca Chica

The target is a coherent, recognisable Starbase complex, not a collection of disconnected tower props. Build in operational layers:
- launch pads and ground support;
- separate launch/catch tower profiles;
- tank farm, transfer lines and service infrastructure;
- production buildings / Mega Bay and work areas;
- roads, perimeter, water, beach and surrounding terrain;
- lighting, signage and landmarks;
- service access and safe player navigation.

The intended facility set includes 5–7 pad/stand positions across the site, two standard tower profiles, a taller V4 Tower 3 profile, legacy test stands and catch-only towers. The current runtime registry has several profiles, but does not yet constitute the complete detailed site. Tower 3/V4 must be a distinct configuration and operational capability, not just a taller mesh.

For every site element record whether it is current, historic, under construction, planned, inferred or fictionalised. Dates matter: infrastructure changes over time.

## 3. Kennedy / Cape Canaveral

Build a distinct Kennedy scene with LC-39A context, the NASA Vehicle Assembly Building as a landmark and a static Artemis/SLS reference display. Keep the Starship facility visually and operationally separate from NASA's VAB/SLS assets. Do not imply NASA endorsement or that a fictional Starship tower is a NASA-operated structure.

Use public dimensions/photos and source references. Landmark meshes can be low-poly if the phone budget requires it, but the silhouette and relative placement should be coherent.

## 4. Princess House / Scunthorpe

This is a user-requested fictional landing-only Mechazilla demonstration destination. Keep it clearly identified as a fictional/gameplay scenario, not a real aerospace facility. It must not offer launch or orbital operations. The existing prototype includes a central tower/building representation, nearby residential blocks, landing/catch geometry and approach waypoint; it needs repeatable flight-path, collision, approach and device-performance validation.

## 5. Other facilities and mobile assets

Add barges, landing platforms and support locations only after base Ship/Booster recovery is reliable. Mobile assets require persistent position/orientation, collision geometry, weather/wave response where relevant and a recovery compatibility profile. A location record alone is not an operational landing site.

## 6. Evidence system

Every technical/historical value or capability should carry:
- source title and URL;
- issuing organisation/author;
- publication date and access date;
- source type (official report, official footage, technical paper, reputable reporting, community observation);
- exact claim supported;
- confidence/evidence class;
- uncertainty/range;
- whether used for physics, visual reference, mission event or narrative only.

Use these labels consistently:
- **CONFIRMED:** directly supported by authoritative public evidence.
- **ESTIMATED:** numeric value inferred from public information with a stated method/range.
- **INFERRED:** plausible interpretation, not directly established.
- **GAME-DESIGNED:** invented for gameplay or world-building.
- **UNKNOWN:** not publicly established; do not fill with false precision.

Prefer FAA, NASA, NTSB where relevant, official public filings, public technical reports and primary footage. Keep a dated event chronology and distinguish official conclusions from early reporting or speculation. Do not treat social posts or fan diagrams as authoritative engineering data.

For flight histories, store mission/vehicle/flight identity, event label, time basis, source, confidence and numeric telemetry only when a source actually provides it. If timing is estimated from video, record the video timestamp and method; do not call it an official mission timestamp.

## 7. Asset licensing and provenance

No third-party model, texture, sound or font may ship until its exact licence and redistribution rights are checked. Record:
- creator and original source URL;
- exact file/archive/revision and SHA-256;
- licence name/version and source of licence text;
- required attribution and notices;
- modifications/conversions;
- derivative and redistribution constraints;
- runtime location and whether bundled or downloaded;
- Android import size/performance;
- removal/replacement plan if rights are unclear.

Prefer CC0, MIT and compatible CC BY assets. Exclude NC/SA assets from unrestricted distribution unless the distribution and adaptation are explicitly compatible or permission is obtained. Do not assume a model's download page licence covers every texture/material inside it.

The current asset pipeline has a third-party Starship GLB download attributed to Clarence365 under CC BY 4.0. Reconcile the exact revision/hash, bundled status and in-game attribution against `CREDITS.md` and the asset pipeline docs before release. No SpaceX logo. Do not claim affiliation or endorsement.

## 8. Performance constraints

Keep distant infrastructure low-detail and use LOD/visibility ranges, occlusion, instancing and simplified collision meshes. Do not use detailed render meshes as physics colliders. Profile draw calls, triangles, texture memory, shader cost, physics bodies and streaming spikes on the Galaxy A15. Maintain a scalable quality tier and a 30 FPS fallback.

## 9. Completion gate

A facility is complete only when its evidence classification, scale, pivots, collision, operational compatibility, spawn/navigation, visual performance and save/load behaviour are tested. A rendered background landmark is not an operational facility.
