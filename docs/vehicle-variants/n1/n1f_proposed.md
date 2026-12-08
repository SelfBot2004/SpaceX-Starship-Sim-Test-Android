# N1F proposed upgraded launcher — N1 variant research baseline

- Variant ID: `n1f_proposed`
- Status: `proposed_unflown`
- Flight profiles are design/history-specific; do not borrow another N1 variant's flight outcome.

## Stage/module roster

| Stage | Engine | Count | Thrust/engine (N) | Propellant | Landing guidance |
|---|---|---:|---:|---|---|
| Block_A | NK-33 | 30 | 1630000 | LOX/kerosene | NO |
| Block_B | NK-43 | 8 | 1630000 | LOX/kerosene | NO |
| Block_V | NK-39 | 4 | 1000000 | LOX/kerosene | NO |

## Mission profiles

| Flight type | Trajectory | Compatible autopilots | Sequence profile |
|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT_AND_STAGING, ORBITAL_INSERTION | n1f_proposed:ORBITAL_INSERTION |
| LUNAR_INJECTION | ORBITAL | ASCENT_AND_STAGING, ORBITAL_INSERTION | n1f_proposed:LUNAR_INJECTION |

## Evidence and guidance

This is an unflown design or planned configuration. Its sequence is a design reconstruction, not a flight telemetry record. The simulator must label the profile as proposed/planned and must not claim flown performance.

KORD paired-engine monitoring is available only on historical test-flight profiles. No booster landing or Starship-style aerodynamic recovery is assigned.

## Research sources

- [N1 research folder](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/n1)
- [NASA N1 history](https://www.nasa.gov/wp-content/uploads/static/history/SP-4408pt1.pdf)
- [Soviet Reach for the Moon](https://www.lpi.usra.edu/publications/books/sovietReach/index.pdf)

Unknown values remain null; design assumptions remain labelled as design assumptions.
