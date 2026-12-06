import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const worker = await readFile("cloudflare/flight-telemetry/src/index.js", "utf8");
const schema = await readFile("cloudflare/flight-telemetry/schema.sql", "utf8");
const sample = JSON.parse(await readFile("cloudflare/flight-telemetry/sample-batch.json", "utf8"));
const config = await readFile("cloudflare/flight-telemetry/wrangler.toml", "utf8");

for (const route of [
  'url.pathname === "/health"',
  'url.pathname === "/v1/telemetry/batch"',
  'url.pathname === "/v1/bugs"',
  'url.pathname === "/v1/runs"',
]) assert.ok(worker.includes(route), `Missing Worker route: ${route}`);

for (const table of [
  "flight_runs", "telemetry_batches", "telemetry_batch_digests",
  "test_agents", "bug_reports", "bug_occurrences",
  "improvement_runs", "regression_results",
]) assert.ok(schema.includes(`CREATE TABLE IF NOT EXISTS ${table}`), `Missing D1 table: ${table}`);

assert.ok(worker.includes("payload_sha256"), "Batch digest protection is missing");
assert.ok(worker.includes("Sequence conflict"), "Changed-payload sequence conflict is not rejected");
assert.ok(worker.includes("indexBatch"), "Retry index repair path is missing");
assert.ok(worker.includes("INSERT OR IGNORE INTO telemetry_batch_digests"), "Atomic sequence reservation is missing");
assert.ok(worker.indexOf("INSERT OR IGNORE INTO telemetry_batch_digests") < worker.indexOf("env.FLIGHT_DATA.put"), "Sequence must be reserved before R2 write");
assert.ok(worker.includes("occurrence_count = bug_reports.occurrence_count + 1"), "Bug occurrence aggregation is missing");
assert.ok(worker.includes("INGEST_TOKEN"), "Worker authentication secret is missing");
assert.ok(config.includes('bucket_name = "appdebugtest"'), "Configured R2 bucket does not match provisioned bucket");
assert.ok(config.includes('database_name = "debugtest"'), "Configured D1 database does not match provisioned database");
assert.ok(Number.isInteger(sample.sequence) && sample.sequence >= 0, "Sample sequence must be a non-negative integer");
assert.ok(Array.isArray(sample.samples) && sample.samples.length > 0, "Sample batch must contain telemetry");
assert.ok(sample.samples.every(s => Number.isFinite(s.sim_time_s) && typeof s.phase === "string"), "Sample telemetry shape is invalid");

console.log("Flight telemetry contract checks passed.");
