# In-Game Credits Screen — Design and Implementation Specification

**Status:** Specification plus V1 implementation.  
**Implementation status:** The native Android V1 title-screen app includes an AI transparency statement in its Credits & Licences dialog. The full category-based credits interface described below remains a future enhancement.

## Purpose

Provide a readable in-game credits and third-party notices screen that acknowledges research contributors and any creators whose code, data, models, textures, fonts, sounds or other assets are actually included in a release.

The screen must not imply that a research reference has been incorporated into the game. It must distinguish research acknowledgement from third-party material shipped with the application.

## AI transparency disclosure

The V1 Credits & Licences dialog includes a readable AI Transparency section. It explains the development uses of AI, review of AI-assisted contributions, and the need to verify technical claims, behaviour, tests, provenance and licences. It must not imply that AI output is automatically correct or that AI replaces the project author's responsibility. Keep wording consistent with the README and CREDITS.md.

## Entry point

- Add a **Credits & Licences** item under the main menu's Settings / About area.
- Also expose it from the pause menu, without interrupting a live flight.
- Opening credits must not pause, reset, save or otherwise alter the current World.
- The screen must be accessible offline; include the notices and licence texts required for materials bundled in the APK.

## Screen layout

Use the project's original mission-control visual language: dark neutral background, restrained accent colour, clean high-contrast typography and compact technical layout. Do not copy SpaceX broadcast graphics or NASA branding.

Recommended sections:
1. Project and independence notice.
2. Research acknowledgements.
3. Third-party code and software.
4. Data and scientific sources.
5. 3D models, textures and visual assets.
6. Fonts, icons and UI assets.
7. Audio and music.
8. Full licence texts and third-party notices.
9. Link to the full online credits and research register.

Use category tabs or a compact vertical list with a scrollable detail panel. Keep the screen usable in landscape on a 720p target render and adapt to phone safe areas. Use touch-friendly controls and readable text; do not make the credits a tiny legal-text wall.

## Attribution record model

Credits should be generated from structured, version-controlled project data rather than manually duplicated across multiple UI scenes.

Suggested resource fields:
- id: stable unique identifier.
- category: research, code, data, model, texture, font, icon, audio, music or other.
- title: exact item title.
- creator: creator(s) and rights holder(s), as credited by the source.
- source_url: canonical source/item URL.
- version: asset version, repository commit/tag or dataset identifier.
- license_name: exact licence name and version.
- license_url: canonical licence text.
- notice_text: exact required copyright/attribution notice.
- changes: modifications made by this project.
- usage_location: scene, screen, data resource or feature.
- distribution: bundled in APK, repository only, linked externally or research-only.
- status: research-only, approved-for-use, incorporated, permission-required or retired.
- reviewed_on: date exact item and licence were checked.

Only records with status incorporated should appear under the shipped-material sections. Research-only entries belong in a separate acknowledgements section and must be labelled clearly.

## Legal and content rules

- Do not infer licence from a website, search result, file extension or repository visibility.
- Record exact licence version and retain required licence/copyright text in the release package.
- For permissive licences, satisfy notice and attribution requirements.
- For copyleft licences, perform a compatibility review before integrating or distributing covered code.
- For CC BY material, include creator, title, source, licence and change indication as required.
- Do not bundle NC or ND assets where the planned use conflicts with those terms.
- Check third-party rights in NASA-hosted and other government-hosted files individually.
- Do not use NASA insignia, SpaceX logos or other marks in a way that suggests endorsement.
- External links are optional conveniences; required notices must remain available offline.
- If an item is removed from the game, retain historical attribution where necessary to explain older releases, and update current distribution notices.

## Mobile implementation guidance

- Implement as a lightweight Godot Control scene; no 3D rendering or physics should run specifically for the credits screen.
- Use a virtualised or modest scroll container if the attribution list becomes large.
- Open URLs only through a safe platform/browser action and keep the exact URL visible/copyable.
- Provide a back button with consistent Android back-navigation behaviour.
- Respect system font scaling where feasible and ensure adequate contrast.
- Do not load remote images, web fonts or remote scripts to display credits.
- Test touch scrolling, orientation/layout, safe areas, offline display and long licence text.

## Acceptance criteria

- The credits screen can be opened from main menu and pause menu.
- It does not change or pause the active World merely by opening or closing.
- It works offline and displays all notices required for assets included in the installed build.
- Research references are visibly separated from material actually incorporated.
- Each incorporated item has a source, creator, version and verified licence/permission record.
- Licence text and copyright notices are accessible without an internet connection where required.
- No unverified or permission-required item is presented as approved.
- Layout is readable on the target Android screen and touch navigation works.
- Automated or manual release checks compare bundled third-party items against the attribution register.

## Relationship to repository documentation

- CREDITS.md is the human-readable project-wide acknowledgement and third-party notice index.
- docs/RESEARCH_SOURCES.md is the detailed research bibliography and rights audit.
- This specification defines the future in-game screen.
- The eventual Godot project should contain the structured attribution data and the actual Credits UI scene. Those implementation files should be added only when the application project is present.
