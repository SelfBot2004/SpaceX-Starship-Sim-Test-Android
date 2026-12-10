# Android application structure

This directory contains application bootstrap, diagnostics and future app-level services. Simulation logic belongs in separate domain modules; UI nodes must not become the source of truth for flight state.

- `bootstrap.gd`: startup wiring and app lifecycle entry point.
- `diagnostics/`: local-first structured logs and diagnostic export.
- `services/`: reserved for settings, persistence and platform adapters.
- `ui/`: reserved for screens and reusable UI components.
