# Asset Material and Texture Production Specification

Status: design specification. No final texture atlas is claimed.

## Material families

| Material ID | Base appearance | Required response | Surface variation |
|---|---|---|---|
| MAT-SS-BRUSHED | Stainless steel | Metallic, anisotropic directional reflection | Rolled sheet variation, weld heat tint, fingerprints, rain streaks |
| MAT-SS-OXIDISED | Oxidised stainless | Metallic with higher roughness | Heat tint, salt exposure, oxidation patches |
| MAT-TPS-CERAMIC | Dark thermal-protection tile | Non-metallic, high roughness | Individual tile value variation, edge chips, soot, missing tile states |
| MAT-ABLATIVE | Protective ablative coating | Non-metallic, layered roughness | Scorch, erosion, cracks, local loss |
| MAT-STRUCT-STEEL | Structural steel | Metallic, moderate roughness | Mill scale, welds, paint wear |
| MAT-SAFETY-PAINT | Painted steel | Dielectric clearcoat approximation | Chipping, faded safety yellow/orange |
| MAT-REFRACTORY | Flame trench / deflector concrete | Dielectric, rough | Spalling, water staining, thermal erosion |
| MAT-CRYO-INSULATION | Insulated cryogenic pipe/tank | Dielectric, rough | Seams, banding, condensation, frost |
| MAT-GLASS | Camera and inspection windows | Transparent only where needed | Dirt, glare, scratches |
| MAT-RUBBER | Pads, seals, tyres | Dielectric, high roughness | Compression and wear |
| MAT-CABLE | Electrical and umbilical jackets | Dielectric | Bending, abrasion, printed IDs |
| MAT-WATER | Deluge, ocean and runoff | Transparent/reflective | Foam, spray, ripples and wetting |

## Texture channel contract

Every production atlas declares base colour (sRGB), tangent-space normal (linear), roughness (linear), metallic (linear), optional static AO, emissive and optional height. Document normal-map convention. Do not use expensive parallax on mobile without measured benefit.

Texture names use T_FAMILY_GENERATION_RESOLUTION_CHANNEL. Material names use M_FAMILY_VARIANT. Atlas names and UV channel IDs are recorded in the catalogue.

## Resolution tiers
- Hero inspection: 4096 source atlas; runtime only when camera and memory budgets allow.
- Vehicle close: 2048 atlas.
- General site/vehicle: 1024 atlas.
- Distant/instanced: 512 or lower, with baked normals and simplified roughness.
- Mobile import: ASTC/ETC2 based on device support, mipmaps enabled, no unnecessary alpha.

## UV and trim-sheet policy
Use shared stainless trim sheets for repeated seams, welds and access panels. TPS tiles use a generation-specific tile atlas and instanced close-up geometry only in a small inspection radius. Large hull surfaces must not use unique UV islands per tile. Pipe, cable, bolt and fastener families use reusable trim/atlas elements.

## Damage and weather layers
Damage is state-driven: heat tint, soot, oxidation, dent, abrasion, crack, tile loss, delamination, water staining, frost and repair patch. Store damage masks separately from pristine base maps. Weathering intensity depends on serial, flight history, location, weather and maintenance record.

## Acceptance
Validate material response under neutral grey studio lighting, hard sunlight, overcast, night floodlights and wet conditions. Compare colour only after display/colour-space is controlled. Confirm Android compression does not destroy tile edges, weld contrast or fine pipe details. Licence-check every source image before creating a derivative texture.
