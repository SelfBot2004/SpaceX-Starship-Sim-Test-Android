# Falcon 9 recovery flight profiles

## Variant separation

- Falcon 9 v1.1 uses the CRS-4 ascent timeline through MECO, stage separation and second-stage ignition. Recovery events are sequence-only; Block 5 timestamps are not copied to v1.1.
- Full Thrust, Block 3 and Block 4 use the pre-Block-5 recovery procedure sequence without fixed times.
- Block 5 uses the SpaceX Twilight mission event timeline for the recovery sequence.
- Falcon 9 v1.0 has no booster-recovery profile in the catalogue.

## Block 5 event timeline

| T+ (s) | Event | Runtime action |
|---:|---|---|
| 72 | Maximum dynamic pressure | Mark max-Q |
| 135 | MECO | Engine cutoff |
| 138 | Stage separation | Stage-separation event |
| 142 | Booster flip | Reorient for boostback |
| 152 | Boostback start | Start boostback burn |
| 176 | Fairing separation | Record payload fairing event |
| 206 | Boostback cutoff | Stop boostback burn |
| 368 | Entry burn start | Start entry burn |
| 379 | Entry burn end | Switch to grid-fin guidance |
| 436 | Landing burn start | Start terminal landing |
| 454 | Booster landing | Capture/touchdown checkpoint |

Second-stage events are retained in the full mission timeline but are tagged as stage order 1; they must not ignite or cut off the first-stage recovery body.

| T+ (s) | Upper-stage event | Runtime stage binding |
|---:|---|---|
| 156 | Second-stage ignition | Stage order 1 |
| 489 | First upper-stage cutoff | Stage order 1 |
| 3,086 | Second-stage restart | Stage order 1 |
| 3,090 | Second upper-stage cutoff | Stage order 1 |
| 3,390 | Payload deployment | Stage order 1 |

## CRS-4 Falcon 9 v1.1 ascent reference

| T+ (s) | Event | Reference |
|---:|---|---|
| 70 | Mach 1 | Published mission timeline |
| 83 | Maximum Q | Published mission timeline |
| 161 | MECO | Published mission timeline |
| 164 | Stage separation | Published mission timeline |
| 172 | Second-stage ignition | Published mission timeline |
| 212 | Nosecone/fairing jettison | Published mission timeline |
| 580 | Second-stage cutoff | Published mission timeline |
| 615 | Dragon separation | Published mission timeline |

The 80 km target is a CRS-4 reference altitude, not a measured altitude for every Falcon 9 variant. For Block 5 and other profiles, the 80 km value is labelled as a simulation default rather than a published Block 5 telemetry point.

## Guidance behaviour

- Booster flip and boostback use a dedicated inverted attitude target.
- Boostback remains inverted until cutoff; the vehicle then reorients upright for entry.
- Entry burn and grid-fin guidance are distinct phases.
- Landing burn is only enabled for a stage whose variant data marks it recoverable.
- Falcon 9 second stage never inherits booster landing guidance.

Sources: [SpaceX Twilight](https://www.spacex.com/launches/twilight), [SpaceX Falcon User's Guide](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf), [Spaceflight Now CRS-4 timeline](https://www.spaceflightnow.com/falcon9/013/launchtimeline.html).
