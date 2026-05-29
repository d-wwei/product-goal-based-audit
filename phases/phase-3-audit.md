# Phase 3: Audit — Run and Score

## Purpose

Execute the audit script generated in Phase 2, validate the report output,
evaluate the CRITICAL blocker rule and conditional severities, and present
scored results to the user. This phase transforms measurements into a graded
assessment with actionable structure.

## Inputs

- `{audit_dir}/audit.sh` (or equivalent, output of Phase 2)
- `{audit_dir}/EXPECTATIONS.md` (output of Phase 1)
- `{audit_dir}/AUDIT_SCRIPT_REVIEW.md` and `{audit_dir}/state.md` (Phase 2 audit-of-audit handoff)
- `references/audit-of-audit.md` (result review, report status, recursion limits)
- `references/scoring-formula.md` (grade bands, CRITICAL blocker rule, display format)
- `references/report-templates.md` (required report sections)
- `references/expert-role-taxonomy.md` (active role packets from Phase 1)
- `references/multi-agent-orchestration.md` (independent role passes and synthesis)

## Steps

### Step 1: Pre-Flight Check

Before executing the audit script, verify all prerequisites:

1. **Script exists and is executable**:
   ```bash
   test -x "{audit_dir}/audit.sh" || { echo "ABORT: Audit script not found or not executable"; exit 1; }
   ```

2. **Audit script self-review status**:
   - Load `{audit_dir}/AUDIT_SCRIPT_REVIEW.md` and `{audit_dir}/state.md`.
   - If `script_review.status = blocked`, do not run a trusted audit. Return to
     Phase 2 and fix the instrumentation.
   - If `script_review.status = provisional`, the run may proceed only as a
     provisional audit. Record that the resulting report cannot drive diagnosis
     or prescriptions without explicit user acknowledgement.
   - If the review artifact is missing, treat the script as `blocked` until the
     Phase 2 audit script self-review is performed.

3. **EXPECTATIONS.md hash verification** (tamper detection):
   ```bash
   expected_hash=$(grep 'EXPECTATIONS_HASH:' "{audit_dir}/audit.sh" | awk '{print $NF}')
   current_hash="sha256:$(sha256sum "{audit_dir}/EXPECTATIONS.md" | awk '{print $1}')"
   if [[ "$expected_hash" != "$current_hash" ]]; then
     echo "WARNING: EXPECTATIONS.md has changed since the audit script was generated."
     echo "  Expected: $expected_hash"
     echo "  Current:  $current_hash"
     echo "OPTIONS:"
     echo "  1. Re-run Phase 2 (instrument) to regenerate the script"
     echo "  2. Proceed with the current script (results may not match expectations)"
     # Ask user which option to take. Do not auto-proceed.
   fi
   ```

4. **Reports directory**:
   ```bash
   mkdir -p "{audit_dir}/reports"
   ```

5. **First-run detection**: Check if any previous reports exist in `{audit_dir}/reports/`.
   If this is a re-run, note the previous report path for potential comparison in Phase 7.

6. **Prerequisite tools**: Run a quick check that the tools required by the script
   are available (the script's dry-run does this, but a fast pre-flight avoids
   a full dry-run on every audit execution).

### Step 2: Execute Audit Script

Run the audit script and capture its output:

```bash
"{audit_dir}/audit.sh" 2>&1 | tee "{audit_dir}/reports/audit-run-$(date +%Y-%m-%d).log"
```

Monitor for:
- **Exit code**: 0 = completed successfully; non-zero = script error (not audit failures).
  A low audit score is NOT a script error — only infrastructure/runtime problems are.
- **Stderr output**: Capture separately for debugging. Warnings are acceptable;
  unhandled errors require investigation before trusting results.
- **Runtime duration**: Log how long the audit took. Unusually fast runs may indicate
  checks being skipped; unusually slow runs may indicate infrastructure problems.

If the script exits with a non-zero code:
1. Read the error output.
2. Determine if the failure is in the audit infrastructure (script bug, missing tool)
   or in the measured system (DB down, service unreachable).
3. Infrastructure failures: fix the script and re-run (return to Phase 2 if needed).
4. System failures: these are legitimate audit results — the system is not accessible.
   Relevant checks should show as FAIL with appropriate detail.

### Step 3: Validate Report Output

After the script completes, verify the report file:

1. **Report file exists**:
   ```bash
   test -f "{audit_dir}/reports/audit-{date}.md" || { echo "ERROR: Report file not generated"; exit 1; }
   ```

2. **Required sections present** (per `references/report-templates.md`):
   - [ ] Header block (Date, Project Type, Overall Score, Grade)
   - [ ] Executive Summary table (Total, Passing, Failing, Warnings, CRITICAL Failures, Coverage)
   - [ ] CRITICAL Failures section (present even if empty — should show "None" message)
   - [ ] CRITICAL Blocker Status line
   - [ ] All Results table (every expectation with ID, Severity, Score, Result, Metric Type)
   - [ ] Conditional Severity Notes section
   - [ ] Quality by Category breakdown
   - [ ] Conforming / Non-Conforming / Warning lists
   - [ ] Recommendations section

3. **Score and grade computed**:
   - Verify the score is a numeric percentage (0-100).
   - Verify the grade is one of: A, B, C, D, F.
   - Verify both raw and effective grades are present when they differ.

4. **All expectations accounted for**:
   - Count expectations in the All Results table.
   - Compare against `N_total` from EXPECTATIONS.md.
   - Any missing expectations indicate a script bug — flag for investigation.

### Step 4: Evaluate CRITICAL Blocker Rule

Per `references/scoring-formula.md`:

1. **Count CRITICAL FAILs**: Scan the All Results table for expectations where
   Severity = CRITICAL AND Result = FAIL.

2. **Apply the blocker rule**:
   ```
   if critical_fails > 0 AND raw_grade in [A, B]:
     effective_grade = C
     blocker_note = "due to {critical_fails} CRITICAL FAIL(s)"
   else:
     effective_grade = raw_grade
     blocker_note = ""
   ```

3. **Verify the script applied it correctly**: Cross-check the report's stated
   effective grade against your independent calculation. If they disagree,
   flag the discrepancy — the script has a scoring bug.

4. **Add blocker status to report** (if not already present):
   ```
   **CRITICAL Blocker Status**: BLOCKED — {N} critical failures must be resolved
   before Grade A/B is possible.
   ```
   Or:
   ```
   **CRITICAL Blocker Status**: CLEAR — no critical blockers.
   ```

### Step 5: Evaluate Conditional Severities

For each expectation that has a `Condition` field in `EXPECTATIONS.md`:

1. **Check if the script evaluated the condition**: Look for conditional severity
   notes in the report output.

2. **Verify the evaluation**:
   - Was the condition actually evaluated at runtime (not just defaulted)?
   - Was the correct severity applied based on the current context?
   - If the condition could not be evaluated, was the highest severity used as default?
   - Is `"[condition unevaluated]"` flagged where appropriate?

3. **Record adjustments**: For each conditional severity that was adjusted:
   ```
   E-{id}: Severity {original} -> {resolved} because {condition_evaluation_result}
   ```

4. **Recalculate score impact**: If conditional severities changed any weights,
   verify the final score reflects the resolved (not the static) severities.

### Step 6: Run Expert Panel Audit Passes

If Phase 1 recorded active audit roles, run role-specific audit passes after the
base script report exists. Load `references/expert-role-taxonomy.md` for role
packets and `references/multi-agent-orchestration.md` for cross-validation.

Execution rules:
- Run role passes as subagents when the runtime supports delegation.
- If subagents are unavailable, run sequential independent passes and keep each
  role's notes separate until synthesis.
- Give each role the same baseline packet: audit goal, project type,
  expectations, audit report path, relevant source paths, and known risk areas.
- Do not merge findings until all role passes have submitted initial findings.
- Duplicate-review CRITICAL expectations, ambiguous evidence, grade-changing
  findings, and document-only claims that cannot be executed.

Collect role outputs into:

```markdown
## Expert Finding Matrix

| Finding ID | Role | Expectation/Artifact | Claim | Evidence | Severity | Confidence |
|---|---|---|---|---|---|---|
| R-security-001 | Security | E-701 | ... | ... | CRITICAL | high |

## Disagreement Ledger

| Item | Roles | Disagreement | Evidence A | Evidence B | Adjudication |
|---|---|---|---|---|---|
```

Cross-validation status per finding:
- `confirmed`: independently supported by another role
- `complemented`: related finding changes scope or impact
- `conflicted`: disagreement on existence, severity, or interpretation
- `unique`: one role found it with sufficient evidence
- `unsupported`: insufficient or unreproducible evidence

### Step 7: Integrate Audit and Expert Findings

Create an integrated risk list ordered by:

1. CRITICAL blocker impact
2. Confirmed or complemented findings
3. Severity
4. Confidence
5. Causal leverage
6. Missing evidence on core promises

Do not let expert panel findings silently rewrite script results. Instead:
- If a role finds that a PASS expectation is unhealthy, mark it for Phase 4
  deep dive as "Surface PASS, Expert Concern."
- If a PASS has weak, stale, indirect, missing, or single-source evidence, mark
  it for Phase 4 as "Surface PASS, Deep Concern" even when no role raised it.
- If a role challenges severity, record the disagreement and adjudication.
- If a role identifies a missing expectation, add it to the coverage gap list
  and return to Phase 1 or Phase 2 if the gap affects scoring.
- If a role finding is `unsupported`, keep it in the evidence gap list but do
  not let it drive score, diagnosis, or recommendations until corroborated.

### Step 8: Audit Result Self-Review

Before the report can drive diagnosis or prescriptions, create
`{audit_dir}/AUDIT_RESULT_REVIEW.md`. Use `references/audit-of-audit.md` for
status definitions and recursion limits.

Review questions:
- Does every expectation from `EXPECTATIONS.md` appear exactly once in the
  results table or documented non-scorable list?
- Do executive summary totals match the raw result records?
- Can score, raw grade, effective grade, and CRITICAL blocker status be
  independently recalculated from the result table?
- Is the CRITICAL blocker rule correctly applied after conditional severities
  are resolved?
- Does every WARN, FAIL, INFO, expert finding, and recommendation cite evidence?
- Are expert findings classified as `confirmed`, `complemented`, `conflicted`,
  `unique`, or `unsupported`?
- Are PASS results with weak evidence added to the Phase 4 deep-dive candidates?
- Do recommended actions correspond to real FAIL, WARN, weak evidence PASS, or
  unresolved evidence gaps?
- Does the report clearly label confirmed findings separately from provisional
  or unsupported findings?

Required review sections:
- Consistency check: expectation count, result count, duplicate/missing IDs,
  summary totals, and raw-result source.
- Independent recomputation: earned points, possible points, score, raw grade,
  effective grade, and CRITICAL blocker state.
- Evidence sufficiency: unsupported conclusions, weak PASS evidence, and stale
  or inaccessible sources.
- Expert cross-validation: confirmed, complemented, conflicted, unique, and
  unsupported findings plus adjudication.
- Recommendation traceability: each recommendation mapped to a result or
  evidence gap.
- Unresolved risks and final `latest_report_status`: `trusted`, `provisional`,
  or `blocked`.

Failure handling:
- Score, grade, CRITICAL blocker, or summary inconsistency: fix report
  generation before using the grade.
- Missing expectation results: return to Phase 2 instrumentation.
- Unsupported grade-changing conclusion: mark the report `blocked`.
- Weak evidence PASS: mark report `provisional` unless the weak evidence cannot
  affect grade, CRITICAL status, scope, or recommendations; always send it to
  Phase 4.
- Expert conflict affecting severity, scope, or fix priority: record the
  adjudication before Phase 5.
- Run one result-review round by default. Run a second round only for
  grade-changing, CRITICAL, scope-changing, scoring, coverage, or trust-status
  issues. Stop after two rounds unless the user explicitly authorizes more.

Update `{audit_dir}/state.md` with `result_review.status`, `rounds`, report path,
weak-evidence PASS candidates, open issues, and `latest_report_status`.

### Step 9: Present Results to User

Display a structured summary:

```
## Audit Results — {Project Name}

**Date**: {YYYY-MM-DD}
**Score**: {score}% | **Grade**: {effective_grade}
**Audit Report Status**: {trusted | provisional | blocked}
{blocker_note if any}

### Summary
| Metric             | Value |
|--------------------|-------|
| Total Expectations | {N}   |
| PASS               | {N}   |
| WARN               | {N}   |
| FAIL               | {N}   |
| INFO (excluded)    | {N}   |
| CRITICAL FAILs     | {N}   |

### CRITICAL Failures
{list each CRITICAL FAIL with E-ID, expectation text, and measured result}
{or "None — no CRITICAL failures detected."}

### Conditional Severity Adjustments
{list each adjustment, or "None — no conditional severities in this audit."}

### Expert Panel Summary
{active roles, confirmed findings, conflicts, unsupported claims, open evidence gaps}

### Audit-of-Audit Summary
{script review status, result review status, weak-evidence PASS count, unresolved risks}

### Top Recommendations
{top 3-5 recommendations from the report, ordered by severity weight}
```

Then ask the user:

1. **Review the report**: Full report available at `{audit_dir}/reports/audit-{date}.md`.
2. **Next steps**:
   - Proceed to **Phase 4 (Deep Dive)** to analyze distributions, trends, and causality
     beyond surface PASS/FAIL?
   - Proceed directly to **Phase 5 (Diagnose)** only if the report is `trusted`,
     or if the user explicitly accepts a `provisional` report's recorded risks.
   - **Re-run** with different parameters or after making quick fixes?
   - **Stop here** if the audit grade is satisfactory?

## Output Artifacts

**Primary**: `{audit_dir}/reports/audit-{date}.md`

The report file following `references/report-templates.md` format, containing:
- Computed score and grade (raw + effective)
- All expectation results
- CRITICAL blocker evaluation
- Conditional severity notes
- Expert finding matrix and disagreement ledger when active roles exist
- Category breakdown
- Prioritized recommendations

**Secondary**: `{audit_dir}/reports/audit-run-{date}.log`

Raw script output log for debugging and traceability.

**Audit-of-audit**:
- `{audit_dir}/AUDIT_RESULT_REVIEW.md`
- `{audit_dir}/state.md` updated with `result_review.status`,
  `latest_report_status`, weak-evidence PASS candidates, and open issues

## Gate 3 Exit Checklist

All items must pass before proceeding to Phase 4 or later phases.

- [ ] Phase 2 script self-review exists and is not `blocked`
- [ ] Audit script executed without infrastructure errors (exit code 0)
- [ ] Report file generated at `{audit_dir}/reports/audit-{date}.md`
- [ ] Report contains all required sections per `references/report-templates.md`
- [ ] Score is a valid percentage (0-100) and grade is one of A/B/C/D/F
- [ ] Both raw and effective grades present (when they differ)
- [ ] All expectations from EXPECTATIONS.md accounted for in the report
- [ ] CRITICAL blocker rule evaluated:
  - [ ] If CRITICAL FAILs exist: effective grade capped at C and noted
  - [ ] If no CRITICAL FAILs: blocker status shows CLEAR
- [ ] Every CRITICAL FAIL highlighted in Executive Summary section
- [ ] Conditional severities evaluated (resolved or flagged as unevaluated)
- [ ] Conditional severity adjustments reflected in final score calculation
- [ ] EXPECTATIONS.md hash check passed (or user acknowledged mismatch)
- [ ] `{audit_dir}/AUDIT_RESULT_REVIEW.md` produced and recorded in `state.md`
- [ ] Report totals, score, grade, and CRITICAL blocker status independently recomputed
- [ ] Every unsupported or weak-evidence conclusion marked provisional or sent to Phase 4
- [ ] `latest_report_status` is `trusted`, or `provisional` with explicit acknowledgement before Phase 5/6
- [ ] No `blocked` report is used to drive diagnosis or prescriptions
- [ ] Audit-of-audit recursion limit respected (maximum two rounds unless explicitly overridden)
- [ ] User informed of results and asked about next steps
