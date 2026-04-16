# Deep Dive Framework

Phase 4 analysis. Five checks applied to every expectation, with priority on PASS expectations (they hide problems).

**Priority rule**: Analyze PASS expectations first. A surface PASS with concerning deep-dive findings is more dangerous than an obvious FAIL.

---

## Check 1: Distribution

**Question**: Is the data evenly spread, or concentrated in one batch/source/time window?

**Source**: `distribution_query` from Deep Dive Metadata

**Red flags**:
- >50% of data from a single day, batch, or source
- All timestamps within a narrow window (bulk import disguised as organic activity)
- One entity responsible for majority of records

**Query patterns by project type**:

| Type | What to check | Example query |
|------|--------------|---------------|
| backend-service | Request distribution across endpoints/hours | `SELECT endpoint, date_trunc('hour', ts), count(*) ...` |
| frontend-app | Build warnings by file/module | `grep -c 'warning' build.log \| sort by module` |
| cli-tool | Error distribution by command/flag | `cat test_results \| group by subcommand` |
| sdk-library | Test coverage distribution by module | `coverage json \| jq '.files[] \| {name, pct}'` |
| data-pipeline | Row counts by source/date partition | `SELECT source, date, count(*) FROM table GROUP BY 1,2` |

---

## Check 2: Trend

**Question**: Is this metric improving, stable, or declining?

**Source**: `trend_query` from Deep Dive Metadata

**Red flags**:
- A PASS metric that is declining (will become FAIL without intervention)
- Metric oscillating between PASS and FAIL (unstable system)
- Flat trend at exactly the threshold boundary (fragile)

**Query patterns by project type**:

| Type | What to check | Example query |
|------|--------------|---------------|
| backend-service | Response time / error rate over days | `SELECT date, p99_latency, error_rate FROM daily_stats` |
| frontend-app | Bundle size over last N builds | `cat build-stats/*.json \| jq '{date, size}'` |
| cli-tool | Test pass rate over releases | `git tag -l \| xargs -I{} sh -c 'git checkout {} && npm test'` |
| sdk-library | Type error count over recent commits | `git log --oneline -20 \| xargs -I{} sh -c 'git checkout {} && tsc 2>&1 \| grep error \| wc -l'` |
| data-pipeline | Job duration / row counts over runs | `SELECT run_date, duration_s, rows_processed FROM runs ORDER BY run_date` |

---

## Check 3: Ratio

**Question**: Do related metrics have a reasonable ratio to each other?

**Source**: `ratio_check` from Deep Dive Metadata

**Red flags**:
- 139 entities / 1 fact (entity-to-detail ratio wildly off)
- 10,000 requests / 0 errors (suspicious perfection over long window)
- 500 started / 3 completed (massive drop-off)

**Query patterns by project type**:

| Type | What to check | Example query |
|------|--------------|---------------|
| backend-service | Requests vs errors, connections vs active | `SELECT total_req, total_err, total_err::float/total_req` |
| frontend-app | Components vs tested components | `find src -name '*.tsx' \| wc -l` vs `find __tests__ -name '*.test.*' \| wc -l` |
| cli-tool | Documented flags vs tested flags | Compare `--help` output to test coverage |
| sdk-library | Exported symbols vs documented symbols | `tsc --listEmittedFiles` vs docs index |
| data-pipeline | Input rows vs output rows per stage | `SELECT stage, input_rows, output_rows, output_rows::float/input_rows` |

---

## Check 4: Status Distribution

**Question**: What fraction of items are in each status?

**Source**: Derived from measurement -- group by status field

**Red flags**:
- completed=1%, interrupted=99% (system not finishing work)
- pending=95%, processing=5% (bottleneck or stall)
- Only one status present (no lifecycle progression)

**Query patterns by project type**:

| Type | What to check | Example query |
|------|--------------|---------------|
| backend-service | Request status codes distribution | `SELECT status_code, count(*) FROM access_log GROUP BY 1` |
| frontend-app | Build step outcomes | Parse build log for pass/warn/fail per step |
| cli-tool | Test outcomes per suite | `test-results.json \| jq '.suites[] \| {name, pass, fail, skip}'` |
| sdk-library | Export health (valid/broken/deprecated) | Enumerate exports, attempt import, classify |
| data-pipeline | Job statuses across DAGs | `SELECT dag_id, status, count(*) FROM dag_runs GROUP BY 1,2` |

---

## Check 5: Causal Chain Trace

**Question**: Is this failure a root cause or a downstream symptom?

**Source**: `causal_upstream` and `causal_downstream` from Deep Dive Metadata

**Process**:
1. When an expectation FAILs, follow `causal_upstream` links
2. If an upstream expectation also FAILs, it is the more likely root cause
3. Continue tracing upstream until you find a FAIL with no failed upstream
4. That is the candidate root cause
5. All downstream FAILs are "explained by" the root and should be grouped

**Red flags**:
- A FAIL with all upstream expectations PASS (this IS the root cause)
- A long chain of FAILs (systemic issue, likely infrastructure)
- A PASS expectation whose downstream expectations FAIL (measurement gap -- the PASS check is not catching the real problem)

---

## Output Format

Separate findings into two categories:

### Surface PASS, Deep Concern
Expectations that passed threshold checks but show problems in deep dive. These are the high-value findings.

```
E-501: Compilation Pipeline -- PASS (surface)
  [Distribution] 87% of successful runs from single 2-hour window on March 3
  [Trend] Success rate declining: 98% -> 91% -> 84% over last 3 weeks
  [Ratio] 340 runs started / 289 completed (15% drop-off)
  ASSESSMENT: Will likely FAIL within 2 weeks without intervention
```

### Confirmed Failures with Root Cause
FAIL expectations grouped by causal chain.

```
Root: E-301 (Deployment) -- FAIL
  Downstream: E-101 (Worker Health) -- FAIL (explained by E-301)
  Downstream: E-201 (API Latency) -- FAIL (explained by E-101)
  ROOT CAUSE: Deployment artifact missing after last release
```
