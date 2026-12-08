# Non-Starship launch vehicle baselines

These files establish the first data-only baseline for the ten additional vehicle families researched in the companion repository.

## Files

- [Saturn V](saturn-v.json) — `data/vehicles/baselines/saturn-v.json`
- [Falcon 9 Block 5](falcon-9.json) — `data/vehicles/baselines/falcon-9.json`
- [Falcon Heavy](falcon-heavy.json) — `data/vehicles/baselines/falcon-heavy.json`
- [Titan II GLV / Gemini Launch Vehicle](titan-ii-glv-gemini.json) — `data/vehicles/baselines/titan-ii-glv-gemini.json`
- [Soyuz-2.1a with Fregat](soyuz-2-1a-fregat.json) — `data/vehicles/baselines/soyuz-2-1a-fregat.json`
- [N1 launch vehicle (flown test-article family)](n1.json) — `data/vehicles/baselines/n1.json`
- [New Glenn 7x2 baseline](new-glenn.json) — `data/vehicles/baselines/new-glenn.json`
- [New Shepard booster and capsule system](new-shepard.json) — `data/vehicles/baselines/new-shepard.json`
- [Rocket Lab Neutron — 2025 design baseline](neutron.json) — `data/vehicles/baselines/neutron.json`
- [Rocket Lab Electron](electron.json) — `data/vehicles/baselines/electron.json`

- `index.json` — family index, status and integration rules.

## Research provenance

Full research remains in the separate private repository: https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles

Each vehicle JSON records its source research folder and source documents. Primary source URLs are retained inside each record. Do not treat this baseline as a replacement for the detailed research dossiers.

## Data policy

- SI units; source-reported conditions retained in notes.
- Unknown values are `null`, not guessed.
- Historical, current, announced, planned and unflown configurations remain distinct.
- Recovery-capable stages are separate physical bodies where required.
- Payload spacecraft, orbital transfer stages and fairings are not conflated with launch vehicle stages.
- This is a data-only baseline. Runtime loading, vehicle physics, visuals, mission planner entries and QA coverage are separate implementation tasks.
