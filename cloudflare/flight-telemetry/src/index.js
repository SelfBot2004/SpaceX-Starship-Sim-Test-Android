const MAX_BODY_BYTES = 256 * 1024;
const MAX_SAMPLES = 1000;
const RUN_ID_RE = /^[a-zA-Z0-9._-]{1,100}$/;
const BUG_SEVERITIES = new Set(["critical", "high", "medium", "low", "info"]);

function json(data, status = 200) {
  return new Response(JSON.stringify(data, null, 2), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });
}

async function authorized(request, env) {
  const expected = env.INGEST_TOKEN;
  const supplied = request.headers.get("authorization") || "";
  if (!expected || !supplied.startsWith("Bearer ")) return false;
  const token = supplied.slice(7);
  const encoder = new TextEncoder();
  const [a, b] = await Promise.all([
    crypto.subtle.digest("SHA-256", encoder.encode(token)),
    crypto.subtle.digest("SHA-256", encoder.encode(expected)),
  ]);
  const x = new Uint8Array(a);
  const y = new Uint8Array(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < x.length; i++) diff |= x[i] ^ y[i];
  return diff === 0;
}

async function sha256(value) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2, "0")).join("");
}

function validSample(sample) {
  return sample && typeof sample === "object" && !Array.isArray(sample)
    && Number.isFinite(sample.sim_time_s)
    && typeof sample.phase === "string";
}

function cleanText(value, max = 2000) {
  return typeof value === "string" ? value.trim().slice(0, max) : "";
}

async function readJson(request) {
  const declaredLength = Number(request.headers.get("content-length") || 0);
  if (declaredLength > MAX_BODY_BYTES) return { error: "Request exceeds 256 KiB limit", status: 413 };
  const raw = await request.text();
  if (new TextEncoder().encode(raw).byteLength > MAX_BODY_BYTES) {
    return { error: "Request exceeds 256 KiB limit", status: 413 };
  }
  try { return { value: JSON.parse(raw) }; }
  catch { return { error: "Invalid JSON", status: 400 }; }
}

async function indexBatch(env, values) {
  const { runId, scenarioId, buildSha, sequence, samples, objectKey, now } = values;
  const insert = await env.DB.prepare(
    "INSERT OR IGNORE INTO telemetry_batches (run_id, sequence, scenario_id, build_sha, object_key, sample_count, received_at) VALUES (?, ?, ?, ?, ?, ?, ?)"
  ).bind(runId, sequence, scenarioId, buildSha, objectKey, samples.length, now).run();

  // Recompute from indexed batches on every retry so interrupted counter updates self-heal.
  await env.DB.prepare(
    "UPDATE flight_runs SET batch_count = (SELECT COUNT(*) FROM telemetry_batches WHERE run_id = ?), sample_count = (SELECT COALESCE(SUM(sample_count), 0) FROM telemetry_batches WHERE run_id = ?), updated_at = ? WHERE run_id = ?"
  ).bind(runId, runId, now, runId).run();
  return insert.meta.changes > 0;
}

async function ingestBatch(request, env) {
  const parsed = await readJson(request);
  if (parsed.error) return json({ error: parsed.error }, parsed.status);
  const batch = parsed.value;
  const runId = String(batch.run_id || "");
  const scenarioId = String(batch.scenario_id || "");
  const buildSha = String(batch.build_sha || "");
  const sequence = Number(batch.sequence);
  const samples = batch.samples;

  if (!RUN_ID_RE.test(runId) || !RUN_ID_RE.test(scenarioId)) {
    return json({ error: "run_id and scenario_id must be 1-100 safe characters" }, 400);
  }
  if (!Array.isArray(samples) || samples.length < 1 || samples.length > MAX_SAMPLES || !samples.every(validSample)) {
    return json({ error: "samples must contain 1-1000 valid telemetry samples" }, 400);
  }
  if (!Number.isInteger(sequence) || sequence < 0) return json({ error: "sequence must be a non-negative integer" }, 400);
  if (buildSha.length > 80) return json({ error: "build_sha is too long" }, 400);

  const objectKey = `runs/${runId}/batches/${String(sequence).padStart(8, "0")}.json`;
  const canonical = JSON.stringify({ run_id: runId, scenario_id: scenarioId, build_sha: buildSha, sequence, samples });
  const payloadHash = await sha256(canonical);
  const now = new Date().toISOString();
  const payload = {
    schema_version: 1, payload_sha256: payloadHash, received_at: now,
    run_id: runId, scenario_id: scenarioId, build_sha: buildSha,
    sequence, sample_count: samples.length, samples,
  };

  // Reserve the run/sequence in D1 before writing R2. The unique key prevents
  // concurrent requests with different payloads from racing to overwrite one object.
  await env.DB.prepare(
    "INSERT OR IGNORE INTO flight_runs (run_id, scenario_id, build_sha, status, batch_count, sample_count, started_at, updated_at) VALUES (?, ?, ?, 'RUNNING', 0, 0, ?, ?)"
  ).bind(runId, scenarioId, buildSha, now, now).run();

  const reservation = await env.DB.prepare(
    "INSERT OR IGNORE INTO telemetry_batch_digests (run_id, sequence, payload_sha256) VALUES (?, ?, ?)"
  ).bind(runId, sequence, payloadHash).run();

  if (reservation.meta.changes === 0) {
    const saved = await env.DB.prepare(
      "SELECT payload_sha256 FROM telemetry_batch_digests WHERE run_id = ? AND sequence = ?"
    ).bind(runId, sequence).first();
    if (!saved || saved.payload_sha256 !== payloadHash) {
      return json({ error: "Sequence conflict: this run/sequence is reserved for different telemetry" }, 409);
    }
  }

  const existing = await env.FLIGHT_DATA.get(objectKey);
  if (existing) {
    let stored;
    try { stored = await existing.json(); }
    catch { return json({ error: "Existing batch object is unreadable; refusing overwrite" }, 409); }
    if (stored.payload_sha256 !== payloadHash) {
      return json({ error: "Sequence conflict: existing R2 object has different telemetry" }, 409);
    }
  } else {
    await env.FLIGHT_DATA.put(objectKey, JSON.stringify(payload), {
      httpMetadata: { contentType: "application/json" },
      customMetadata: { run_id: runId, scenario_id: scenarioId, sequence: String(sequence), payload_sha256: payloadHash },
    });
  }

  const inserted = await indexBatch(env, { runId, scenarioId, buildSha, sequence, samples, objectKey, now });
  return json({
    accepted: true,
    duplicate: reservation.meta.changes === 0 && !inserted,
    run_id: runId,
    sequence,
    sample_count: samples.length,
    object_key: objectKey,
  }, 202);
}

async function ingestBug(request, env) {
  const parsed = await readJson(request);
  if (parsed.error) return json({ error: parsed.error }, parsed.status);
  const bug = parsed.value;
  const title = cleanText(bug.title, 180);
  const severity = cleanText(bug.severity, 16).toLowerCase();
  const scenarioId = cleanText(bug.scenario_id, 100);
  const expected = cleanText(bug.expected, 2000);
  const actual = cleanText(bug.actual, 2000);
  const subsystem = cleanText(bug.subsystem || "general", 80);
  const buildSha = cleanText(bug.build_sha, 80);
  const seed = cleanText(String(bug.reproduction_seed ?? ""), 120);
  const runId = cleanText(String(bug.run_id ?? ""), 100);
  const agentId = cleanText(String(bug.agent_id ?? ""), 100);
  const evidenceKey = cleanText(String(bug.evidence_key ?? ""), 300);

  if (!title || !scenarioId || !expected || !actual || !BUG_SEVERITIES.has(severity)) {
    return json({ error: "title, scenario_id, expected, actual and a valid severity are required" }, 400);
  }
  if (!RUN_ID_RE.test(scenarioId) || (runId && !RUN_ID_RE.test(runId)) || (agentId && !RUN_ID_RE.test(agentId))) {
    return json({ error: "scenario_id, run_id and agent_id must use safe identifier characters" }, 400);
  }

  const fingerprintInput = [scenarioId.toLowerCase(), subsystem.toLowerCase(), title.toLowerCase(), expected.toLowerCase(), actual.toLowerCase()].join("|");
  const fingerprint = await sha256(fingerprintInput);
  const now = new Date().toISOString();
  const occurrenceId = await sha256([fingerprint, runId, agentId, seed, now, crypto.randomUUID()].join("|"));

  await env.DB.prepare(
    "INSERT INTO bug_reports (fingerprint, title, severity, subsystem, scenario_id, expected, actual, build_sha, reproduction_seed, first_seen, last_seen, occurrence_count) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1) ON CONFLICT(fingerprint) DO UPDATE SET last_seen = excluded.last_seen, occurrence_count = bug_reports.occurrence_count + 1, severity = CASE WHEN excluded.severity = 'critical' THEN 'critical' WHEN excluded.severity = 'high' AND bug_reports.severity NOT IN ('critical') THEN 'high' ELSE bug_reports.severity END"
  ).bind(fingerprint, title, severity, subsystem, scenarioId, expected, actual, buildSha, seed, now, now).run();

  await env.DB.prepare(
    "INSERT OR IGNORE INTO bug_occurrences (occurrence_id, fingerprint, run_id, agent_id, reproduction_seed, evidence_key, observed_at) VALUES (?, ?, ?, ?, ?, ?, ?)"
  ).bind(occurrenceId, fingerprint, runId, agentId, seed, evidenceKey, now).run();

  const row = await env.DB.prepare(
    "SELECT fingerprint, title, severity, status, subsystem, scenario_id, expected, actual, build_sha, reproduction_seed, first_seen, last_seen, occurrence_count FROM bug_reports WHERE fingerprint = ?"
  ).bind(fingerprint).first();
  return json({ accepted: true, bug: row }, 202);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/health") {
      return json({ ok: true, service: "starship-flight-telemetry", version: 2 });
    }
    if (!(await authorized(request, env))) return json({ error: "Unauthorized" }, 401);

    if (request.method === "POST" && url.pathname === "/v1/telemetry/batch") return ingestBatch(request, env);
    if (request.method === "POST" && url.pathname === "/v1/bugs") return ingestBug(request, env);

    if (request.method === "GET" && url.pathname === "/v1/runs") {
      const limit = Math.min(Math.max(Number(url.searchParams.get("limit") || 50), 1), 100);
      const result = await env.DB.prepare(
        "SELECT run_id, scenario_id, build_sha, status, batch_count, sample_count, started_at, updated_at FROM flight_runs ORDER BY updated_at DESC LIMIT ?"
      ).bind(limit).all();
      return json({ runs: result.results || [] });
    }
    if (request.method === "GET" && url.pathname === "/v1/bugs") {
      const limit = Math.min(Math.max(Number(url.searchParams.get("limit") || 50), 1), 100);
      const status = cleanText(url.searchParams.get("status") || "", 32);
      const result = status
        ? await env.DB.prepare("SELECT fingerprint, title, severity, status, subsystem, scenario_id, first_seen, last_seen, occurrence_count FROM bug_reports WHERE status = ? ORDER BY last_seen DESC LIMIT ?").bind(status, limit).all()
        : await env.DB.prepare("SELECT fingerprint, title, severity, status, subsystem, scenario_id, first_seen, last_seen, occurrence_count FROM bug_reports ORDER BY last_seen DESC LIMIT ?").bind(limit).all();
      return json({ bugs: result.results || [] });
    }
    const match = url.pathname.match(/^\/v1\/runs\/([a-zA-Z0-9._-]{1,100})\/batches$/);
    if (request.method === "GET" && match) {
      const result = await env.DB.prepare(
        "SELECT sequence, scenario_id, build_sha, object_key, sample_count, received_at FROM telemetry_batches WHERE run_id = ? ORDER BY sequence ASC"
      ).bind(match[1]).all();
      return json({ run_id: match[1], batches: result.results || [] });
    }
    return json({ error: "Not found" }, 404);
  },
};
