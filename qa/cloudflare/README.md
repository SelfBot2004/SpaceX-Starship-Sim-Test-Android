# Optional Cloudflare QA reporting

Target resources already identified in the project context:
- D1 database: `debugtest`
- R2 bucket: `appdebugtest`

This folder defines a proposed D1 schema and API contract. It does **not** deploy a Worker, apply a migration, or prove that the resources are currently accessible. The QA system must remain local-first and fully usable offline.

## Proposed data flow
1. Godot scenario runner writes the run summary, JSONL event journal and telemetry locally.
2. A validator checks schema, required identifiers, build SHA, simulation-model version and seed.
3. An explicit upload action sends a run summary and sequenced telemetry batches.
4. Worker validates a bearer token, reserves idempotency keys, stores raw batch objects in R2 and indexes metadata in D1.
5. Dashboard/report reads D1 aggregates and retrieves R2 evidence when needed.

## D1
Review and apply `schema.sql` to the existing `debugtest` database only when the Worker integration is ready. It includes runs, telemetry batch pointers, bugs, bug occurrences, specialist reviews, improvement proposals and regression results.

## R2
Use immutable keys such as `runs/{run_id}/telemetry/{sequence_no}-{payload_sha256}.json.gz`. D1 stores the object key and checksum. Do not overwrite a different payload under an existing run/sequence key.

## API contract
See `api-contract.json`. Required behaviours include authenticated health checks, idempotent run creation, sequence retry protection, stable bug fingerprints, review evidence and regression comparisons.

## Safety and integrity
- No credentials in Git.
- No automatic upload of private logs.
- Network failure never loses local QA evidence.
- No autonomous code edits or merges from QA findings.
- A proposed improvement must be reviewed and explicitly approved before implementation.
- Live deployment remains unverified until health, D1 write/read, R2 write/read, auth failure and duplicate/conflict tests pass.
