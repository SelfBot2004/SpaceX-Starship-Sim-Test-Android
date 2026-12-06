CREATE TABLE IF NOT EXISTS flight_runs (
  run_id TEXT PRIMARY KEY,
  scenario_id TEXT NOT NULL,
  build_sha TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'RUNNING',
  batch_count INTEGER NOT NULL DEFAULT 0,
  sample_count INTEGER NOT NULL DEFAULT 0,
  started_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS telemetry_batches (
  run_id TEXT NOT NULL,
  sequence INTEGER NOT NULL,
  scenario_id TEXT NOT NULL,
  build_sha TEXT NOT NULL DEFAULT '',
  object_key TEXT NOT NULL,
  sample_count INTEGER NOT NULL,
  received_at TEXT NOT NULL,
  PRIMARY KEY (run_id, sequence),
  FOREIGN KEY (run_id) REFERENCES flight_runs(run_id)
);

-- A separate digest index keeps the original batch table compatible with existing deployments.
CREATE TABLE IF NOT EXISTS telemetry_batch_digests (
  run_id TEXT NOT NULL,
  sequence INTEGER NOT NULL,
  payload_sha256 TEXT NOT NULL,
  PRIMARY KEY (run_id, sequence),
  FOREIGN KEY (run_id) REFERENCES flight_runs(run_id)
);

CREATE TABLE IF NOT EXISTS test_agents (
  agent_id TEXT PRIMARY KEY,
  role TEXT NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 1,
  last_seen TEXT
);

CREATE TABLE IF NOT EXISTS bug_reports (
  fingerprint TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('critical','high','medium','low','info')),
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new','triaged','confirmed','fix_in_progress','validation','resolved','wont_fix')),
  subsystem TEXT NOT NULL DEFAULT 'general',
  scenario_id TEXT NOT NULL,
  expected TEXT NOT NULL,
  actual TEXT NOT NULL,
  build_sha TEXT NOT NULL DEFAULT '',
  reproduction_seed TEXT NOT NULL DEFAULT '',
  first_seen TEXT NOT NULL,
  last_seen TEXT NOT NULL,
  occurrence_count INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS bug_occurrences (
  occurrence_id TEXT PRIMARY KEY,
  fingerprint TEXT NOT NULL,
  run_id TEXT NOT NULL DEFAULT '',
  agent_id TEXT NOT NULL DEFAULT '',
  reproduction_seed TEXT NOT NULL DEFAULT '',
  evidence_key TEXT NOT NULL DEFAULT '',
  observed_at TEXT NOT NULL,
  FOREIGN KEY (fingerprint) REFERENCES bug_reports(fingerprint)
);

CREATE TABLE IF NOT EXISTS improvement_runs (
  improvement_id TEXT PRIMARY KEY,
  bug_fingerprint TEXT NOT NULL,
  branch_name TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'proposed' CHECK (status IN ('proposed','patch_created','testing','passed','failed','rejected')),
  baseline_sha TEXT NOT NULL DEFAULT '',
  candidate_sha TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (bug_fingerprint) REFERENCES bug_reports(fingerprint)
);

CREATE TABLE IF NOT EXISTS regression_results (
  result_id TEXT PRIMARY KEY,
  improvement_id TEXT NOT NULL,
  scenario_id TEXT NOT NULL,
  passed INTEGER NOT NULL,
  details_key TEXT NOT NULL DEFAULT '',
  completed_at TEXT NOT NULL,
  FOREIGN KEY (improvement_id) REFERENCES improvement_runs(improvement_id)
);

CREATE INDEX IF NOT EXISTS idx_flight_runs_updated_at ON flight_runs(updated_at);
CREATE INDEX IF NOT EXISTS idx_telemetry_batches_run_sequence ON telemetry_batches(run_id, sequence);
CREATE INDEX IF NOT EXISTS idx_bug_reports_status_severity ON bug_reports(status, severity, last_seen);
CREATE INDEX IF NOT EXISTS idx_bug_reports_scenario ON bug_reports(scenario_id);
CREATE INDEX IF NOT EXISTS idx_bug_occurrences_fingerprint ON bug_occurrences(fingerprint, observed_at);
CREATE INDEX IF NOT EXISTS idx_improvement_runs_status ON improvement_runs(status, updated_at);
CREATE INDEX IF NOT EXISTS idx_regression_results_improvement ON regression_results(improvement_id, completed_at);
