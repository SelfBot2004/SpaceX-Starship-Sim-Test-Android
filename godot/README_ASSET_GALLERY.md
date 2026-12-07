# Procedural Asset Gallery

The gallery is a separate inspection scene and does not replace the flight simulator's normal main scene. On touch devices, drag the preview to orbit and use the on-screen +/− controls to zoom; mouse drag and wheel zoom are also supported.

## Open in Godot
1. Open the project at this folder's parent: the Godot project root is this `godot/` directory.
2. Open `scenes/asset_gallery.tscn`.
3. Run the scene and use the left-hand list to switch between Starship V1/V2/V3 and internal tank cutaway, Super Heavy V1/V2/V3 and internal cutaway, Raptor 2 sea-level/vacuum and Raptor 3 sea-level/vacuum, Mechazilla, Pad 2 OLM, propellant farm, transporter, recovery barge, production hangar, satellite payload, lunar HLS and inspection stand, coastal terrain, ocean tile, engine plume, re-entry plasma, TPS damage panel and mission-control console.
4. Individual preview scenes are in `scenes/assets/` and can be opened directly in the editor.

## Headless smoke test
Run from a machine with Godot 4.4.1 installed:

```sh
godot --headless --path godot --script tests/test_procedural_asset_previews.gd
```

The smoke test checks that all twenty asset preview PackedScenes load, generate visible mesh instances and (for the four vehicle/hardware generators) create five LOD holders. It also starts the gallery scene, checks Starship and Super Heavy internal cutaways, verifies Raptor nozzle normals/UVs and turbomachinery study proxies, checks Mechazilla visual articulation pivots and validates the OLM deluge pipework blockout. It does not validate dimensional accuracy, material quality, physical actuation, fluid behaviour, collision or Android performance.

## Current limitations
All twenty preview scenes are procedural blockouts or internal-system studies. The Pad 2 and tank-farm assets are schematic. Raptor nozzle contours and external proportions remain illustrative; see `docs/assets/RAPTOR_GENERATION_GEOMETRY_AND_CALIBRATION.md`. Tower dimensions are provisional. Both vehicle internal cutaways are schematic and intentionally avoid unsupported internal layouts. Mechazilla carriage/chopstick controls currently move visual pivots only. The OLM deluge is a named pipe/nozzle blockout, not a fluid network. No calibrated photo overlays, production PBR atlases, physics contact proxies or device profiling are claimed. Do not use the generated meshes as authoritative engineering drawings.
