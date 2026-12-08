# Asterion mobile flight console

## Interaction model

The normal flight screen is portrait-first and designed around two-thumb operation.

- Left thumb: virtual two-axis joystick. Vertical movement commands pitch; horizontal movement sends the existing axial-roll command.
- Right thumb: hold the large minus/plus throttle buttons to reduce or increase throttle. The readout shows the commanded percentage.
- Context action: a large phase-aware button handles ignition, altitude-gated stage separation, booster-return start, ship-entry guidance and a ship tower-catch attempt near the selected tower's catch height.
- Utility row: pause/resume, guidance toggle, time-warp cycle and the advanced panel.
- Advanced panel: rocket, launchpad and mission-profile selection; hot staging; manual separation; flight plans; entry/recovery/catch controls; tower selection; engine-out test; save/load/reset; QA scenarios; fine gimbal and roll controls.

The simulation remains fixed-step at 60 Hz. The touch UI writes into the existing throttle/pitch/roll command values, preserving the existing simulation and telemetry pathways. The joystick springs back to centre when the active touch ends. Throttle changes at a controlled rate while a plus/minus control is held. Engine ignition is a separate explicit action: throttle input alone cannot silently ignite an unlit stage. A normal stage handoff resets the throttle command before the unignited upper stage is operated; a hot-staged upper stage retains its pre-ignition state.

## Screen composition

- The flight renderer remains full-screen behind the interface.
- The compact telemetry panel sits at the top.
- The main contextual action and thumb controls occupy a fixed bottom dock; there is no scrolling during flight.
- Advanced controls are hidden by default and open in a separate scrollable overlay above the dock.
- Touch targets are sized for phone use. The dock reserves a minimum height for its controls and leaves additional bottom clearance for Android navigation.
- Top and bottom margins reserve space for status/cutout and navigation areas. Physical-device validation is still required for the Galaxy A15's exact gesture and three-button navigation insets.

## Known limitations and acceptance gates

- The current flight model is planar 2D. The joystick's vertical axis commands pitch; its horizontal axis commands visual axial roll, not lateral steering. The on-screen label should make this distinction clear.
- The renderer's current camera framing is unchanged. The interface keeps the main vehicle view unobstructed by controls, but dynamic full-vehicle camera framing and dedicated cinematic camera modes remain unfinished.
- Touch layout and signal wiring have a headless smoke test, with additional simulation regression tests wired into the focused workflow. This is not a substitute for touch testing on the Samsung Galaxy A15 5G.
- Validate both Android gesture navigation and three-button navigation, camera cutout/safe areas, one-handed accidental touches, multi-touch joystick plus throttle, thumb reach, text legibility, and frame pacing on the physical device before marking device acceptance complete.
