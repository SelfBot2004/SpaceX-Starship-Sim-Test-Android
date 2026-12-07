-- Optional QA reporting schema for Cloudflare D1 database: debugtest.
-- Raw telemetry payloads belong in R2 bucket: appdebugtest.
-- Apply only after reviewing the target database; this file does not deploy anything.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS qa_runs (
  run_id TEXT PRIMARY KEY,
  build_sha TEXT NOT NULL,
  app_version TEXT,
  simulation_model_version TEXT,
  suite_id TEXT NOT NULL,
  scenario_id TEXT,
  seed INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('PASS','FAIL','ABORTED','INVALID','BLOCKED')),
  started_at TEXT NOT NULL,
  duration_seconds REAL,
  vehicle_config_json TEXT,
  telemetry_summary_json TEXT,
  evidence_json TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE INDEX IF NOT EXISTS idx_qa_runs_suite_status ON qa_runs(suite_id, status);
CREATE INDEX IF NOT EXISTS idx_qa_runs_build_sha ON qa_runs(build_sha);
CREATE INDEX IF NOT EXISTS idx_qa_runs_scenario_seed ON qa_runs(scenario_id, seed);

CREATE TABLE IF NOT EXISTS qa_telemetry_batches (
  batch_id TEXT PRIMARY KEY,
  run_id TEXT NOT NULL REFERENCES qa_runs(run_id) ON DELETE CASCADE,
  sequence_no INTEGER NOT NULL,
  payload_sha256 TEXT NOT NULL,
  r2_object_key TEXT NOT NULL,
  sample_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE(run_id, sequence_no)
);

CREATE TABLE IF NOT EXISTS qa_bugs (
  bug_id TEXT PRIMARY KEY,
  fingerprint TEXT NOT NULL UNIQUE,
  subsystem TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('critical','high','medium','low','info')),
  title TEXT NOT NULL,
  description TEXT,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','investigating','confirmed','fixed','wont_fix','duplicate')),
  first_seen_at TEXT NOT NULL,
  last_seen_at TEXT NOT NULL,
  occurrence_count INTEGER NOT NULL DEFAULT 1,
  proposed_action TEXT
);

CREATE INDEX IF NOT EXISTS idx_qa_bugs_status_severity ON qa_bugs(status, severity);

CREATE TABLE IF NOT EXISTS qa_bug_occurrences (
  occurrence_id TEXT PRIMARY KEY,
  bug_id TEXT NOT NULL REFERENCES qa_bugs(bug_id) ON DELETE CASCADE,
  run_id TEXT REFERENCES qa_runs(run_id) ON DELETE SET NULL,
  event_code TEXT,
  simulation_time_s REAL,
  evidence_json TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE TABLE IF NOT EXISTS qa_reviews (
  review_id TEXT PRIMARY KEY,
  build_sha TEXT NOT NULL,
  reviewer_id TEXT NOT NULL,
  verdict TEXT NOT NULL CHECK (verdict IN ('PASS','PARTIAL_PASS','FAIL','BLOCKED','NOT_APPROVED')),
  findings_json TEXT NOT NULL,
  evidence_refs_json TEXT NOT NULL,
  confidence REAL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE(build_sha, reviewer_id)
);

CREATE TABLE IF NOT EXISTS qa_improvement_runs (
  improvement_id TEXT PRIMARY KEY,
  source_build_sha TEXT NOT NULL,
  target_build_sha TEXT,
  status TEXT NOT NULL CHECK (status IN ('proposed','approved','implemented','rejected','validated')),
  change_summary TEXT NOT NULL,
  linked_bug_ids_json TEXT NOT NULL,
  regression_suite_json TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE TABLE IF NOT EXISTS qa_regression_results (
  regression_id TEXT PRIMARY KEY,
  improvement_id TEXT REFERENCES qa_improvement_runs(improvement_id) ON DELETE SET NULL,
  baseline_build_sha TEXT NOT NULL,
  candidate_build_sha TEXT NOT NULL,
  scenario_id TEXT NOT NULL,
  seed INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('PASS','FAIL','INVALID','BLOCKED')),
  metrics_json TEXT NOT NULL,
  evidence_json TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
