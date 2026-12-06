import { readFile } from "node:fs/promises";

const baseUrl = (process.env.STARSHIP_TELEMETRY_URL || "").replace(/\/$/, "");
const token = process.env.STARSHIP_TELEMETRY_TOKEN || "";
if (!baseUrl || !token) {
  console.log("Cloudflare upload skipped: STARSHIP_TELEMETRY_URL/TOKEN secrets are not configured. Local GitHub artifacts remain available.");
  process.exit(0);
}

const { reportPath } = { reportPath: process.argv[2] };
const report = JSON.parse(await readFile(reportPath, "utf8"));
const samples = report.samples || [];
const runId = `${report.agent_id}-${process.env.GITHUB_RUN_ID || Date.now()}`.replace(/[^a-zA-Z0-9._-]/g, "-").slice(0, 100);
const headers = { authorization: `Bearer ${token}`, "content-type": "application/json" };

for (let offset = 0, sequence = 0; offset < samples.length; offset += 1000, sequence++) {
  const batch = {
    run_id: runId,
    scenario_id: report.scenario_id,
    build_sha: report.build_sha || "",
    sequence,
    samples: samples.slice(offset, offset + 1000),
  };
  const response = await fetch(`${baseUrl}/v1/telemetry/batch`, {
    method: "POST", headers, body: JSON.stringify(batch),
  });
  const body = await response.text();
  if (!response.ok) throw new Error(`Cloudflare telemetry upload failed (${response.status}): ${body}`);
  console.log(`Uploaded telemetry batch ${sequence}: ${body}`);
}

if (!report.passed) {
  const bug = {
    title: `Flight agent failed: ${report.scenario_id}`,
    severity: "high",
    subsystem: "flight-test",
    scenario_id: report.scenario_id,
    expected: "Vehicle should ignite, climb and produce finite telemetry with phase transitions.",
    actual: (report.failures || []).join("; ").slice(0, 1900) || "Flight agent reported failure",
    build_sha: report.build_sha || "",
    reproduction_seed: report.agent_id,
    run_id: runId,
    agent_id: report.agent_id,
  };
  const response = await fetch(`${baseUrl}/v1/bugs`, {
    method: "POST", headers, body: JSON.stringify(bug),
  });
  const body = await response.text();
  if (!response.ok) throw new Error(`Cloudflare bug report upload failed (${response.status}): ${body}`);
  console.log(`Uploaded bug report: ${body}`);
}
