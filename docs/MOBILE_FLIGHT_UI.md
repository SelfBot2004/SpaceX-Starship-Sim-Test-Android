# Asterion mobile flight console

## Interaction model

The normal flight screen is portrait-first and designed around two-thumb operation.

- Left thumb: virtual two-axis joystick. Vertical movement commands pitch; horizontal movement sends the existing axial-roll command.
- Right thumb: hold the large minus/plus throttle buttons to reduce or increase throttle. The readout shows the manual throttle percentage, or the current guided throttle with an `AUTO` suffix.
- Context action: a large phase-aware button handles ignition, altitude-gated stage separation, booster-return start, ship-entry guidance, explicit deorbit/landing-burn ignition and a ship tower-catch attempt near the selected tower's catch height.
- Utility row: pause/resume, guidance toggle, time-warp cycle, AUTO/CLOSE/WIDE camera framing and the advanced panel.
- Advanced panel: current content-pack rocket, Starbase pad and mission-profile selection; hot staging; manual separation; flight plans; entry/recovery/catch controls; tower selection; engine-out test; save/load/reset; QA scenarios; fine gimbal and roll controls. The separate 15-location research catalogue is not yet connected to this selector.

The simulation runs at a 60 Hz fixed step. Per-render catch-up is capped at 20 simulation steps, with excess backlog discarded to prevent a low-frame-rate catch-up spiral on mobile. The touch UI writes into the existing throttle/pitch/roll command values, preserving the existing simulation and telemetry pathways. The joystick springs back to centre when the active touch ends. Throttle changes at a controlled rate while a plus/minus control is held. Engine ignition is a separate explicit action: throttle input alone cannot silently ignite an unlit stage. A normal stage handoff resets the throttle command before the unignited upper stage is operated; a hot-staged upper stage retains its pre-ignition state and starts at its own throttle value rather than inheriting the booster slider position. When manual pitch/roll input or the guidance toggle takes control away from automation, the current guided throttle is transferred to the manual control so thrust does not jump. Simultaneous right-thumb throttle input takes precedence over that transfer.

## Screen composition

- The flight renderer remains full-screen behind the interface.
- The compact telemetry panel sits at the top.
- The main contextual action and thumb controls occupy a fixed bottom dock; there is no scrolling during flight.
- Advanced controls are hidden by default and open in a separate scrollable overlay above the dock.
- Touch targets are sized for phone use. The dock reserves a minimum height for its controls and leaves additional bottom clearance for Android navigation.
- Fixed top and bottom margins provide conservative cutout/navigation clearance, but the app does not yet read Android's dynamic safe-area insets. Physical-device validation is still required for the Galaxy A15's gesture and three-button navigation modes.

## Known limitations and acceptance gates

- The current flight model is planar 2D. The joystick's vertical axis commands pitch; its horizontal axis commands visual axial roll, not lateral steering. The on-screen label should make this distinction clear.
- The renderer centres the selected Starbase pad's launch mount and keeps the primary HUD above the bottom controls. AUTO scales with altitude, CLOSE keeps the active vehicle prominent, and WIDE reduces vehicle scale and the displayed separation between the ship and detached booster. These are presentation framing presets, not a full world-space tracking camera or a cinematic camera suite.
- Touch layout, action-button sizing, joystick/throttle target dimensions, camera-mode switching and signal wiring have a headless smoke test, with additional staging, entry-burn, catch and simulation-state regressions wired into CI. This is not a substitute for touch testing on the Samsung Galaxy A15 5G.
- Validate both Android gesture navigation and three-button navigation, camera cutout/safe areas, one-handed accidental touches, multi-touch joystick plus throttle, thumb reach, text legibility, and frame pacing on the physical device before marking device acceptance complete.
