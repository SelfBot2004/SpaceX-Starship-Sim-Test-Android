const MAX_BODY_BYTES = 256 * 1024;
const MAX_SAMPLES = 1000;
const RUN_ID_RE = /^[a-zA-Z0-9._-]{1,100}$/;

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
  for (let i = 0; i < Math.min(x.length, y.length); i++) diff |= x[i] ^ y[i];
  return diff === 0;
}

function validSample(sample) {
  return sample && typeof sample === "object" && !Array.isArray(sample)
    && Number.isFinite(sample.sim_time_s)
    && typeof sample.phase === "string";
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/health") {
      return json({ ok: true, service: "starship-flight-telemetry", version: 1 });
    }

    if (!(await authorized(request, env))) return json({ error: "Unauthorized" }, 401);

    if (request.method === "POST" && url.pathname === "/v1/telemetry/batch") {
      const declaredLength = Number(request.headers.get("content-length") || 0);
      if (declaredLength > MAX_BODY_BYTES) return json({ error: "Batch exceeds 256 KiB limit" }, 413);
      const raw = await request.text();
      if (new TextEncoder().encode(raw).byteLength > MAX_BODY_BYTES) {
        return json({ error: "Batch exceeds 256 KiB limit" }, 413);
      }

      let batch;
      try { batch = JSON.parse(raw); } catch { return json({ error: "Invalid JSON" }, 400); }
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

      const now = new Date().toISOString();
      const objectKey = `runs/${runId}/batches/${String(sequence).padStart(8, "0")}.json`;
      const payload = {
        schema_version: 1,
        received_at: now,
        run_id: runId,
        scenario_id: scenarioId,
        build_sha: buildSha,
        sequence,
        sample_count: samples.length,
        samples,
      };

      // Deterministic object keys make retries safe: a repeated sequence overwrites the same batch.
      await env.FLIGHT_DATA.put(objectKey, JSON.stringify(payload), {
        httpMetadata: { contentType: "application/json" },
        customMetadata: { run_id: runId, scenario_id: scenarioId, sequence: String(sequence) },
      });

      // Create the parent run row before the batch row (foreign-key order).
      await env.DB.prepare(
        "INSERT OR IGNORE INTO flight_runs (run_id, scenario_id, build_sha, status, batch_count, sample_count, started_at, updated_at) VALUES (?, ?, ?, 'RUNNING', 0, 0, ?, ?)"
      ).bind(runId, scenarioId, buildSha, now, now).run();

      const insert = await env.DB.prepare(
        "INSERT OR IGNORE INTO telemetry_batches (run_id, sequence, scenario_id, build_sha, object_key, sample_count, received_at) VALUES (?, ?, ?, ?, ?, ?, ?)"
      ).bind(runId, sequence, scenarioId, buildSha, objectKey, samples.length, now).run();

      if (insert.meta.changes > 0) {
        await env.DB.prepare(
          "UPDATE flight_runs SET batch_count = batch_count + 1, sample_count = sample_count + ?, updated_at = ? WHERE run_id = ?"
        ).bind(samples.length, now, runId).run();
      }

      return json({
        accepted: true,
        duplicate: insert.meta.changes === 0,
        run_id: runId,
        sequence,
        sample_count: samples.length,
        object_key: objectKey,
      }, 202);
    }

    if (request.method === "GET" && url.pathname === "/v1/runs") {
      const limit = Math.min(Math.max(Number(url.searchParams.get("limit") || 50), 1), 100);
      const result = await env.DB.prepare(
        "SELECT run_id, scenario_id, build_sha, status, batch_count, sample_count, started_at, updated_at FROM flight_runs ORDER BY updated_at DESC LIMIT ?"
      ).bind(limit).all();
      return json({ runs: result.results || [] });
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
