# Research Sources, Licences and Attribution

**Audit started:** 5 December 2026  
**Purpose:** Track public repositories and other references consulted during development of Starship Flight Simulator. This is both a research bibliography and a living third-party rights register.

## Rules for using external material

1. Publicly accessible does not mean public domain or freely reusable.
2. A credit, hyperlink or acknowledgement does not replace permission or a licence.
3. Inspect the exact upstream licence and the specific files before copying code, datasets, images, models, sounds, documentation or other assets.
4. Keep required copyright notices, licence texts, attribution notices and modification notices with redistributed material.
5. Track each imported item separately. A repository-level licence may not cover third-party files, embedded media, telemetry data, or content supplied by another rights holder.
6. If no licence is present, the licence is unclear, the repository cannot be inspected, or the data's rights are ambiguous, treat the material as **reference only**. Do not copy, bundle, modify or redistribute it without permission.
7. Independently implement general ideas and mathematical principles from research. Do not copy protectable source expression, code structure, art, documentation or other creative assets.
8. Re-check licences before each release. Licences, repository contents and ownership can change.

## Status meanings

- **Research only:** May be read and used to guide independent analysis; no source material copied into this project.
- **Licence identified — reuse not yet approved:** A licence file is visible, but no specific code/data/asset has been approved or imported. Check file-level rights and comply with all licence terms before reuse.
- **Permission needed / unclear:** No repository licence was found or rights in the relevant data/assets are unclear. Do not reuse without written permission or a clear applicable licence.
- **Unavailable for audit:** Repository could not be retrieved through the connected GitHub inspection at audit time. Do not rely on it or reuse material until independently re-checked.

## Flight telemetry and data extraction

### Chris Billington — starship_telemetry
- Repository: https://github.com/chrisjbillington/starship_telemetry
- Files inspected: README.md and LICENSE.md.
- Licence observed: MIT; copyright notice identifies Chris Billington, 2023.
- Subject: Extraction and analysis of telemetry from the 20 April 2023 Starship–Super Heavy Integrated Flight Test; includes a CSV data workflow and scripts for processing/plotting.
- Potential research use: Compare ascent trends, altitude/position/velocity/acceleration estimates, dynamic pressure and Mach calculations. Understand the assumptions used to transform broadcast telemetry into flight estimates.
- Current status: **Licence identified — reuse not yet approved.** No code or CSV has been imported. If any MIT-licensed code is later reused, include the original copyright and permission notice and record modifications. Verify whether each data file is covered by the repository licence before redistributing it.
- Attribution: Chris Billington, starship_telemetry (2023), MIT License.
- Source licence: https://github.com/chrisjbillington/starship_telemetry/blob/master/LICENSE.md
- Source README: https://github.com/chrisjbillington/starship_telemetry/blob/master/README.md

### Sofie Brink — StarshipTelemetryExtractor
- Repository: https://github.com/SofieBrink/StarshipTelemetryExtractor
- Files inspected: README.md and LICENSE.md.
- Licence observed: MIT; copyright notice identifies Sofie, 2024.
- Subject: FFmpeg frame extraction and Tesseract OCR to read broadcast telemetry; includes handling for gaps and anomalous OCR values.
- Potential research use: Evaluate OCR extraction methodology, error handling and telemetry-quality warnings. Do not treat OCR output as ground truth.
- Current status: **Licence identified — reuse not yet approved.** No code or extracted data has been imported. Any reuse must retain the MIT copyright and permission notice.
- Attribution: Sofie Brink, StarshipTelemetryExtractor (2024), MIT License.
- Source licence: https://github.com/SofieBrink/StarshipTelemetryExtractor/blob/main/LICENSE.md
- Source README: https://github.com/SofieBrink/StarshipTelemetryExtractor/blob/main/README.md

### osajus — starship_telemetry
- Repository: https://github.com/osajus/starship_telemetry
- Files inspected: README.md and LICENSE.
- Licence observed: MIT; copyright notice identifies osajus, 2023.
- Subject: OCR-extracted telemetry from Starship Integrated Flight Test videos, with manually cleaned CSV data. The author explicitly makes no claim to data accuracy.
- Potential research use: Cross-check broad telemetry trends against other independent extractions; quantify disagreement and missing values.
- Current status: **Licence identified — reuse not yet approved.** No code or CSV has been imported. Confirm that the licence covers the individual data files before bundling or redistributing them.
- Attribution: osajus, starship_telemetry (2023), MIT License.
- Source licence: https://github.com/osajus/starship_telemetry/blob/main/LICENSE
- Source README: https://github.com/osajus/starship_telemetry/blob/main/README.md

### Meithan — Starship_IFT2
- Repository: https://github.com/meithan/Starship_IFT2
- Files inspected: README.md and LICENSE.
- Licence observed: GNU General Public License v3.0 (GPL-3.0).
- Subject: Flight variables for IFT-2 estimated from live telemetry, with analysis scripts, data and plots.
- Potential research use: Compare independent IFT-2 flight estimates and study the analysis methodology. Cross-check assumptions and derived quantities rather than importing its estimates uncritically.
- Current status: **Research only; code reuse requires a separate GPL-3.0 compliance decision.** No code, plots or data have been imported. If GPL-covered code is incorporated into a distributed derivative work, the applicable GPL obligations may affect distribution and licensing of that covered work. Obtain specialist advice if needed before combining it with this project's code. The licence status of data/plots should be checked separately.
- Attribution: Meithan, Starship_IFT2, GPL-3.0.
- Source licence: https://github.com/meithan/Starship_IFT2/blob/main/LICENSE
- Source README: https://github.com/meithan/Starship_IFT2/blob/main/README.md

### R4yGM — SpaceXTelemetry-Api
- Repository: https://github.com/R4yGM/SpaceXTelemetry-Api
- Files inspected: README.md and repository root listing.
- Licence observed: No LICENSE file was present in the inspected root listing. The README describes extracted/analysed telemetry for historical Falcon/Dragon/GPS/Starlink missions and warns that not all launches or data products are available.
- Potential research use: Learn which telemetry fields and analysis products have been published (altitude, speed, acceleration, vertical/horizontal speed, downrange, phase and some atmospheric quantities). It is not a Starship-specific authoritative dataset.
- Current status: **Permission needed / unclear.** Publicly hosted CSV/JSON/plots are not automatically reusable. Do not download into the game, bundle, mirror, modify or redistribute these datasets without confirming permission and data provenance. Repository code and data rights may differ.
- Attribution if cited as a research reference: R4yGM, SpaceXTelemetry-Api (repository; no licence identified during this audit).
- Source: https://github.com/R4yGM/SpaceXTelemetry-Api

## Simulation and physics projects

### 4M4Z3 — starship-sim
- Repository: https://github.com/4M4Z3/starship-sim
- Public repository page was visible during web research, describing a browser-based Starship simulation with orbital mechanics, atmosphere, mass properties, engines, controls, recovery and tests.
- Audit limitation: The connected GitHub repository/file API returned 404 when attempting to inspect the repository contents. No licence could be verified from the inspected material.
- Potential research use: Candidate for a later architecture and modelling review only after the repository is accessible and its licence is verified.
- Current status: **Unavailable for audit; no reuse.** Do not copy code, tests, models or assets. Re-check the live repository and licence before relying on it.
- Source page: https://github.com/4M4Z3/starship-sim

### astrogeekdk — Starship-Simulator
- Repository: https://github.com/astrogeekdk/Starship-Simulator
- Previously identified as a Three.js/Cannon.js Starship simulation reference.
- Audit status: Licence and current file contents have not been verified in this audit.
- Potential research use: Candidate reference for staging, orbital insertion and early recovery approaches after licence and repository verification.
- Current status: **Research lead only; permission/licence unclear. No reuse.**

### stevederico — starship-sim
- Repository: https://github.com/stevederico/starship-sim
- Public README identifies the project as an unofficial browser fan game and states an MIT licence.
- Potential research use: Compare its flight-phase organisation, booster catch gameplay, testing approach and separation of game logic from rendering.
- Current status: **Licence identified — reuse not yet approved.** No code or assets imported. Verify the current LICENSE file and individual asset provenance before any reuse.
- Source README: https://github.com/stevederico/starship-sim

## Mission and vehicle reference databases

### r-spacex — SpaceX-API
- Repository: https://github.com/r-spacex/SpaceX-API
- Previously identified as a historical structured API for launch, rocket, payload, capsule, crew, site and landing-site information. The repository was reported as archived in 2026.
- Potential research use: Historical mission metadata and cross-checking public launch/payload identifiers.
- Current status: **Historical reference only.** Re-check the repository's current licence and field provenance before using or redistributing records. Do not assume that every linked image, mission description or third-party field has the same rights as the API code.

## Data quality and evidence handling

Every numeric input considered for simulation should have a record containing:
- Parameter name and units.
- Vehicle generation, mission and flight phase.
- Source URL and exact source file/section where possible.
- Whether it is directly displayed, OCR-extracted, calculated, estimated, inferred or game-designed.
- Extraction/processing method and assumptions.
- Uncertainty, gaps, outliers and known limitations.
- Cross-checks against independent sources.
- Date reviewed and reviewer notes.
- Whether the value is approved for tuning, validation only, or excluded.

Do not silently merge conflicting sources. Preserve original units and values, document conversions, and keep derived calculations reproducible. Telemetry from Falcon or Dragon must not be presented as Starship data. Historical Starship vehicle configurations must not be treated as the current vehicle without qualification.

## Project-specific implementation policy

- The simulator's physics code will be written independently unless a specific upstream component is approved for reuse.
- Research findings can inform model design, but values remain tagged as verified, measured/estimated, inferred or game-designed in the game plan and data resources.
- No third-party source code, CSV/JSON datasets, plots, screenshots, video frames, textures, models, logos, sounds or documentation have been copied into the project as part of this audit.
- If a source is later incorporated, add an entry with exact files, commit/tag/version, licence, copyright holder, required notice, modifications, and the location where the material is used.
- Keep a copy of every applicable third-party licence and attribution notice in a suitable third_party/ or licenses/ directory when material is actually redistributed.
- Do not use SpaceX or NASA logos, official imagery or branded assets without checking the applicable rights. The project can use factual names descriptively and create original visual assets.

## Change log

- 2026-12-05: Initial research and licence audit. Confirmed MIT notices in Chris Billington, Sofie Brink and osajus telemetry repositories; identified GPL-3.0 in Meithan's IFT-2 analysis repository; recorded unclear/unverified rights for other leads. No third-party files imported.
