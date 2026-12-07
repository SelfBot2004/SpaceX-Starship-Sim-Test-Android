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


---

## Government technical publications, investigations and public documentation

### NASA Technical Reports Server (NTRS)
- Portal: https://ntrs.nasa.gov/
- Use: Search NASA-created or NASA-funded technical reports, conference papers, journal articles, patents, images and technical videos relevant to propulsion, aerodynamics, thermal protection, orbital mechanics, structures, guidance, navigation and control, launch infrastructure and human spaceflight.
- Rights: NTRS content is not covered by one blanket licence. NASA's STI copyright guidance says US government works are generally not protected by US copyright, but NASA-hosted materials can contain privately authored or licensed material. Individual record metadata and copyright notices must be checked before reproducing or redistributing anything.
- Current status: **Research source; item-by-item rights check required.** Cite the report title, authors, report number, publication date, NTRS record and relevant page/figure. Prefer independently implementing equations and recording numerical values with provenance.
- Guidance: https://sti.nasa.gov/disclaimers/
- Portal description: https://ntrs.nasa.gov/?method=about

### NASA Images, Media and 3D resources
- Media guidance: https://www.nasa.gov/nasa-brand-center/images-and-media/
- Brand guidance: https://www.nasa.gov/nasa-brand-center/
- Use: NASA-origin imagery, audio, video, public 3D models, texture maps and polygon data may be useful for factual reference or eligible asset use in the simulator.
- Rights: NASA says its content is generally not subject to US copyright, subject to its media guidelines. This does **not** mean every file hosted by NASA is unrestricted. Third-party copyright notices, identifiable people, trademarks, NASA insignia/logotypes/identifiers, endorsement implications, and embedded licensed music/footage require separate treatment. NASA specifically says its insignia/logotype/identifiers are not public domain.
- Current status: **Potential asset source; inspect each item's metadata and notices before importing.** Keep the original asset page, creator/agency credit, item title/ID, download date, source URL and any required acknowledgement. Never use NASA branding in a way that implies NASA endorsement or affiliation.
- NASA's media guidance expressly includes files used in 3D models, such as texture maps and polygon data, but item-level third-party rights still apply.

### NASA Science Data Portal
- Licensing guide: https://science.data.nasa.gov/about/license
- Use: Scientific datasets for planetary bodies, atmospheres, terrain, Earth observation, space environment and other simulator research.
- Rights: NASA's portal distinguishes data with an explicit licence, NASA-led mission data generally marked CC0 unless a restrictive notice applies, and other data supplied without warranty where provenance and rights must be validated. The individual dataset's metadata and provider terms take precedence.
- Current status: **Dataset-by-dataset review required.** Record dataset DOI/identifier, provider, version, licence, citation and processing history. Do not assume a NASA-hosted third-party dataset is CC0.

### FAA public records and Starship mishap material
- FAA newsroom: https://www.faa.gov/newsroom
- FAA Starship investigation and statements: https://www.faa.gov/newsroom/statements/general-statements
- Example FAA Starship mishap closure notice: https://www.faa.gov/newsroom/faa-closes-spacex-starship-mishap-investigation
- Use: Public launch licensing material, environmental assessments, public safety information, mishap investigation notices, corrective-action summaries and regulatory context. These sources can inform the simulator's historical event records and broad failure/damage scenarios.
- Rights: US federal government works prepared by federal employees in official duties are generally not protected by US copyright, but a hosted file may contain third-party material, contractor contributions, photographs, charts or other restricted content. Do not infer that every attachment or embedded item is public domain. Check document-specific notices and provenance.
- Accuracy: An FAA closure notice or public statement may summarise findings without publishing the full underlying technical investigation report. The FAA has described some Starship investigations as SpaceX-led and FAA-overseen/accepted; do not describe such reports as wholly independent FAA investigations unless the specific source supports that wording.
- Current status: **Research and factual citation source; individual document and attachment rights check required.** Keep exact report title, docket/document number, date, issuing office and link. Separate FAA-confirmed findings from SpaceX statements, media reporting and simulator inference.

### SpaceX official public updates and flight materials
- SpaceX content hub: https://www.spacex.com/content
- SpaceX updates: https://www.spacex.com/updates
- Use: First-party public mission timelines, vehicle-generation descriptions, official statements, public flight-test videos and launch/recovery footage. Useful for event chronology, visible configuration changes and qualitative validation.
- Rights: These are SpaceX-owned or SpaceX-published materials, not automatically open-licensed. Treat text, photographs, video, audio, graphics, diagrams and downloadable materials as **reference only** unless a specific reuse licence or written permission is provided. Linking to and factually citing a source is different from reproducing its content.
- Current status: **Reference only; no copying, extraction for redistribution, embedding, or asset reuse without rights clearance.** Do not use SpaceX logos or imply affiliation/endorsement. Factual names may be used descriptively, subject to applicable trademark rules.

## 3D models, textures, visual assets and fonts

### NASA 3D models and media assets
- Source starting point: NASA Images and Media Usage Guidelines (above), plus NASA public asset pages and their item-specific metadata.
- Intended use: Planetary surfaces, spacecraft and equipment reference, scientific visualisation assets, textures and public-domain-eligible models.
- Required audit: Save the exact asset page and identifier, creator/agency credit, copyright line, usage notes, source file format, download date and any modifications. Check for third-party components, insignia, logos and identifiable people.
- Status: **Not pre-approved as a blanket asset library.** Approve each asset individually before packaging it with the game.

### Kenney game assets
- Source: https://kenney.nl/assets
- Licence guidance: https://kenney.nl/support
- Kenney states that assets on its asset pages are CC0/public domain and may be used commercially; attribution is not required, although credit to Kenney is welcome. The Kenney logo is reserved for official studio projects.
- Intended use: Generic UI icons, placeholder props, effects or prototype assets where a matching pack's page and included licence confirm CC0.
- Status: **Candidate CC0 source; verify the exact asset pack page and included licence at download time.** Record pack title, URL, author, download date and any exceptions. Do not use Kenney's logo.

### Fonts — SIL Open Font License (OFL)
- Guidance: https://software.sil.org/fonts/faq/
- Intended use: UI typography and bundled font files.
- Rights: OFL fonts can generally be bundled with applications, including commercial applications, subject to the exact OFL version and font package conditions. Some fonts have Reserved Font Names and modification requirements.
- Status: **Potentially reusable after per-font verification.** Keep the OFL text and copyright notices with the font. Record family, version, designer/foundry, source URL and licence. Do not assume a font merely hosted on a font catalogue has OFL; inspect the actual package.

### Audio, sound effects and music
- Candidate sources: Kenney audio packs (https://kenney.nl/assets), Freesound (https://freesound.org/) and other libraries only where an individual asset's licence is explicit.
- Rights policy: Review the licence on each individual sound file. CC0 is preferred for uncomplicated redistribution. CC BY requires appropriate creator credit, source link, licence link and change indication. Avoid CC BY-NC for a project that may be distributed commercially or monetised. Avoid CC BY-ND if editing, remixing or adapting is needed. Do not assume a platform's general terms grant rights to every uploaded sound.
- Music: Music embedded in NASA/SpaceX videos or livestreams is not automatically reusable. Do not extract or reuse it. Use original audio, commissioned audio with a written assignment/licence, or separately licensed music.
- Status: **No third-party audio or music approved/imported by this audit.** Maintain an audio asset register containing exact file, creator, title, source URL, licence/version, attribution text, modifications and proof of permission.

## Asset-level attribution record template

For every third-party model, texture, image, font, icon, sound, music track, dataset or code file that is actually included, record:

| Field | Required record |
|---|---|
| Asset title | Exact title/name from source |
| Creator / rights holder | As credited by the source |
| Source | Canonical item URL and repository |
| Version | Commit, release, pack version or dataset version |
| Licence | Exact licence name and version, or written permission |
| Copyright notice | Exact required notice |
| Changes | Edited, converted, cropped, retopologised, remixed, compressed, etc. |
| In-game location | Scene, UI screen, audio event or data resource |
| Distribution | Bundled in APK, repository only, linked externally, etc. |
| Audit date | Date the exact item and licence were checked |

Keep a human-readable credits page in-game and a full legal/attribution register in the repository. The README should link to the register rather than trying to fit every individual asset credit into the front page. When third-party material is shipped, place the applicable licence and notices in the distribution package as required by its licence.

## Source-specific caution

- A source's technical accuracy and its legal reuse status are separate questions.
- A permissive licence on source code does not automatically license included data, screenshots, logos, models, music or linked resources.
- A government-hosted file may include non-government copyrighted material.
- A factual observation or independently derived measurement is not the same thing as redistributing a source's original chart, dataset or expressive presentation.
- If there is doubt, use the source as a citation/reference only, seek permission, or replace it with original work.

## Additional audit log

- 2026-12-05: Added NASA NTRS, NASA media/3D guidance, NASA Science Data Portal licensing guidance, FAA public records, SpaceX official public updates, Kenney CC0 asset guidance, SIL OFL font guidance and an individual audio-asset policy. These are source categories and review rules, not blanket approvals to redistribute every item.


## Flight 15 post-flight corroboration (13–14 November 2026)

These sources were consulted to correct the stale pre-launch wording on SpaceX's dedicated Flight 15 page. They are used as factual corroboration only; no photographs, video, graphics, article text or other third-party assets have been copied into the project.

- **Spaceflight Now — Starship returns to Starbase and a successful tower catch.** Reports the Ship's first tower catch and the booster offshore divert/loss. https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/
- **Space.com — Starship Flight 15 live updates: Starship lands from orbit for 1st time.** Reports the Ship catch and quotes webcast statements about the booster low-fuel-mass alarm and automated catch abort. https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt

These secondary reports do not establish the underlying root cause of the booster low-fuel-mass alarm. The simulator data therefore records the reported alarm and observed abort/divert sequence without assigning a confirmed hardware cause.


## Cinematography, launch-camera systems and sound research (5 December 2026)

These references inform original camera behaviour, shot composition, lighting, broadcast graphics and audio presentation. They are research references only. No footage, stills, music, graphics, film frames or third-party camera assets have been copied into the project.

### Launch and engineering camera coverage
- NASA, **NASA Teams Update Camera Software Ahead of Artemis II Launch** (17 September 2024). Documents 68 high-speed cameras on the mobile launcher and pad, countdown-triggered operation and use of imagery for post-launch analysis. https://www.nasa.gov/blogs/artemis/2024/09/17/nasa-teams-update-camera-software-ahead-of-artemis-ii-launch/
- NASA, **NASA Kennedy Teams Test High-Speed Cameras for Artemis II Mission** (29 January 2024). Details the integrated camera system and high-speed coverage. https://www.nasa.gov/blogs/missions/2024/01/29/nasa-kennedy-teams-test-high-speed-cameras-for-artemis-ii-mission/
- NASA, **Telling the NASA Story: A Look Behind the Scenes**. Describes broadcast infrastructure, UHD video routing, graphics and distributed production coordination. https://www.nasa.gov/centers-and-facilities/kennedy/telling-the-nasa-story-a-look-behind-the-scenes/
- NASA, **Rogers Commission Appendix — Photo-Optical System Functions**. Historical engineering camera coverage, including high-speed views of ignition, release mechanisms, debris and vehicle attitude. https://www.nasa.gov/history/rogersrep/v3appn.htm
- American Cinematographer, **Flashback: Photographing Apollo 11**. Historical launch camera placement, automatic sequencing and long-range tracking. https://theasc.com/article/flashback-photographing-apollo-11/
- Interstellar Gateway, **Starship Flight 5 Uncut Launch + Catch**. Independent public camera sequence used to study multi-angle launch and catch coverage; not an official SpaceX camera specification. https://www.youtube.com/watch?v=tw4aWcgYWgY
- Digital Trends, **YouTuber explains mechanics behind those amazing SpaceX rocket launch videos**. Secondary explanation of long-range tracking systems and high-speed launch imagery. https://www.digitaltrends.com/photography/shots-spacex-rocket-launches/

### Feature-film cinematography
- BAFTA, **Talking about Cinematography: BAFTA Sessions 2019**. Linus Sandgren discusses the documentary approach to *First Man*. https://www.bafta.org/stories/talking-about-cinematography-bafta-sessions-2019/
- American Cinematographer, **Moon Walk: First Man**. Detailed cinematography, format changes, naturalistic lighting and visual references. https://theasc.com/article/moon-walk-first-man/
- British Cinematographer, **Linus Sandgren FSF / First Man**. Lens, lighting, handheld and practical-lighting discussion. https://britishcinematographer.co.uk/linus-sandgren-fsf-first-man/
- Screen Daily, **First Man cinematographer Linus Sandgren on creating the film's spectacular IMAX sequences**. Documentary camera placement and environmental lighting. https://www.screendaily.com/features/first-man-cinematographer-linus-sandgren-on-creating-the-films-spectacular-imax-sequences/5135775.article
- Syfy, **Apollo 13 Cinematographer and Production Designer Reflect on Ron Howard's Inspiring Masterpiece**. Dean Cundey discusses immersive, procedural capsule point of view. https://www.syfy.com/syfy-wire/apollo-13-cinematography-production-design-interview
- Academy of Motion Picture Arts and Sciences, **Deconstructing Gravity**. Production planning, camera/light choreography and previsualisation. https://www.oscars.org/ar/node/61101
- CGW, **Making Space**. *Gravity* production planning and previsualisation for complex continuous camera movement. https://www.cgw.com/Press-Center/In-Focus/2013/Making-Space.aspx
- Post Magazine, **Director's Chair: Alfonso Cuarón — Gravity**. Long-take camera choreography and virtual lighting/camera systems. https://www.postmagazine.com/publications/2013/november-1-2013/directors-chair-alfonso-cuaron-gravity/

**Research boundary:** The design document translates public production discussions into original game requirements. It does not claim to reproduce confidential SpaceX production methods or any cited film's protected creative expression. All third-party media remains excluded unless separately licensed and recorded at asset level.


## Super Heavy V3 and hot staging

### SpaceX — Introducing Starship V3
- Source: https://new.spacex.com/updates
- Subject: SpaceX's public V3 description, including 33 Raptor 3 booster engines, three larger/lower grid fins, integrated hot stage, forward LOX dome exposure, tank-pressure and non-structural steel protection, and published Raptor 3 headline thrust.
- Use: Primary source for V3 architecture and the distinction between the V3 integrated hot stage and the earlier single-use protective interstage.
- Current status: **Research reference only.** No SpaceX CAD, artwork or source code copied.

### SpaceX — Starship Flight 11
- Source: https://www.spacex.com/launches/starship-flight-11/
- Subject: Public mission recap and event timeline, including hot staging, booster boostback, landing-burn engine sequence and hot-stage jettison.
- Use: Event ordering and broad operational sequence; not a complete control law or internal ring design.
- Current status: **Research reference only.** Mission timing is flight-specific and should not be treated as a universal profile.

### NASA — Starship Hot Staging: From Concept to Flight
- Source: https://www.nas.nasa.gov/SC24/research/project24.php
- Subject: NASA presentation of hot-staging CFD work. Describes Ship engine exhaust flowing through interstage vents and expanding around the booster at separation altitude.
- Use: Qualitative/CFD reference for why venting and plume exposure matter. The simulator's lumped thermal model is not a reproduction of NASA's CFD.
- Current status: **Research reference only.** No NASA images, animations or code copied.

### Sippel et al. — Evaluating launcher options for Europe in a world of Starship
- Source: https://elib.dlr.de/222347/1/Evaluating%20launcher%20options%20for%20Europe%20in%20a%20world%20of%20Starship.pdf
- Publication: Acta Astronautica 241 (2026), pp. 455–472.
- Subject: Analytical Raptor 3 performance estimates under stated assumptions, including mixture ratio, mass flow, thrust and specific impulse.
- Use: The current V3 booster configuration's 329.6 s sea-level Isp is analysis-derived from this source, not an official SpaceX guaranteed rating. The simulator retains an evidence label and does not treat the value as a measured flight curve.
- Current status: **Research reference only.** No paper figures or text reproduced in game assets.


### SpaceX — Starship vehicle specifications
- Source: https://new.spacex.com/vehicles/starship
- Subject: Public Super Heavy specifications including 72 m height, 9 m diameter, 3,650 t propellant capacity, 33 Raptor engines, and the 13 maneuverable centre / 20 perimeter engine grouping.
- Use: Primary source for V3 booster envelope, propellant capacity and engine grouping. The project's 72.3 m envelope is a more detailed visual target and remains a rounded/variant-specific representation.
- Current status: **Research reference only.** No SpaceX CAD or artwork copied.

### SpaceX — Starship's Thirteenth Flight Test
- Source: https://www.spacex.com/launches/starship-flight-13
- Subject: V3 booster completed the high-thrust portion of boostback with all 33 engines; the flight recap describes a modified engine startup sequence to accommodate timing variability.
- Use: Evidence for a V3 high-thrust boostback scenario and the need to model independent ignition/transient state. It does not establish a universal all-33 boostback profile.
- Current status: **Research reference only.** Flight-specific procedures are not assumed to be universal.

### SpaceX — Starship Flight 14
- Source: https://www.spacex.com/launches/starship-flight-14
- Subject: 31 of 33 engines relit for boostback; the landing burn used a high-thrust stage, then five engines for trajectory fine-tuning, then three before splashdown.
- Use: Reference for engine-out relight tolerance and the 13/5/3-style landing down-selection; this project's V3 13→5→3 controller is a simplified training abstraction.
- Current status: **Research reference only.** Do not treat this simplified controller as SpaceX's proprietary flight-control logic.

### SpaceX — Starship Flight 15
- Source: https://www.spacex.com/launches/starship-flight-15
- Subject: Public flight timeline for MECO, hot staging, boostback, landing burn and booster catch.
- Use: Broad event ordering for integrated two-stage and booster-recovery scenarios. Exact timings are flight-specific.
- Current status: **Research reference only.** Flight 15's timings are not universal mission constants.
