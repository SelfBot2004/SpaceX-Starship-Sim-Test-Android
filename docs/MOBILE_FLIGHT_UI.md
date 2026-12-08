# Asterion mobile flight console

## Interaction model

The normal flight screen is portrait-first and designed around two-thumb operation.

- Left thumb: virtual two-axis joystick. Vertical movement commands pitch; horizontal movement sends the existing axial-roll command.
- Right thumb: hold the large minus/plus throttle buttons to reduce or increase throttle. The readout shows the commanded percentage.
- Context action: a large phase-aware button handles ignition, stage separation, ship-entry guidance and a ship tower-catch attempt when the corresponding phase is reached.
- Utility row: pause/resume, guidance toggle, time-warp cycle and the advanced panel.
- Advanced panel: rocket, launchpad and mission-profile selection; hot staging; manual separation; flight plans; entry/recovery/catch controls; tower selection; engine-out test; save/load/reset; QA scenarios; fine gimbal and roll controls.

The simulation remains fixed-step at 60 Hz. The touch UI writes into the existing throttle/pitch/roll command values, preserving the existing simulation and telemetry pathways. The joystick springs back to centre when the active touch ends. Throttle changes at a controlled rate while a plus/minus control is held.

## Screen composition

- The flight renderer remains full-screen behind the interface.
- The compact telemetry panel sits at the top.
- The main contextual action and thumb controls occupy a fixed bottom dock; there is no scrolling during flight.
- Advanced controls are hidden by default and open in a separate scrollable overlay above the dock.
- Touch targets are sized for phone use, and the dock leaves additional bottom clearance for Android navigation.
- Top and bottom margins reserve space for status/cutout and navigation areas. Physical-device validation is still required for the Galaxy A15's exact gesture and three-button navigation insets.

## Known limitations and acceptance gates

- The current flight model is planar 2D. The joystick's horizontal axis therefore maps to the existing axial-roll command; it does not provide lateral 3D steering.
- The renderer's current camera framing is unchanged. The interface keeps the main vehicle view unobstructed by controls, but dynamic full-vehicle camera framing and dedicated cinematic camera modes remain separate work.
- Touch layout and signal wiring have a headless smoke test. This is not a substitute for touch testing on the Samsung Galaxy A15 5G.
- Validate both Android gesture navigation and three-button navigation, camera cutout/safe areas, one-handed accidental touches, multi-touch joystick plus throttle, thumb reach, text legibility, and frame pacing on the physical device before marking device acceptance complete.
