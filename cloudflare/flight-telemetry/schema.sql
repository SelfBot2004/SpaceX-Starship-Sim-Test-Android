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

CREATE INDEX IF NOT EXISTS idx_flight_runs_updated_at ON flight_runs(updated_at);
CREATE INDEX IF NOT EXISTS idx_telemetry_batches_run_sequence ON telemetry_batches(run_id, sequence);
