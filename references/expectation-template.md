# Expectation Template

## Canonical Format

```
### E-{category}{seq}: {Name}

- **Commitment ID**: C-{seq} (from `COMMITMENT_REVIEW.md`)
- **Confirmation Status**: confirmed | provisional
- **Expectation**: What SHOULD be true (observable, testable statement)
- **Measurement**: How to check (command, query, or inspection)
- **Threshold**:
  - PASS: {criteria}
  - WARN: {criteria}
  - FAIL: {criteria}
- **Severity**: CRITICAL | HIGH | MEDIUM | LOW
- **Condition**: {context_expression} -> {severity}; else -> {severity} (omit if unconditional)
- **Metric Type**: snapshot | incremental | cumulative
- **Deep Dive Metadata**:
  - distribution_query: {query to check data spread}
  - trend_query: {query to check direction over time}
  - ratio_check: {related metric pair to compare}
  - causal_upstream: [E-xxx] (what feeds this)
  - causal_downstream: [E-xxx] (what this feeds)
```

---

## Worked Examples

### E-101: Worker Process Health (snapshot)

- **Commitment ID**: C-001
- **Confirmation Status**: confirmed
- **Expectation**: All registered worker processes respond to health checks
- **Measurement**: `curl -sf http://localhost:$PORT/health` for each worker
- **Threshold**:
  - PASS: All workers respond 200 within 2s
  - WARN: >80% respond, remainder timeout
  - FAIL: <80% respond or any returns 5xx
- **Severity**: HIGH
- **Condition**: active sessions > 0 -> CRITICAL; else -> INFO
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: `SELECT worker_id, status, last_heartbeat FROM workers`
  - trend_query: `SELECT date, count(*) FILTER (WHERE healthy) FROM health_log GROUP BY date ORDER BY date DESC LIMIT 7`
  - ratio_check: N/A (snapshot metric, no ratio partner)
  - causal_upstream: [E-301] (deployment succeeded)
  - causal_downstream: [E-201] (API latency depends on worker pool)

### E-501: Compilation Pipeline Periodic Runs (incremental)

- **Commitment ID**: C-014
- **Confirmation Status**: confirmed
- **Expectation**: Compilation pipeline completes successfully every cycle
- **Measurement**: Check last pipeline run timestamp and exit status
- **Threshold**:
  - PASS: Last successful run within 1 cycle period
  - WARN: Last successful run within 2 cycle periods
  - FAIL: Last successful run older than 2 cycle periods or last run failed
- **Severity**: HIGH
- **Metric Type**: incremental
- **Deep Dive Metadata**:
  - distribution_query: `SELECT date_trunc('hour', started_at), count(*), avg(duration_s) FROM pipeline_runs GROUP BY 1`
  - trend_query: `SELECT date, success_rate FROM pipeline_daily_stats ORDER BY date DESC LIMIT 14`
  - ratio_check: runs_started vs runs_completed (expect ratio near 1.0)
  - causal_upstream: [E-401] (source data freshness)
  - causal_downstream: [E-601] (output artifact availability)

### E-401: Initial Data Seeding Complete (cumulative)

- **Commitment ID**: C-009
- **Confirmation Status**: confirmed
- **Expectation**: Seed data loaded into all required tables
- **Measurement**: `SELECT table_name, count(*) FROM seed_tables GROUP BY 1`
- **Threshold**:
  - PASS: All tables have expected row counts (>0 and matches manifest)
  - WARN: All tables >0 but counts deviate >10% from manifest
  - FAIL: Any table has 0 rows
- **Severity**: CRITICAL
- **Metric Type**: cumulative
- **Deep Dive Metadata**:
  - distribution_query: `SELECT table_name, count(*), min(created_at), max(created_at) FROM seed_tables GROUP BY 1`
  - trend_query: N/A (one-time operation, no trend expected)
  - ratio_check: actual_rows vs manifest_expected_rows per table
  - causal_upstream: N/A (seed data has no upstream dependency)
  - causal_downstream: [E-501] (pipeline requires seed data to run)

---

## Field Explanations

### Commitment Traceability

`Commitment ID` links each expectation to the confirmed/provisional candidate in
`COMMITMENT_REVIEW.md`. This field is required so later audit reports can trace
findings back to the human-reviewed project commitment that authorized them.

Rules:
- Use one C-ID when one commitment produces one expectation.
- Use multiple C-IDs only when the expectation intentionally combines confirmed
  commitments.
- Do not reference excluded or `needs-decision` candidates.
- `Confirmation Status: confirmed` means the user confirmed the commitment as
  current audit scope.
- `Confirmation Status: provisional` is allowed only when the user explicitly
  requested a trial run before full confirmation. A final confirmed audit must
  not contain provisional expectations.

### Metric Types

| Type | Meaning | Check Pattern | When to Use |
|------|---------|---------------|-------------|
| **snapshot** | Current state right now | Poll live system | Health, resource usage, config state |
| **incremental** | Still working in recent window | Check last N periods | Scheduled jobs, pipelines, ongoing processes |
| **cumulative** | Ever worked at least once | Check total > 0 | One-time setup, migrations, seed data |

### The ">0 Trap"

Cumulative metrics that check "count > 0" prove something happened once, not that it's still happening. A pipeline that ran successfully 30 days ago and has been broken since will still show count > 0.

**Rule**: Use cumulative ONLY for genuinely one-time operations (seed data, migrations, initial setup). For anything that should repeat, use incremental.

**Detection**: If a cumulative metric's `max(timestamp)` is stale relative to the expected cadence, flag it for reclassification to incremental.

### Causal Links

`causal_upstream` and `causal_downstream` form a dependency graph. When an expectation FAILs:
1. Check upstream expectations first -- a root cause upstream explains downstream failures
2. Do not count downstream failures independently if upstream is the root cause
3. In the audit report, group causal chains and attribute to the root

### Condition Field

When present, severity is context-dependent. The audit script must evaluate the condition at runtime.

Format: `{context_expression} -> {severity}; {else_expression} -> {severity}`

If condition cannot be evaluated (e.g., can't determine session count), default to the highest listed severity and note the evaluation failure.

---

## Category Numbering Scheme

| Range | Category | Description |
|-------|----------|-------------|
| E-1xx | Infrastructure | Process health, ports, resources, containers |
| E-2xx | API / Interface | Endpoints, response codes, latency, contracts |
| E-3xx | Deployment | Build, release, artifact integrity |
| E-4xx | Data | Seeding, migrations, schema, integrity |
| E-5xx | Pipeline / Jobs | Scheduled tasks, cron, ETL, compilation |
| E-6xx | Output / Artifacts | Generated files, bundles, exports |
| E-7xx | Security | Auth, permissions, secrets, headers |
| E-8xx | Observability | Logging, metrics, alerts, tracing |
| E-9xx | Documentation | API docs, changelogs, config docs |
| E-10xx | UX / Accessibility | Performance budgets, a11y, responsive |
