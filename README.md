<div align="center">

# ASTERION
### LAUNCH SIMULATOR

**Build. Launch. Reach Orbit.**

An independent rocket-flight sandbox focused on building launch vehicles, planning missions and flying from liftoff to orbit — with recovery and landing challenges along the way.

[Development branch](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development) · [Development plan](docs/DEVELOPMENT_PLAN.md) · [Brand specification](docs/BRANDING.md)

</div>

---

## Take control of a launch

Asterion is being developed as an Android-first rocket simulator with a deliberately approachable flight experience and room to explore the engineering behind a mission.

The aim is to make the whole launch sequence enjoyable: choose a vehicle, configure a mission, work through launch and staging, guide the upper stage into space, and attempt a safe return. You are not just watching a launch — you are responsible for making it happen.

## What you will be able to do

The following describes the intended game experience. Features are at different stages of development and are not all available in a playable build yet.

- **Explore rocket families** — a growing catalogue spanning historic, current and next-generation launch vehicles.
- **Configure a vehicle** — select compatible vehicle components, launch infrastructure and mission features as the content catalogue develops.
- **Plan a flight** — build and edit flight plans, then use them as a guide during a mission.
- **Fly manually or use assistance** — retain hands-on control while using autopilot support where available.
- **Launch and stage** — manage powered ascent, stage separation and the transition towards space.
- **Reach orbit** — work towards stable orbital flight and understand how your trajectory develops.
- **Attempt recovery** — tackle atmospheric return, landing and booster-recovery scenarios as those systems are implemented.
- **Experiment and improve** — use flight telemetry and repeatable scenarios to understand what worked and what did not.

Asterion is intended to be a sandbox: experiment with different vehicles and mission profiles rather than follow one fixed campaign.

## Built for Android

- Designed around touch controls and phone-sized displays.
- Lightweight 2D simulation with a layered, 2.5D-style visual presentation.
- Offline-friendly design; core play should not depend on an online account.
- Performance-conscious rendering intended to support a range of Android devices.

The project currently targets Godot 4.x and Android. Actual device compatibility, performance and minimum requirements will be published after repeatable testing on physical devices.

## Development status

Asterion is actively being built. The repository contains the application foundation, simulation systems, data structures, research material and QA work, but **there is not yet a verified public release build**.

Some systems are prototypes or foundations rather than finished player-facing features. Screenshots, feature lists and documentation should not be read as proof that every described feature is currently playable.

Follow the [development plan](docs/DEVELOPMENT_PLAN.md) for implementation progress. Builds will be labelled clearly when they are suitable for testing.

## AI development handover

This repository maintains a persistent project checkpoint for AI agents and developers. Start with [AI handover](docs/AI_HANDOVER.md), then follow the mandatory [AI instructions](docs/AI_INSTRUCTIONS.md). Every work session must maintain the [development log](docs/DEVELOPMENT_LOG.md), [QA test register](docs/QA_TEST_REGISTER.md) and [vehicle completion matrix](docs/VEHICLE_COMPLETION_MATRIX.md). Repository-wide rules are in [AGENTS.md](AGENTS.md).

## Project identity

Asterion uses a restrained monochrome aerospace identity.

| Brand element | Specification |
|---|---|
| Name | Asterion Launch Simulator |
| Short name | Asterion |
| Tagline | Build. Launch. Reach Orbit. |
| Graphite | `#10151B` |
| Titanium | `#E7EBEF` |
| Industrial grey | `#65717D` |

The emblem is an original, unbranded geometric rocket outline, maintained as editable vector artwork in `assets/branding/`. The logo and interface use only the approved monochrome palette.

## Credits and acknowledgements

Asterion is an independent project. It is not affiliated with, endorsed by, or sponsored by any space agency, launch provider, game studio or other third-party organisation.

- **Asterion project:** original project concept, product identity and integration are maintained in this repository.
- **Godot Engine:** the project is built with Godot. Godot is a trademark of its respective owner; see the [Godot website](https://godotengine.org/) for engine information and licensing.
- **Third-party material:** any external code, fonts, sound, research material or assets incorporated into a release will be identified in the relevant third-party notices with its source and applicable licence. Material used only as research or reference is not automatically included in the app.

Rocket and organisation names may be used descriptively to identify real-world vehicles or subjects. Their names, marks, designs and associated intellectual property remain the property of their respective owners. Their appearance in project documentation does not imply endorsement or a commercial relationship.

If you believe material in this repository has been attributed incorrectly or used outside its permitted terms, please open an issue with the relevant file and source so it can be reviewed.

## Commercial plans

Asterion may be offered as a paid product in the future. No price, release date or commercial availability is being promised at this stage. Any material included in a paid release will need to be checked for commercial-use permissions, attribution requirements and redistribution restrictions before publication.

Unless a separate licence is provided, do not assume that this repository's original code, artwork, branding or documentation is licensed for reuse. Third-party components remain subject to their own licences.

## Follow development

- [Browse the source](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android)
- [Read the development plan](docs/DEVELOPMENT_PLAN.md)
- [Read the research archive index](docs/RESEARCH_ARCHIVE_INDEX.md)
- [Read the modular content design](docs/MODULAR_CONTENT_AND_MOD_API.md)
- [Read the Android and QA notes](android/README.md)

---

<div align="center">

**ASTERION LAUNCH SIMULATOR**  
*Build. Launch. Reach Orbit.*

</div>


## Working cadence and shift handover

During active development, AI agents are required to check in with the user at least every 10 minutes, submit coherent code changes in small commits, and update the [live AI handover](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/AI_HANDOVER.md) with the exact point reached, tests, blockers, direct file links and next action. This cadence cannot run autonomously after a chat session has ended; the committed handover preserves continuity.
