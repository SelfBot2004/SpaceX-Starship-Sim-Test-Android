# N1-L3 planned lunar stack — N1 variant research baseline

- Variant ID: `n1_l3_planned`
- Status: `planned_unflown`
- Flight profiles are design/history-specific; do not borrow another N1 variant's flight outcome.

## Stage/module roster

| Stage | Engine | Count | Thrust/engine (N) | Propellant | Landing guidance |
|---|---|---:|---:|---|---|
| Block_A | NK-15 | 30 | 1510000 | LOX/kerosene | NO |
| Block_B | NK-15V | 8 | 1510000 | LOX/kerosene | NO |
| Block_V | NK-21 family | 4 | 1000000 | LOX/kerosene | NO |
| Block_G | NK-19 | 4 | 1000000 | LOX/kerosene | NO |
| Block_D | RD-58 | 1 | 80000 | LOX/kerosene | NO |

## Mission profiles

| Flight type | Trajectory | Compatible autopilots | Sequence profile |
|---|---|---|---|
| LUNAR_INJECTION | ORBITAL | ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART | n1_l3_planned:LUNAR_INJECTION |

## Evidence and guidance

This is an unflown design or planned configuration. Its sequence is a design reconstruction, not a flight telemetry record. The simulator must label the profile as proposed/planned and must not claim flown performance.

KORD paired-engine monitoring is available only on historical test-flight profiles. No booster landing or Starship-style aerodynamic recovery is assigned.

## Research sources

- [N1 research folder](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/n1)
- [NASA N1 history](https://www.nasa.gov/wp-content/uploads/static/history/SP-4408pt1.pdf)
- [Soviet Reach for the Moon](https://www.lpi.usra.edu/publications/books/sovietReach/index.pdf)

Unknown values remain null; design assumptions remain labelled as design assumptions.
