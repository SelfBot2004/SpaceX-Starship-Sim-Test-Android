# Environment, Terrain and Mobile Rendering Research

## 1. Separate physical environment from presentation

The environment simulation must continue to operate when visual quality is reduced. Cloud density, wind shear, atmospheric density, pressure, precipitation, sea state and temperature are physical inputs; cloud meshes, rain particles, foam and lightning flashes are presentation. A low setting may simplify the visuals but must not silently change flight physics.

Each World owns its date/time, location, weather seed, weather profile, sea state and environment state. Deterministic seeds make test flights reproducible. Real historical weather should be optional and provenance-labelled; no online service should be required for ordinary offline play.

## 2. Atmosphere and weather

Earth atmospheric model should provide density, pressure, temperature and composition by altitude. Start with a documented standard-atmosphere baseline, then support local weather perturbations. Wind should be a vector field by altitude with gusts and shear, not one global scalar. Use air-relative velocity for drag/lift. Weather forecast UI should show the selected profile and uncertainty rather than claiming precise real-time prediction.

Variables:
- surface wind speed/direction and gust envelope;
- upper-atmosphere wind profile and shear;
- pressure, temperature, density and humidity approximation;
- cloud ceiling, visibility, fog/mist and precipitation;
- lightning/storm proximity as a scenario condition;
- local conditions at launch, landing and recovery site.

Weather influences launch holds, aerodynamic loads, control authority, drift, tower approach and offshore recovery. It must not generate arbitrary failures unrelated to the model.

## 3. Ocean and barge environment

Ocean presentation can use scrolling normal maps, low-cost vertex displacement, foam masks and distance-based detail. Physical sea state should use a separate compact model: significant wave height, period, direction, wind, vessel heave/pitch/roll and dynamic-positioning error. The barge's deck transform must be driven by this model. Collision and landing calculations use the moving deck, not the visual wave mesh.

Avoid FFT ocean simulation on the target handset until profiling proves it affordable. Keep foam and spray particle counts bounded and scale with camera distance and impact intensity.

## 4. Day/night and lighting

Use World-local time and geographic position to calculate sun direction. Moon lighting can be a low-cost directional/ambient contribution. Night operations need tower beacons, pad lights, vehicle work lights and safe visibility cues. Visual lighting quality is independent of physical solar direction and thermal calculations.

Avoid many dynamic shadow-casting lights. Use baked/static lighting where possible, one primary sun shadow, selective local lights and emissive indicators. Stainless steel needs environment reflections, but use low-cost probes/cubemaps or screen-space techniques only if the chosen renderer/device profile supports them.

## 5. Terrain and streaming

Build Starbase and Kennedy as regional terrain tiles with consistent coordinate origin. Terrain collision must match rendered surface sufficiently for landing. Use simple collision meshes for distant or inactive regions; detailed collision only near the active vehicle and facilities. Stream chunks by distance and activity, not just camera visibility. Active vehicles, landing zones, tower arms and payload objects pin their required chunks in memory.

Landing surfaces should distinguish concrete, steel deck, gravel, sand and water. Surface response may begin as friction/restitution presets; do not claim granular soil simulation unless implemented.

## 6. Mobile performance architecture

Target: Galaxy A15 5G, Dimensity 6100+, Mali-G57 MC2, 4 GB RAM, 720p/60 aspiration with stable fallback. This is a target, not a verified result.

Benchmark Godot Mobile/Vulkan and Compatibility/OpenGL ES on the actual phone. Profile CPU and GPU separately. Use:
- fixed simulation budget and physics interpolation;
- bounded active rigid bodies and simplified collision shapes;
- region streaming, LOD, frustum/occlusion culling and instancing;
- material atlases, mipmaps and ETC2/ASTC only after device validation;
- bounded particles and low-cost distant plumes;
- selective shadows/reflections/post-processing;
- background simulation tiers for distant entities;
- texture/audio streaming and explicit memory budgets.

Do not enable Godot large-world coordinates by default on the A15: official docs warn of performance and memory penalties on lower-end mobile. Use floating origin/local zones with tests for contact and save continuity. Keep authoritative orbital state outside the local float scene.

## 7. Device profiling protocol

For each build record:
- exact commit SHA, Godot version, renderer, APK package and device/Android build;
- cold launch, menu, pad idle, ignition, ascent, high dynamic pressure, belly-flop, landing/catch and return-to-menu;
- median, 1% low and worst frame time; CPU/GPU timing if available;
- peak and steady memory, asset loading spikes;
- battery drain and device temperature/thermal throttling;
- touch latency, gesture recognition, safe-area clipping and readability;
- pause/background/resume, incoming-call interruption and process-death recovery.

Run sustained 15–30 minute sessions, not just a brief launch. A stable 30 FPS fallback is preferable to unstable 60 FPS. Do not claim device tested from desktop CI or APK export.

## 8. Acceptance tests

- Identical seed produces identical weather and scenario outcomes within declared deterministic tolerances.
- Wind affects air-relative loads and trajectory.
- Weather warnings correspond to the active model and checklist.
- Sea-state motion affects barge pose and recovery contact.
- Day/night direction follows time and latitude.
- Terrain collision matches landing surfaces.
- Streaming never unloads active collision partners or persistent entities.
- LOD transitions do not alter physical collision.
- 720p sustained frame-time/memory/thermal report on the Galaxy A15.
