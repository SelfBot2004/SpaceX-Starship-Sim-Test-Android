# TPS Texture Asset Production Specification

## Objective
Create a complete, mobile-appropriate PBR texture library for the Starship heat shield and adjacent hull surfaces. The photographic atlas identifies what the surfaces look like; this document specifies the actual game-ready map outputs.

## Required outputs

| ID | Material | Required maps | Detail |
|---|---|---|---|
| TPS-TILE-01 | Black ceramic tile face | Albedo, normal, roughness, optional height | Matte/satin charcoal ceramic, fine grain, restrained tonal variation |
| TPS-TILE-02 | Tile edge/bevel | Normal, height, roughness | Crisp hex edge with small bevel; tile thickness primarily geometry |
| TPS-JOINT-01 | Expansion joint | Albedo, normal, roughness, mask | Narrow dark seam; controlled width and local variation |
| TPS-SEAL-01 | Gap wrap/filler | Albedo, normal, roughness, height | Compliant seal material; version and location dependent |
| TPS-UNDER-01 | Felt/insulation | Albedo, normal, roughness | Pale fibrous/compliant exposed sublayer |
| TPS-ABL-01 | Ablative backup | Albedo, normal, roughness, height | Sheet-like backup material with edge and erosion states |
| TPS-ATT-01 | Pin/retainer | Metal albedo, metallic, roughness, normal | Small local attachment hardware |
| TPS-DMG-01 | Cracked/chipped tile | Decal albedo, normal, roughness, mask | Edge spall, cracks and surface damage |
| TPS-DMG-02 | Missing tile | Layered decal/mesh, normal, roughness | Correct underlying layer revealed for that vehicle region |
| TPS-DMG-03 | Oxidation/heat staining | Decal mask, albedo, roughness | Localised residue and thermal staining |
| HULL-SS-01 | Stainless hull | Albedo, normal, roughness, metallic | Rolled/brushed stainless, broad reflections, subtle manufacturing marks |
| HULL-WELD-01 | Weld bands | Normal, height, roughness | Ring weld relief and local heat tint |
| HULL-STRINGER-01 | Stringers | Normal, height, roughness | Structural relief and tile infill transitions |
| FLAP-SS-01 | Stainless flap | Albedo, normal, roughness, metallic | Panel seams and local heat tint |
| FLAP-TPS-01 | Flap tile field | Albedo, normal, roughness, mask | Flap-specific tile scale and edge pattern |
| FLAP-HINGE-01 | Hinge/aerocover | Albedo, normal, roughness, height | Recessed pocket, seal, ramps and trapezoid edge tiles |
| AFT-BASE-01 | Aft skirt/base shield | Albedo, normal, roughness, metallic | Shield panels, structure and local thermal residue |

## Map rules
- Albedo must be lighting-neutral; remove sky reflections, shadows and camera exposure.
- Normal maps encode microdetail only. Hex topology, weld bands and large relief belong in geometry or explicit decals.
- Roughness is authored independently; do not convert photo brightness directly into roughness.
- Metallic is enabled only for metal. Ceramic, felt, seal and ablative are non-metallic.
- Height is reserved for close-up bevels and weld relief; mobile use requires profiling.
- AO must not contain scene shadows baked from source photos.
- Keep coverage, seam, damage, oxidation and exposed-sublayer masks separate.
- Keep V1, V2 and V3 material presets separate where visual evidence differs.

## Source and licensing
See `STARSHIP_TPS_PHOTOGRAPHIC_REFERENCE_ATLAS.md` and `data/thermal_protection/tps_texture_reference_manifest.json`. Only the Commons CC BY-SA images and the identified NASA-created public-domain image have a documented reuse route. SpaceX and Ringwatchers photographs remain reference-only until image-specific rights are cleared.

## Android quality gates
Create high-resolution masters, then bake lower-resolution atlas variants (2K, 1K and 512 candidates). The final choice must be based on Galaxy A15 720p tests: texture memory, shader cost, shimmering, mip behaviour, frame time and thermal throttling. Use material atlases and instancing rather than one material per tile.
