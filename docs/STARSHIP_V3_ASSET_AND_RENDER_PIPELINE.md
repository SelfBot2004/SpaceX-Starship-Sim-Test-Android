# Starship V3 asset and mobile rendering pipeline

## Imported exterior asset

The simulator now has a licensed, detailed Starship Block 3 exterior model as its preferred ship hull asset. The build pipeline downloads the 8 MB GLB from the public `haskaomni/blueprint` repository, verifies its Git blob SHA-1, and runs glTF Transform 4.5.1 to weld/deduplicate/simplify the model and resize/compress textures for mobile. The optimized result is generated at:

`godot/assets/starship-block3-mobile.glb`

The binary is generated in CI rather than checked into the source repository. This keeps the repository lean and makes the source provenance and optimization repeatable. Godot editor builds without the generated asset retain the procedural hull fallback. The Android APK workflow runs the asset pipeline before the Godot import/export steps.

## Attribution and licence

- Original model: **“SpaceX Starship Block 3” by Clarence365**, licensed under **Creative Commons Attribution 4.0 (CC BY 4.0)**.
- Original Sketchfab source: https://sketchfab.com/3d-models/spacex-starship-block-3-6f6c6f88a3eb4b4d822fdca66733fbb2
- Processed model source: https://github.com/haskaomni/blueprint/tree/main/public/models
- The haskaomni repository README identifies the model as a derivative of the Clarence365 CC BY 4.0 asset. This project uses the model asset, not the haskaomni viewer code.
- Modifications in this project: mesh simplification, texture resizing/compression, hiding the booster/Raptor/flap mesh groups in the flight scene, and retaining separate simulator-controlled flap, engine, plume and RCS assemblies.
- In-app attribution is available from Pause → Credits / Asset Licences.

The model is a community-made visual reference, not SpaceX CAD, and SpaceX has not endorsed this project.

## Coordinate and assembly mapping

The GLB analysis records the full stack along +Y, with the Starship subtree `Starship Block 3 V4_13` occupying raw Y 14.5–25.1 and the Super Heavy subtree below it. The 10.6-unit ship envelope is scaled to 52.1 m:

`scale = 52.1 / (25.1 - 14.5) = 4.915094`

The model root is translated by `-22.5 - 14.5 × scale` metres so the aft-skirt plane aligns to local Y = −22.5 m and the nose reaches approximately +29.6 m. This matches the 52.1 m × 9 m physics envelope.

The Super Heavy group and imported forward/aft flap groups are hidden in the ship-only flight scene. The detailed Ship Raptor 3 engine meshes remain visible. The simulator overlays its own gimbal rings/actuators, animated per-engine plume meshes and engine lights, while its independently controlled four-flap assemblies provide the moving aerodynamic surfaces. The imported V3 hull, nose, TPS, doors and other exterior geometry provide the detailed shell. A procedural body and procedural Raptor assemblies remain available as fallback when the model has not been fetched or cannot be imported.

## Mobile optimisation targets

- Preserve named subassembly hierarchy; do not flatten the model.
- Simplify to approximately 28% of source vertex count with a 1% normalized error ceiling. Actual output counts are recorded by the CI asset-build log.
- Resize textures to 1024 px and use WebP.
- Avoid Draco and meshopt runtime compression in this build until the Godot Android importer path is explicitly validated.
- Keep collision geometry independent and simple; the detailed visual mesh is never used as the rigid-body collision shape.
- Use the procedural fallback and lower-detail effects if device profiling shows the imported mesh exceeds the Galaxy A15 frame budget.

This is an intermediate quality upgrade, not a claim of final SpaceX broadcast-render fidelity. The next rendering passes should add measured PBR material response, environment reflections, physically plausible exhaust, atmospheric scattering, cloud layers, heat-shield emissive heating, launch-site lighting and quality-scaled post-processing. Each effect must have a lower-cost mobile path.

## Raptor and plume asset policy

The Raptor 3 engine geometry in the imported full-stack GLB is now used for the Ship engine meshes after simplification. Procedural chamber/bell duplicates are hidden when the imported Raptor group is found; the simulator retains its gimbal motion, engine lights and independently animated plume nodes. No additional high-poly engine asset is copied into the APK without an optimisation and licence check.

Candidate reference: https://github.com/AI-Mercenary/Raptor-3_SpaceX (the source code is MIT; the referenced Raptor geometry remains CC BY 4.0 as credited by that project).

## Lighting and quality profiles

The flight scene now uses filmic tone mapping, sky-based ambient/reflected light, a warm directional sun with a bounded shadow distance, a cool low-energy fill light and restrained bloom for the engine plumes. The Environment Settings window exposes two quality profiles:

- **Mobile Balanced** (default): shorter shadow range and restrained glow; SSAO disabled.
- **High Detail**: longer shadow range, stronger plume bloom and screen-space ambient occlusion.

The high-detail profile is optional because the target is a mid-range Android device. Device-side frame-time, thermal and battery testing determines whether it should be enabled by default. These are mobile PBR upgrades, not a claim of final SpaceX broadcast-render quality.

The Android project now targets Godot's Mobile renderer rather than GL Compatibility, enabling the PBR, shadow and post-processing path on Vulkan-capable devices such as the Galaxy A15 5G. The balanced/high-detail profiles are designed around that renderer. Device compatibility, frame pacing and thermal behaviour still require a physical handset test.
