# Flight Test Farm — Cloudflare telemetry setup

Status: **Resources provisioned; schema application, secret setup and deployment still pending**  
Repository branch: `feature/flight-test-farm-cloudflare`

This service is the optional remote sink for automated Godot flight-test telemetry and bug reports. GitHub Actions remains the test runner and must retain a local artifact copy so a Cloudflare outage or quota limit never loses test results.

## Architecture

- **GitHub Actions:** runs headless Godot scenarios and uploads a local telemetry artifact.
- **Cloudflare Worker:** authenticated HTTPS ingestion API.
- **R2 bucket `appdebugtest`:** stores full JSON telemetry batches and future evidence files.
- **D1 database `debugtest`:** stores compact run/batch indexes, bug reports, occurrences and improvement/regression metadata.
- **Future dashboard:** reads run summaries and selected telemetry; it is not implemented yet.

R2 stores high-volume sample data. D1 stores searchable indexes and summaries; do not insert every physics tick as a separate D1 row.

## API

- `GET /health`: public health check.
- `POST /v1/telemetry/batch`: authenticated telemetry ingestion; maximum 256 KiB and 1,000 samples.
- `GET /v1/runs`: authenticated recent run index.
- `GET /v1/runs/{run_id}/batches`: authenticated batch index.
- `POST /v1/bugs`: authenticated bug report ingestion with deterministic fingerprinting and occurrence aggregation.
- `GET /v1/bugs`: authenticated bug list, optionally filtered with `?status=new`.

Batch sequence numbers are immutable by content: a retry with identical content is accepted as a duplicate; a different payload using the same run/sequence is rejected with HTTP 409. A unique D1 digest reservation is acquired before the R2 write, preventing concurrent requests with different payloads from racing to overwrite the same object. The object key is deterministic. The receiver validates input size, identifiers, sample shape and severity. Bug fingerprints group identical scenario/subsystem/expected/actual reports; occurrences retain run, agent, seed and evidence references.

## Provisioned account resources

The following identifiers are configuration, not secrets:
- R2 bucket: `appdebugtest`
- D1 database: `debugtest`
- D1 database ID: `5f5216b5-a800-4c2d-9da8-3412aa2e74f8`

The Worker uses an internal R2 binding. S3 access keys and public bucket access are not required. Keep the bucket private.

## Apply the database schema

From the repository root in GitHub Codespaces or another browser-based terminal:

```bash
npx wrangler@latest d1 execute debugtest --remote --file=cloudflare/flight-telemetry/schema.sql
```

The schema uses `CREATE TABLE IF NOT EXISTS` and can be re-applied safely.

## Configure and deploy the Worker

First authenticate Wrangler:

```bash
npx wrangler@latest login
```

Create a unique random secret of at least 32 bytes and configure it at the CLI prompt:

```bash
cd cloudflare/flight-telemetry
npx wrangler@latest secret put INGEST_TOKEN
npx wrangler@latest deploy
```

Never paste the token into chat, commits, issues, screenshots or logs. Do not create or publish an R2 S3 key for this Worker.

Verify the health route at the deployed `workers.dev` URL plus `/health`; it should return service version 2. Then send the sample batch twice: the first request should be accepted, the second should return `duplicate: true`. Reusing that run/sequence with modified samples must return HTTP 409. Test `POST /v1/bugs` and `GET /v1/bugs` with the same bearer token.

## GitHub Actions secrets

After deployment, add these as repository **Actions secrets**:
- `STARSHIP_TELEMETRY_URL`: Worker base URL, without a trailing slash.
- `STARSHIP_TELEMETRY_TOKEN`: the same secret configured as `INGEST_TOKEN`.

The uploader integration is a separate step. It must upload local artifacts first and treat Cloudflare forwarding as optional/fail-soft.

## Cost, security and limitations

- Keep the Cloudflare account on the Free plan unless the account owner explicitly approves a paid change.
- Monitor Workers, R2 and D1 usage; allowances and limits can change.
- Do not send personal data, device identifiers or secrets in telemetry.
- All non-health routes currently use the same bearer token. This is acceptable for private testing only; add a separate read-only credential before exposing a dashboard.
- Bug reports are grouped by a deterministic fingerprint, not semantic AI diagnosis. Human triage remains required.
- Improvement and regression tables are an index foundation only. No automatic code modification, issue creation, patch generation or self-approval is enabled.
- R2 and D1 are not a distributed transaction. A failed database write after a successful R2 put can leave an orphaned object; retries are safe and reconciliation tooling remains future work.
