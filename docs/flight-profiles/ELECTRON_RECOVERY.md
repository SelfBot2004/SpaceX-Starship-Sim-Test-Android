# Electron recovery and Photon mission profiles

## Electron first-stage recovery

The There And Back Again mission profile records the experimental first-stage recovery sequence. It is not a powered landing profile.

| T+ (s) | Event | Runtime action |
|---:|---|---|
| 149 | Stage 1 MECO | Shut down first stage |
| 152 | Stage separation | Record stage separation |
| 156 | Stage 2 ignition | Stage order 1 only |
| 186 | Fairing separation | Record fairing event |
| 276 | First-stage apogee | Recovery coast |
| 446 | Battery hot-swap | Record recovery-system event |
| 449 | Drogue parachute | Deploy drogue |
| 492 | Main parachute | Deploy main chute |
| 615 | Orbit reached | Record upper-stage insertion |
| 623 | Kick Stage separation | Stage separation |
| 1,101 | Helicopter capture | Record aerial recovery event |
| 3,463 | Curie ignition | Stage order 2 only |
| 3,551 | Curie cutoff | Stage order 2 only |
| 3,600 | Payload deployment | Record spacecraft deployment |

The first-stage controller has a coast/parachute descent path. It does not use Falcon-style boostback, entry burn or powered landing. The 78 km altitude is a simulation default derived from an Electron example ascent profile, not a measured altitude from the recovery mission.

## Electron Kick Stage

Kick Stage missions retain the Curie-powered upper-stage sequence and allow multiple orbital deployments. The Kick Stage is a separate module and must not be merged into the Electron second-stage engine count.

## Electron Photon

Photon is treated as a spacecraft bus after separation. Its mission profile includes spacecraft power deployment, attitude/orbit control and customer payload or interplanetary operations; it is not treated as another Electron rocket stage.

Sources: [Rocket Lab Electron Payload User Guide v8](https://rocketlabcorp.com/assets/Rocket-Lab-Electron-Payload-User-Guide-8.0.pdf), [There And Back Again press kit](https://rocketlabcorp.com/assets/Uploads/There-And-Back-Again-Press-Kit2.pdf), [Rocket Lab Photon](https://rocketlabcorp.com/space-systems/satellite-components/).
