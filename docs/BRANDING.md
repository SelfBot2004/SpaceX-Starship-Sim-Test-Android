# Asterion Launch Simulator — Brand specification

**Product name:** Asterion Launch Simulator  
**Short name:** Asterion  
**Abbreviation:** ALS  
**Tagline:** Build. Launch. Reach Orbit.

## Identity

Asterion is an independent, technically grounded rocket-flight simulator. Its visual identity should feel like modern aerospace engineering: restrained, precise, legible and cinematic without looking like a fictional weapons brand or copying a launch provider.

## Official emblem

The official mark is the unbranded, symmetrical launch-vehicle outline in `assets/branding/asterion_rocket_mark.svg`.

- No exhaust plume, flame, smoke or orbital ring.
- No provider logos, names, distinctive liveries or copied insignia.
- Recognisable pointed nose, cylindrical body, aerodynamic surfaces and aft structure.
- Geometric technical linework, simplified enough to reproduce with SVG paths or native Godot drawing commands.
- Keep the emblem centred and preserve its aspect ratio. Do not add fine detail that disappears at launcher-icon size.

The SVG is the editable master. Raster exports, if needed, are generated from this source rather than becoming a separate source of truth.

## Monochrome palette

| Token | Hex | Use |
|---|---|---|
| Graphite | `#10151B` | Primary background |
| Titanium | `#E7EBEF` | Emblem and primary text |
| Industrial grey | `#65717D` | Secondary text, dividers and inactive controls |

The brand is strictly monochrome. Do not introduce additional accent colours or coloured exhaust effects. Use contrast, spacing, line weight and typography to establish hierarchy.

## Typography and interface

Use a clean technical sans-serif for headings and readable UI text. Use a monospaced face for telemetry, vehicle data and status readouts. Avoid excessive glow, gradients, glass effects and decorative clutter.

## Application presentation

The loading screen and main menu should use the same graphite/titanium/industrial-grey system. The emblem should be rendered from the SVG master, with the full product name and tagline used where space allows. On small launcher surfaces, use the emblem alone.

## Implementation constraints

- Android-first; maintain legibility on compact phone displays.
- Keep assets lightweight and usable offline.
- Do not require a network connection for branding or menu presentation.
- Preserve the project's strict 2D rendering direction.

## Current implementation status

The SVG emblem and monochrome control styling are implemented. The application entry scene is a branded main menu with a Start Flight action; this opens a separate branded loading screen that asynchronously loads the flight scene. Headless startup QA exercises the menu-to-loading-to-flight transition. This is a functional first-pass startup flow, not a cinematic animated intro.
