import test from "node:test";
import assert from "node:assert/strict";
import worker from "../src/index.js";

class MemoryDB {
  constructor() {
    this.runs = new Map();
    this.digests = new Map();
    this.batches = new Map();
    this.bugs = new Map();
    this.occurrences = new Map();
  }
  prepare(sql) {
    const db = this;
    return {
      args: [],
      bind(...args) { this.args = args; return this; },
      async run() {
        const a = this.args;
        if (sql.includes("INSERT OR IGNORE INTO flight_runs")) {
          if (db.runs.has(a[0])) return { meta: { changes: 0 } };
          db.runs.set(a[0], { run_id: a[0], batch_count: 0, sample_count: 0 });
          return { meta: { changes: 1 } };
        }
        if (sql.includes("INSERT OR IGNORE INTO telemetry_batch_digests")) {
          const key = `${a[0]}:${a[1]}`;
          if (db.digests.has(key)) return { meta: { changes: 0 } };
          db.digests.set(key, a[2]);
          return { meta: { changes: 1 } };
        }
        if (sql.includes("INSERT OR IGNORE INTO telemetry_batches")) {
          const key = `${a[0]}:${a[1]}`;
          if (db.batches.has(key)) return { meta: { changes: 0 } };
          db.batches.set(key, { run_id: a[0], sequence: a[1], sample_count: a[5] });
          return { meta: { changes: 1 } };
        }
        if (sql.includes("UPDATE flight_runs")) {
          const runId = a[0];
          const run = db.runs.get(runId);
          const rows = [...db.batches.values()].filter(row => row.run_id === runId);
          run.batch_count = rows.length;
          run.sample_count = rows.reduce((sum, row) => sum + row.sample_count, 0);
          return { meta: { changes: 1 } };
        }
        if (sql.includes("INSERT INTO bug_reports")) {
          const key = a[0];
          const existing = db.bugs.get(key);
          if (existing) {
            existing.last_seen = a[10];
            existing.occurrence_count += 1;
            if (a[2] === "critical") existing.severity = "critical";
            else if (a[2] === "high" && existing.severity !== "critical") existing.severity = "high";
          } else {
            db.bugs.set(key, {
              fingerprint: a[0], title: a[1], severity: a[2], subsystem: a[3],
              scenario_id: a[4], expected: a[5], actual: a[6], build_sha: a[7],
              reproduction_seed: a[8], first_seen: a[9], last_seen: a[10],
              occurrence_count: 1, status: "new",
            });
          }
          return { meta: { changes: 1 } };
        }
        if (sql.includes("INSERT OR IGNORE INTO bug_occurrences")) {
          if (db.occurrences.has(a[0])) return { meta: { changes: 0 } };
          db.occurrences.set(a[0], { occurrence_id: a[0], fingerprint: a[1] });
          return { meta: { changes: 1 } };
        }
        throw new Error(`Unexpected SQL run: ${sql}`);
      },
      async first() {
        if (sql.includes("SELECT payload_sha256 FROM telemetry_batch_digests")) {
          return { payload_sha256: db.digests.get(`${this.args[0]}:${this.args[1]}`) };
        }
        if (sql.includes("FROM bug_reports WHERE fingerprint")) return db.bugs.get(this.args[0]) || null;
        throw new Error(`Unexpected SQL first: ${sql}`);
      },
      async all() {
        if (sql.includes("FROM bug_reports")) {
          const status = this.args.length > 1 ? this.args[0] : null;
          const rows = [...db.bugs.values()].filter(row => !status || row.status === status);
          return { results: rows.slice(-this.args.at(-1)) };
        }
        if (sql.includes("FROM flight_runs")) return { results: [...db.runs.values()] };
        throw new Error(`Unexpected SQL all: ${sql}`);
      },
    };
  }
}

class MemoryR2 {
  constructor() { this.objects = new Map(); }
  async get(key) {
    const value = this.objects.get(key);
    return value === undefined ? null : { json: async () => JSON.parse(value) };
  }
  async put(key, value) { this.objects.set(key, value); }
}

function env() {
  return { INGEST_TOKEN: "test-secret", DB: new MemoryDB(), FLIGHT_DATA: new MemoryR2() };
}
function request(path, method = "GET", body = undefined, token = "test-secret") {
  const headers = token ? { authorization: `Bearer ${token}` } : {};
  if (body !== undefined) headers["content-type"] = "application/json";
  return new Request(`https://worker.test${path}`, {
    method, headers, body: body === undefined ? undefined : JSON.stringify(body),
  });
}

test("health is public and reports the current API version", async () => {
  const response = await worker.fetch(request("/health", "GET", undefined, null), env());
  assert.equal(response.status, 200);
  assert.equal((await response.json()).version, 2);
});

test("all non-health routes require bearer authentication", async () => {
  const response = await worker.fetch(request("/v1/runs", "GET", undefined, null), env());
  assert.equal(response.status, 401);
});

test("telemetry retries are idempotent and changed payloads conflict", async () => {
  const bindings = env();
  const batch = {
    run_id: "test-run", scenario_id: "nominal-ascent", build_sha: "abc123",
    sequence: 0, samples: [{ sim_time_s: 1, phase: "ASCENT" }],
  };
  const first = await worker.fetch(request("/v1/telemetry/batch", "POST", batch), bindings);
  assert.equal(first.status, 202);
  assert.equal((await first.json()).duplicate, false);
  const retry = await worker.fetch(request("/v1/telemetry/batch", "POST", batch), bindings);
  assert.equal(retry.status, 202);
  assert.equal((await retry.json()).duplicate, true);
  assert.equal(bindings.DB.runs.get("test-run").batch_count, 1);

  const changed = structuredClone(batch);
  changed.samples[0].phase = "MECO";
  const conflict = await worker.fetch(request("/v1/telemetry/batch", "POST", changed), bindings);
  assert.equal(conflict.status, 409);
  assert.equal(bindings.DB.runs.get("test-run").batch_count, 1);
  assert.equal(JSON.parse(bindings.FLIGHT_DATA.objects.values().next().value).samples[0].phase, "ASCENT");
});

test("bug reports aggregate exact matches and retain distinct occurrences", async () => {
  const bindings = env();
  const bug = {
    title: "Unexpected engine shutdown", severity: "high", subsystem: "propulsion",
    scenario_id: "engine-out-test", expected: "Engine remains active",
    actual: "Engine stopped early", build_sha: "abc123",
    reproduction_seed: "seed-42", run_id: "run-1", agent_id: "agent-04",
  };
  const first = await worker.fetch(request("/v1/bugs", "POST", bug), bindings);
  assert.equal(first.status, 202);
  const second = await worker.fetch(request("/v1/bugs", "POST", bug), bindings);
  assert.equal(second.status, 202);
  const result = await second.json();
  assert.equal(result.bug.occurrence_count, 2);
  assert.equal(bindings.DB.occurrences.size, 2);

  const list = await worker.fetch(request("/v1/bugs?status=new"), bindings);
  assert.equal(list.status, 200);
  assert.equal((await list.json()).bugs.length, 1);
});

test("bug ingestion rejects missing fields and unknown severity", async () => {
  const response = await worker.fetch(request("/v1/bugs", "POST", {
    title: "Broken", severity: "catastrophic",
  }), env());
  assert.equal(response.status, 400);
});
