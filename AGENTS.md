# Repository agent and contributor instructions

Read this file before changing this repository.

## Mandatory first reads
1. [Implementation Handbook](docs/IMPLEMENTATION_HANDBOOK.md)
2. [Master Feature Register — complete approved product scope](docs/MASTER_FEATURE_REGISTER.md)
3. [Current execution plan and gates](docs/IMPLEMENTATION_WORK_ORDER.md)
3. [Master game plan](docs/GAME_PLAN.md)
4. [Development roadmap](docs/DEVELOPMENT_ROADMAP.md)
5. The system-specific guide linked by the task.

## Project rules
- This is an Android-first, four-World, sandbox Starship flight simulator built with Godot 4. It is not a career, tycoon, progression or replay game.
- The primary initial device is the Samsung Galaxy A15 5G. Desktop CI is not device validation.
- Keep the existing four-World requirement. Each World must own its own mutable simulation state and persistent assets.
- Use SI units. In physical scenes, 1 Godot world unit represents 1 metre unless a documented conversion is unavoidable.
- Ship and Super Heavy must become separate physical vehicles with independent engines, propellant, guidance, failure, recovery and persistence.
- A catch is successful only through actual physics contacts, valid relative motion and load/constraint checks. Never fake a catch by snapping, teleporting, zeroing velocity or freezing the vehicle.
- Distinguish verified historical facts, estimates, engineering inferences and game-designed abstractions. Never invent confidential SpaceX data.
- No SpaceX logo or claim of affiliation. Record source, licence, exact asset revision/hash, attribution and modifications for every third-party asset. Do not ship assets until redistribution rights are verified.
- Keep performance and memory appropriate for a 4 GB Android device. Profile before adding visual complexity.
- Do not merge, close, retarget or rewrite existing branches/PRs unless the user explicitly instructs it.
- Do not change project scope or start implementation merely because a guide describes it. Follow the user's explicit task.
- Do not report a feature complete because a data record, mock-up, placeholder, visual proxy or schema exists.

## Required status vocabulary
Use the project's lifecycle exactly and state evidence:
- PLANNED
- IN DEVELOPMENT
- IMPLEMENTED
- AUTOMATED TESTED
- DEVICE TESTED
- RELEASED

A feature may advance only when its gate is met. Record the tested commit SHA, test command/workflow, result, device details where applicable, and known limitations.

## Change discipline
- Inspect the current branch, HEAD, working tree equivalent, existing implementation and tests before editing.
- Prefer small, isolated, reviewable commits.
- Add or update automated tests with each behavioural change.
- Update the relevant guide, roadmap, README and status records when reality changes.
- Never silently overwrite user work or reset a branch.
- Keep development PRs draft until the user asks otherwise.


## Complete approved product scope

`docs/MASTER_FEATURE_REGISTER.md` is the canonical approved backlog for the complete simulator feature set. Read it before adding, removing or narrowing product scope. All entries remain PLANNED until runtime implementation and their required test/device evidence exist. Preserve the four-World, Android-first, Earth-first and physical-integrity constraints. The explicitly excluded career/tycoon/progression and player-facing replay concepts must not be reintroduced.
