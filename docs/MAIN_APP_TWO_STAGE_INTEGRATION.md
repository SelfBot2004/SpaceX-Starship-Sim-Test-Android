# Main application: two-stage Super Heavy integration

Status: IN DEVELOPMENT. This is a playable integration milestone, not a release certification.

## Runtime assembly

The default V3 Ship profile now creates the Super Heavy V3 vehicle at the active facility launch origin and places the Ship above it. A `TwoStageStackController` joins both rigid bodies. The main scene waits for the booster to enter the physics tree, commits its configured mass, and then creates the interstage joint; the order is intentional to avoid stale physics-server mass or joint frames.

V1/V2 Ship profiles remain single-stage. Switching facilities or resetting a V3 flight rebuilds the booster and stack at that facility's own launch origin. World saves now persist Ship state, Super Heavy state, and stack/separation state separately.

## Launch and hot-stage interaction

1. Select the V3 Ship profile and launch facility.
2. Launch starts Super Heavy ascent. Ship engines remain shut down while the attached stack is accelerated by the booster.
3. During booster ascent, the throttle and control-mode inputs are routed to Super Heavy.
4. The HUD exposes **ARM HOT STAGE** during ascent. This moves the booster into STAGING, arms the ring and starts the Ship's six engines at the nominal 65% ignition command.
5. Once Ship ignition is measured and the ring exposure model reports separation readiness, the HUD enables **SEPARATE STAGES**.
6. Separation applies the configured equal-and-opposite impulse. The Ship returns to its flight autopilot; the booster transitions to boostback autopilot with the selected launch site as its recovery target.

Master cutoff shuts down both stages. Flight reset rebuilds a clean V3 stack.

## Hot-stage exposure model limits

The main-scene V3 integration uses measured Ship engine thrust and Ship dynamic pressure. Heat flux is estimated using a 150 kW/m² nominal floor and a thrust-scaled proxy; axial load uses a 3.5 MN nominal floor and a 25% thrust-transfer assumption. These are explicit gameplay/engineering proxies, not plume CFD, calibrated thermal analysis, or a validated structural load path. The ring still enforces its thermal and structural failure latches. Calibration and full-envelope fault injection remain open QA work.

## QA and release gates

- Automated Godot scene and powered-flight smoke tests cover runtime assembly, booster ascent, Ship ignition, ring readiness, stage separation and independent World persistence.
- The specialist QA council continues to report missing coverage as PARTIAL_PASS rather than treating these integration tests as complete proof.
- Physical Android performance, thermal behaviour, touch controls and lifecycle testing still require a real handset report.
- Keep PR #22 open and unmerged until automated and device-test gates are satisfied.
