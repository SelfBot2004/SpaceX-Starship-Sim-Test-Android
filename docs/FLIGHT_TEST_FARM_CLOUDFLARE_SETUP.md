# Flight Test Farm — Cloudflare telemetry setup

Status: **CLOUDFLARE RESOURCES PROVISIONED — schema application, secret setup and deployment still pending**  
Repository branch: `feature/flight-test-farm-cloudflare`

This service is the optional remote sink for automated Godot flight-test telemetry. GitHub Actions remains the test runner and must retain a local artifact copy so a Cloudflare outage or quota limit never loses a test batch.

## Architecture

- **GitHub Actions:** runs headless Godot scenarios and uploads a local telemetry artifact.
- **Cloudflare Worker:** authenticated HTTPS ingestion API.
- **R2:** stores full JSON telemetry batches as objects.
- **D1:** stores compact run and batch indexes for dashboard queries.
- **Future dashboard:** reads run summaries and selected telemetry; not included in this first scaffold.

R2 is deliberately used for the high-volume sample data. D1 is only the searchable index. Do not insert every physics tick as a separate D1 row.

## What is in this repository

- `cloudflare/flight-telemetry/src/index.js`: Worker API.
- `cloudflare/flight-telemetry/wrangler.toml`: deployment bindings.
- `cloudflare/flight-telemetry/schema.sql`: D1 tables and indexes.
- `cloudflare/flight-telemetry/sample-batch.json`: example request.
- `.dev.vars.example`: local secret template; copy to `.dev.vars` locally and never commit the real file.

The API currently supports:
- `GET /health`: public health check.
- `POST /v1/telemetry/batch`: authenticated batch ingestion.
- `GET /v1/runs`: authenticated recent run index.
- `GET /v1/runs/{run_id}/batches`: authenticated batch index.

Each batch is limited to 256 KiB and 1,000 samples. Use batches (for example, 1–5 simulated seconds of samples depending on sample rate), not one HTTP request per physics frame. Each run/sequence pair has a deterministic R2 object key and D1 uniqueness key, making retries idempotent.

## Account setup — do this in Cloudflare

Use the official dashboard: https://dash.cloudflare.com/

1. Sign in or create a Cloudflare account.
2. Open **Workers & Pages** and confirm that Workers are available on the account.
3. Open **R2 Object Storage** and enable it if prompted. If Cloudflare requests billing details to activate R2, review the displayed terms before proceeding; do not upgrade to a paid plan for this setup.
4. The existing R2 bucket is `appdebugtest` and the existing D1 database is `debugtest`; these are configured in `wrangler.toml`.
5. Keep the account on the Free plan. Do not add a paid Workers plan or paid add-ons for this initial setup.

Cloudflare free allowances and limits can change. Check the current official pages before enabling services:
- Workers limits: https://developers.cloudflare.com/workers/platform/limits/
- R2 pricing and free tier: https://developers.cloudflare.com/r2/pricing/
- Workers storage product selection: https://developers.cloudflare.com/workers/platform/storage-options/

## Deploy from a computer or a browser-based terminal

The user currently works from an Android phone. The Cloudflare dashboard can be opened on mobile, but initial deployment is easiest from GitHub Codespaces (if available for this repository/account) or another browser-based terminal. No PC is required if Codespaces is available.

### 1. Create the R2 bucket

In the terminal, from the repository root:

```bash
(Already created) R2 bucket: `appdebugtest`. Do not create another bucket.
```

### 2. Create the D1 database

```bash
(Already created) D1 database: `debugtest`. Do not create another database. Its ID is already configured in `wrangler.toml`.
```

Cloudflare prints a database UUID. Copy that UUID into `cloudflare/flight-telemetry/wrangler.toml`, replacing `REPLACE_WITH_D1_DATABASE_ID`. The UUID is an identifier, not a secret.

### 3. Apply the schema

```bash
npx wrangler@latest d1 execute debugtest --remote --file=cloudflare/flight-telemetry/schema.sql
```

### 4. Create a strong ingestion secret

Generate a unique random secret (at least 32 random bytes). Do not reuse your Cloudflare password, GitHub password, or any other account password.

```bash
npx wrangler@latest secret put INGEST_TOKEN
```

Paste the generated secret when prompted. It is never stored in this repository.

### 5. Deploy the Worker

```bash
cd cloudflare/flight-telemetry
npx wrangler@latest deploy
```

Wrangler prints a URL similar to:

```text
https://starship-flight-telemetry.<your-account-subdomain>.workers.dev
```

Save that URL. It is not a password, but it should be treated as deployment configuration.

### 6. Verify health

Open the Worker URL with `/health` appended. Expected response:

```json
{"ok":true,"service":"starship-flight-telemetry","version":1}
```

The health route does not prove database or R2 writes work; run the authenticated test below as well.

### 7. Send a test batch

From a terminal where the secret is available as `INGEST_TOKEN`:

```bash
curl -X POST "$WORKER_URL/v1/telemetry/batch" \
  -H "Authorization: Bearer $INGEST_TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary @cloudflare/flight-telemetry/sample-batch.json
```

Expected: HTTP 202 and `"accepted": true`. Then query:

```bash
curl "$WORKER_URL/v1/runs" -H "Authorization: Bearer $INGEST_TOKEN"
```

Never paste the secret into chat, a GitHub issue, a commit, or a screenshot.

## GitHub Actions connection — after deployment

In the GitHub repository:
1. Open **Settings → Secrets and variables → Actions → New repository secret**.
2. Add `STARSHIP_TELEMETRY_URL` with the Worker base URL.
3. Add `STARSHIP_TELEMETRY_TOKEN` with the same value used for the Worker `INGEST_TOKEN`.
4. Keep both as **Secrets**, not ordinary variables.

The Actions workflow integration is a separate next step. It must:
- upload the full local telemetry dataset as a GitHub Actions artifact on every test batch;
- send remote batches only when both secrets are present;
- continue and preserve the artifact if Cloudflare returns an error;
- never print credentials in logs;
- use bounded batches, retries and backoff.

## Free-tier and cost guardrails

The initial design is intentionally conservative:
- R2 holds compressed or compact JSON batches, not every sample as a separate object.
- D1 stores one row per batch plus one row per flight run.
- The Worker rejects oversized batches.
- GitHub artifacts remain the fallback copy.

Cloudflare currently documents a Workers Free request limit of 100,000 requests/day and an R2 free allowance of 10 GB-month storage, 1 million Class A operations and 10 million Class B operations/month. These are account-level allowances and can change. D1 also has enforced daily row read/write limits on the Free plan. See the official pricing/limits links above and monitor the dashboard usage pages. Do not assume this service is unlimited or guaranteed to remain free.

## Security and data handling

- Keep `INGEST_TOKEN` and `STARSHIP_TELEMETRY_TOKEN` private.
- Do not commit `.dev.vars`, access tokens, API keys or account credentials.
- Rotate the Worker secret and GitHub secret together if it is exposed.
- Do not send personal data or device identifiers in flight telemetry.
- The API currently authenticates all non-health endpoints with the same bearer token. A separate read-only dashboard credential and access control should be added before publishing a public dashboard.

## Not implemented yet

This scaffold is not yet connected to Godot or GitHub Actions. It does not yet run 40–80 flights, generate telemetry, build a dashboard, or report gameplay scores. Those are the next engineering stages:
1. Add a deterministic headless flight-test harness that instantiates the real Godot scene and runs named scenarios.
2. Export time-series samples and a per-flight summary to JSONL/CSV.
3. Add a GitHub Actions matrix for 40–80 scenarios, with bounded parallelism.
4. Upload artifacts first; optionally forward batches to Cloudflare.
5. Add playability metrics, regression thresholds and a dashboard.
6. Test the entire pipeline before marking any roadmap item implemented or device-tested.
