# Phase 2: Instrument — Generate Audit Script

## Purpose

Transform the expectations in `EXPECTATIONS.md` into an executable audit script
that measures each expectation, computes a weighted score, enforces the CRITICAL
blocker rule, and produces a markdown report. The script must be self-testing,
tamper-aware, and handle missing infrastructure gracefully.

## Inputs

- `{audit_dir}/EXPECTATIONS.md` (output of Phase 1)
- `{audit_dir}/COMMITMENT_REVIEW.md` and `{audit_dir}/state.md` (Phase 1 audit-of-audit handoff)
- `references/audit-of-audit.md` (bounded self-review, status model, recursion limits)
- `references/scoring-formula.md` (weight table, grade bands, CRITICAL blocker rule)
- `references/report-templates.md` (audit report format)
- `references/project-type-profiles.md` (measurement primitives per type)

## Steps

### Step 0: Verify Commitment Review Handoff

Before generating instrumentation, load `references/audit-of-audit.md` and verify
that Phase 1's commitment mining review is present.

Required checks:
- `{audit_dir}/COMMITMENT_REVIEW.md` exists and contains a commitment mining
  self-review section.
- The review answers the required commitment questions in
  `references/audit-of-audit.md`: source-type coverage, source evidence,
  roadmap/marketing exclusion, vague or conflicting claims, CRITICAL core
  promise validation, and document-only promise handling.
- `{audit_dir}/state.md` records `commitment_review.status`.
- `commitment_review.status` is not `blocked`.
- Any ambiguous, conflicting, evidence-free, or possibly over-marked CRITICAL
  commitment was either resolved by the user or carried forward as
  `provisional` with the exact risk recorded.
- Document-only commitments remain first-class audit objects; they are not
  dropped simply because they require manual or non-runtime evidence.

If the commitment review is missing or blocked, do not produce a trusted audit
script. Return to Phase 1 or perform the missing commitment review before
continuing. If the user explicitly asks to continue from a `provisional`
commitment set, record that in `state.md`; all generated script and report
artifacts inherit provisional status until the issue is resolved.

### Step 1: Inventory Expectations

Read `EXPECTATIONS.md` and build an internal registry:

```
For each expectation:
  - E-ID
  - Expectation text
  - Measurement command/query
  - Threshold (PASS/WARN/FAIL criteria)
  - Severity (CRITICAL/HIGH/MEDIUM/LOW)
  - Condition (if present)
  - Metric Type (snapshot/incremental/cumulative)
  - Deep Dive Metadata (for reference, not used in audit script directly)
```

Count:
- `N_total`: Total expectations
- `N_scorable`: Expectations excluding INFO-only items
- `N_critical`: Expectations with Severity = CRITICAL

### Step 2: Select Measurement Primitives

Based on the project type recorded in `EXPECTATIONS.md` header, select the
appropriate tooling. Load the relevant profile from `references/project-type-profiles.md`.

| Project Type | Primary Tools | DB Access | HTTP Access | File Access |
|-------------|---------------|-----------|-------------|-------------|
| backend-service | curl, jq, pgrep, docker | sqlite3/psql/mysql | curl -sf | grep, wc, stat |
| frontend-app | node, npx | N/A | N/A (or localhost dev server) | find, stat, jq |
| cli-tool | direct invocation | N/A | N/A | grep, diff, wc |
| sdk-library | node/tsc, test runner | N/A | N/A | find, jq, wc |
| data-pipeline | sql client, scheduler API | psql/mysql/bq | curl (APIs) | find, wc, stat |

Verify each required tool is available on the system. If a tool is missing,
note it as a prerequisite in the script header.

### Step 3: Generate Audit Script Structure

Create `{audit_dir}/audit.sh` (or equivalent for the project type) with this structure:

```bash
#!/usr/bin/env zsh
# ============================================================
# Product Goal-Based Audit Script
# Generated: {YYYY-MM-DD HH:MM:SS}
# Project: {project_name}
# Type: {project_type}
# Expectations: {N_total} total, {N_scorable} scorable, {N_critical} CRITICAL
# Coverage: {N_implemented}/{N_total} ({percentage}%)
# EXPECTATIONS_HASH: sha256:{hash_of_expectations_md}
# SCRIPT_HASH: sha256:{hash_of_this_script_excluding_hash_line}
# ============================================================
set -euo pipefail

# --- Section 1: Configuration ---
AUDIT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXPECTATIONS_FILE="$AUDIT_DIR/EXPECTATIONS.md"
REPORT_DIR="$AUDIT_DIR/reports"
REPORT_FILE="$REPORT_DIR/audit-$(date +%Y-%m-%d).md"
DRY_RUN=false
EXPECTED_HASH="{sha256_hash}"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --report-dir) REPORT_DIR="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

# Project-specific config
# {DB connection strings, URLs, paths — parameterized, not hardcoded}

# --- Section 2: Helper Functions ---
# log_result E_ID SEVERITY RESULT SCORE DETAIL
# sql "query" — execute SQL and return result
# http_check URL EXPECTED_STATUS — curl and compare
# pct NUMERATOR DENOMINATOR — compute percentage
# file_exists PATH — check file presence
# cmd_check COMMAND EXPECTED_EXIT — run command, check exit code

# --- Section 3: Tamper Detection ---
# verify_expectations_hash()
# verify_script_hash()

# --- Section 4: Metric Collection (one function per E-xxx) ---
# check_E101() { ... }
# check_E201() { ... }
# ...

# --- Section 5: Scoring Engine ---
# compute_score() — weighted sum per scoring-formula.md
# evaluate_grade() — grade bands + CRITICAL blocker rule
# evaluate_conditions() — resolve Condition fields at runtime

# --- Section 6: Report Generation ---
# generate_report() — markdown per report-templates.md

# --- Section 7: Main ---
# preflight_checks()
# run_all_checks()
# compute_and_report()
# stdout_summary()
```

### Step 4: Implement Check Functions

For each expectation in the registry, generate a check function:

```bash
check_E{id}() {
  local eid="E-{id}"
  local severity="{SEVERITY}"
  local metric_type="{metric_type}"

  # Condition evaluation (if Condition field exists)
  # {evaluate runtime condition, adjust severity if needed}

  # Measurement
  # {execute the Measurement command from EXPECTATIONS.md}

  # Threshold evaluation
  # {compare result against PASS/WARN/FAIL thresholds}

  # Record result
  log_result "$eid" "$severity" "$result" "$score" "$detail"
}
```

Rules for check functions:
- Each function must handle the case where the measurement target is unavailable
  (DB down, endpoint unreachable, file missing). Return `FAIL` with detail
  explaining what was inaccessible, or `INFO` if the check is genuinely not
  applicable in the current environment.
- A check may return `PASS` only after measuring concrete evidence and recording
  the evidence source or value. A placeholder, skipped command, unreachable
  source, or default branch must never return `PASS`.
- Never let a single check failure crash the entire script (`set +e` within checks,
  restore after).
- For `--dry-run` mode: replace the actual measurement with a connectivity/accessibility
  test and log "would check: {description}" instead of scoring.
- For expectations that require human judgment (e.g., "documentation is clear"),
  output a manual-check record with note: `"[manual check required] {reason}"`.
  Manual records are excluded from automated coverage and scored coverage unless
  the user explicitly accepts them as manual evidence in the report.

### Step 5: Implement Scoring Engine

Implement the scoring logic from `references/scoring-formula.md`:

```pseudocode
compute_score() {
  local earned=0
  local possible=0

  iterate over collected result records
    if record is INFO or manual-only: skip scoring

    weight = severity weight
    multiplier = result multiplier

    earned += weight * multiplier
    possible += weight

  if [[ "$possible" == "0" ]]; then
    echo "N/A -- no scorable expectations"
    return
  fi

  score=$(echo "scale=1; ($earned / $possible) * 100" | bc)
}

evaluate_grade() {
  critical_fails = number of records where severity is CRITICAL and result is FAIL
  if [[ $critical_fails -gt 0 ]] && [[ "$raw_grade" == "A" || "$raw_grade" == "B" ]]; then
    effective_grade="C"
    blocker_note="due to $critical_fails CRITICAL FAIL(s)"
  else
    effective_grade="$raw_grade"
    blocker_note=""
  fi
}
```

### Step 6: Implement Conditional Severity Evaluation

For expectations with a `Condition` field:

1. Parse the condition expression (e.g., `active sessions > 0 -> CRITICAL; else -> INFO`).
2. Attempt to evaluate the condition at runtime:
   - Query the relevant state (check session count, environment, config).
   - Apply the matching severity.
3. If the condition **cannot be evaluated** (data source unavailable, ambiguous state):
   - Default to the **highest** listed severity.
   - Flag: `"[condition unevaluated — defaulting to {highest_severity}]"`
4. Record the resolved severity and the evaluation outcome for the report.

### Step 7: Implement Report Generation

Generate a markdown report following `references/report-templates.md` (Audit Report Template).

Required sections:
- Header (date, project type, score, grade)
- Executive Summary table
- CRITICAL Failures section (always present; show "None" if empty)
- CRITICAL Blocker Status line
- All Results table
- Conditional Severity Notes
- Quality by Category breakdown
- Conforming / Non-Conforming / Warning lists
- Recommendations (based on FAIL and WARN results, ordered by severity weight)

Report generation rules:
- Recalculate totals, coverage, score, raw grade, effective grade, and CRITICAL
  blocker status from collected result records. Do not hardcode summary numbers.
- Keep automated, manual, and INFO-only result counts separate in both records
  and summary output.
- Recommendations must trace to a real FAIL, WARN, deep evidence gap, or
  unresolved review issue. Do not generate recommendations from unsupported
  expert claims.

### Step 8: Add Dry-Run Support

When `--dry-run` is passed:

1. **Verify prerequisites**: Check that all required tools are installed
   (curl, jq, psql, node, etc. per project type).
2. **Verify accessibility**: For each check function, test whether its
   measurement target is reachable:
   - DB connections: attempt connect, disconnect immediately
   - HTTP endpoints: HEAD request or TCP connect
   - File paths: `test -f` or `test -d`
   - Commands: `command -v` or `which`
3. **Log without scoring**: For each check, output:
   ```
   [DRY-RUN] E-{id}: would check — {measurement_description} ... {ACCESSIBLE|INACCESSIBLE}
   ```
4. **Report accessibility failures**: Summarize which checks would fail due to
   missing infrastructure (not measurement failures — infrastructure failures).
5. **Do NOT write a report file** in dry-run mode. Output to stdout only.
6. **Exit code**: 0 if all prerequisites accessible, 1 if any inaccessible.

### Step 9: Add Tamper Detection

Addresses review finding P3-12 (monitor protection verbal only).

**EXPECTATIONS.md hash**:
1. At script generation time, compute `sha256sum EXPECTATIONS.md`.
2. Embed the hash in the script header as `EXPECTATIONS_HASH: sha256:{hash}`.
3. At runtime, before executing checks:
   ```bash
   verify_expectations_hash() {
     local current_hash=$(sha256sum "$EXPECTATIONS_FILE" | awk '{print $1}')
     if [[ "$current_hash" != "$EXPECTED_HASH" ]]; then
       echo "WARNING: EXPECTATIONS.md has been modified since script generation."
       echo "  Expected: $EXPECTED_HASH"
       echo "  Current:  $current_hash"
       echo "  Results may not match the original audit definition."
       echo "  Re-run Phase 2 (instrument) to regenerate the script."
     fi
   }
   ```

**Script self-hash**:
1. At generation time, compute hash of the script excluding the SCRIPT_HASH line.
2. Embed as `SCRIPT_HASH: sha256:{hash}` in the header.
3. Provide a verification function (optional — primarily for external tooling).

### Step 10: Verify Coverage

Addresses review finding P0-1 (coverage gap).

After generating all check functions:

1. Count `N_expected` = number of expectations in `EXPECTATIONS.md`.
2. Count `N_automated` = number of `check_E{id}()` functions that perform an
   automated measurement and can produce PASS/WARN/FAIL.
3. Count `N_manual_info` = number of manual-only or INFO-only stubs.
   This is the documented gap count, not automated coverage.
   Treat this as `manual coverage` only for human evidence tracking; it is
   separate from automated coverage and from scored coverage.
4. Count `N_unimplemented` = expectations with no function or stub.
5. Compute:
   - `automated_coverage = N_automated / N_expected * 100`
   - `manual_info_coverage = N_manual_info / N_expected * 100`
   - `scored_coverage = N_scorable / N_expected * 100`
   Scored coverage is the subset that contributes to the weighted score.
6. Embed all three stats in the script header:
   ```
   # Automated Coverage: {N_automated}/{N_expected} ({automated_coverage}%)
   # Manual/INFO Coverage: {N_manual_info}/{N_expected} ({manual_info_coverage}%)
   # Scored Coverage: {N_scorable}/{N_expected} ({scored_coverage}%)
   ```
7. If automated coverage < 95%:
   - List each unimplemented expectation with the reason
     (cannot automate, requires external service, manual-only, etc.).
   - These must be documented as manual or INFO stubs:
     ```bash
     check_E{id}() {
       log_result "E-{id}" "INFO" "INFO" "N/A" \
         "[not automated] {reason}. Manual verification required."
     }
     ```
   - Manual/INFO stubs are documented gaps. They do not count toward the >=95%
     automated coverage gate and are excluded from scoring unless explicitly
     accepted as manual evidence in the report.

### Step 11: Self-Test

Addresses review finding P2-9 (audit script untested).

Run these validations before declaring the script ready:

1. **Lint check**:
   - For bash/zsh: `shellcheck {audit_dir}/audit.sh`
   - For Python: `python -m py_compile {script}` or `ruff check`
   - For Node.js: `node --check {script}`
   - Fix any errors. Warnings are acceptable if documented.

2. **Dry-run execution**:
   - Run `{audit_dir}/audit.sh --dry-run`
   - Verify exit code is 0 (all accessible) or 1 (some inaccessible — review which).
   - Each check function must produce output (no silent functions).

3. **N/A handling test**:
   - For each check function, verify it handles missing targets without crashing.
   - If the script is for a backend-service but DB is not running during generation,
     the dry-run should report "INACCESSIBLE" not crash with an unhandled error.

4. **Scoring sanity check**:
   - Manually verify: if all checks PASS, score = 100%.
   - Manually verify: if all checks FAIL, score = 0%.
   - Manually verify: CRITICAL FAIL + high raw score still results in effective grade C.

### Step 12: Audit Script Self-Review

Before the first trusted audit run, create `{audit_dir}/AUDIT_SCRIPT_REVIEW.md`.
Use `references/audit-of-audit.md` for the status model and recursion boundary.

Review questions:
- Does every scorable expectation have an automated check function, or a clearly
  documented manual evidence requirement that is excluded from automated
  coverage?
- Are automated checks, manual checks, and INFO-only checks counted separately?
- Does each check measure real evidence instead of defaulting to PASS?
- Do threshold comparisons exactly match the expectation text?
- Are CRITICAL severities and Condition fields preserved and evaluated at
  runtime?
- Does the script fail gracefully when evidence is inaccessible?
- Does `--dry-run` verify prerequisites and accessibility only, without writing
  a scored report?
- Are `EXPECTATIONS_HASH` and `SCRIPT_HASH` recorded for tamper detection?
- Does report generation recompute totals from result records instead of
  hardcoding numbers?

Required review sections:
- Coverage review: `N_expected`, `N_automated`, `N_manual_info`,
  `N_unimplemented`, and uncovered E-IDs.
- False PASS review: check functions that can return PASS without measured
  evidence, plus the remediation.
- Severity and Condition review: CRITICAL preservation, Condition fallback, and
  any default-to-highest-severity cases.
- Dry-run review: prerequisites, accessibility behavior, report suppression,
  and exit codes.
- Tamper review: expectations hash, script hash, and mismatch behavior.
- Scoring review: independent sanity checks for 100%, 0%, WARN half-credit,
  INFO exclusion, manual exclusion, and CRITICAL blocker cap.
- Status: `trusted`, `provisional`, or `blocked`, with open issues.

Failure handling:
- Coverage, threshold, scoring, hash, Condition, or CRITICAL downgrade bugs
  return to instrumentation before a trusted audit run.
- A check with false PASS risk marks the corresponding expectation untrusted
  until fixed; if grade or CRITICAL status could change, set script review status
  to `blocked`.
- Manual checks disguised as automated coverage fail the self-review.
- Hash mismatch requires regeneration or explicit user override recorded in
  `state.md`.
- Run one review round by default. Run a second round only for grade-changing,
  CRITICAL, scope-changing, hash, coverage, or scoring integrity issues. Stop
  after two rounds unless the user explicitly authorizes more.

Update `{audit_dir}/state.md` with `script_review.status`, `rounds`,
`AUDIT_SCRIPT_REVIEW.md`, current hashes, open issues, and inherited
provisional status from commitment review if applicable.

## Output Artifacts

**Primary**: `{audit_dir}/audit.sh` (or equivalent executable)

Properties:
- Executable (`chmod +x`)
- Passes shellcheck / equivalent lint
- Contains all check functions or documented INFO stubs
- Embeds tamper-detection hashes
- Supports `--dry-run` flag
- Creates `{audit_dir}/reports/` on first run

**Secondary**: `{audit_dir}/reports/` directory (created by script or pre-created)

**Audit-of-audit**:
- `{audit_dir}/AUDIT_SCRIPT_REVIEW.md`
- `{audit_dir}/state.md` updated with `script_review.status` and open issues

## Gate 2 Exit Checklist

All items must pass before proceeding to Phase 3.

- [ ] Commitment mining self-review handoff checked; no `blocked` commitment review
- [ ] Audit script exists at `{audit_dir}/audit.sh` (or equivalent)
- [ ] Script is executable (`chmod +x` applied)
- [ ] Passes shellcheck or equivalent lint with zero errors
- [ ] Automated coverage ratio >= 95% (manual/INFO stubs do not count)
- [ ] Manual-only or INFO stubs are listed as documented gaps with reasons
- [ ] Coverage stats embedded in script header
- [ ] `--dry-run` completes without unhandled errors
- [ ] Every check function handles inaccessible targets without crashing
- [ ] EXPECTATIONS_HASH embedded and verification function present
- [ ] SCRIPT_HASH embedded in header
- [ ] Report output directory exists or script creates it at runtime
- [ ] Scoring engine implements the full formula from `references/scoring-formula.md`
- [ ] CRITICAL blocker rule implemented (any CRITICAL FAIL caps grade at C)
- [ ] Conditional severity evaluation implemented for all Condition fields
- [ ] Report generation follows `references/report-templates.md` format
- [ ] All check functions produce output in both normal and dry-run modes
- [ ] `{audit_dir}/AUDIT_SCRIPT_REVIEW.md` produced and recorded in `state.md`
- [ ] Script review status is `trusted`, or `provisional` with explicit user acknowledgement
- [ ] No unresolved script review issue can change score, grade, CRITICAL blocker status, or expectation scope
- [ ] Audit-of-audit recursion limit respected (maximum two rounds unless explicitly overridden)
