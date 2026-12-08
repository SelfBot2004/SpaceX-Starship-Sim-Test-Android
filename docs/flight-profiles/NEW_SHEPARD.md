# New Shepard booster and capsule flight profiles

New Shepard's booster and capsule have different return systems and are represented as separate recovery states.

## Crewed suborbital reference profile

| T+ (s) | Event | Behaviour |
|---:|---|---|
| 0 | Liftoff | Vertical suborbital ascent |
| 30 | Ascent milestone | Powered ascent |
| 210 | Kármán-line crossing / capsule separation | Booster enters coast; capsule return state becomes independent |
| 360 | Capsule return-to-Earth phase | Track capsule descent separately |
| 510 | Capsule parachute descent | Track capsule parachute deployment |
| 660 | Capsule touchdown | Mark capsule landed, not booster landed |

The 100 km target is the official Kármán-line milestone. These are published experience-profile milestones, not high-rate flight telemetry.

## Booster-only recovery

The booster uses vertical powered landing guidance. It does not use Falcon-style boostback, grid fins or a parachute landing. The recovery controller coasts to apogee, maintains vertical orientation and performs a powered descent.

## Capsule-only and abort tests

Capsule parachute guidance and capsule abort guidance are separate autopilot modes. A capsule touchdown event must never mark the booster as landed. The current simulation tracks capsule separation/parachute/touchdown state independently from the booster controller; full independent capsule rigid-body rendering remains a separate implementation item.

Source: [Blue Origin New Shepard experience profile](https://www.blueorigin.com/new-shepard/experience).
