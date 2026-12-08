# Android application structure

This directory contains the Android-first application bootstrap, diagnostics, flight rendering and touch UI. Simulation logic belongs in separate domain modules; UI nodes must not become the source of truth for flight state.

- `bootstrap.gd`: shared application lifecycle, simulation stepping, telemetry and existing engineering actions.
- `mobile_flight_console.gd`: portrait two-thumb gameplay interface and advanced-controls overlay.
- `mobile_joystick.gd`: left-thumb pitch/axial-roll joystick.
- `flight_view.gd` and `vehicle_sprite_layer.gd`: 2D flight presentation and vehicle sprite layers.
- `diagnostics/`: local-first structured logs and diagnostic export.
- `services/`: reserved for future settings, persistence and platform adapters.

The mobile console currently replaces the original scrolling console at startup. A separate loading screen and main menu are not implemented yet.
