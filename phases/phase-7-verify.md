# Phase 7: Verify — Regression Audit with Iteration Bounds

## Purpose

Re-run the audit after fixes to measure actual improvement, detect regressions,
and determine whether to continue iterating or stop. This phase enforces the
iteration bounds that prevent unbounded fix cycles.

A fix round that improves 5 expectations but regresses 2 is a net +3, not a success.
Regressions are more urgent than persistent failures because they represent
newly broken functionality.

## Inputs

- Audit script (same as Phase 3 — must be unmodified)
- EXPECTATIONS.md (must be unmodified)
- Previous audit report(s) (baseline for comparison)
- `{audit_dir}/AUDIT_RESULT_REVIEW.md` and `{audit_dir}/state.md`
- Previous expert finding matrix and disagreement ledger, if present
- Iteration history (if this is Round 2+)
- `references/audit-of-audit.md` (trust status, recursion limits, open issue closure)
- `references/iteration-bounds.md` (5 termination rules)
- `references/report-templates.md` (comparison report format)

## Steps

### Step 1: Pre-Verification Checks

Before running the audit, verify the measurement instruments are untouched.

1. **Check audit script integrity**:
   - Compare current hash against the hash recorded at Phase 3
   - If changed: WARN — "Audit script modified since baseline. Results may not
     be comparable." Ask user: proceed with new version, or revert?

2. **Check EXPECTATIONS.md integrity**:
   - Compare current hash against the hash recorded at Phase 1/2
   - If changed: WARN — "EXPECTATIONS.md modified since baseline. Thresholds or
     expectations may have shifted." Ask user: proceed or revert?

3. **Check project state**:
   - Verify the project is in a runnable state (no build errors, dependencies installed)
   - If the audit script requires a running service, confirm it is up

4. **Check audit-of-audit state**:
   - Load `references/audit-of-audit.md`, `{audit_dir}/state.md`, and the latest
     `{audit_dir}/AUDIT_RESULT_REVIEW.md`.
   - If the prior baseline was `blocked`, do not verify product fixes as
     successful until the blocking audit issue has been resolved.
   - Carry forward all open commitment, script, and result review issues so the
     comparison report can show whether they were closed, persisted, or newly
     introduced.

If both hashes match, proceed silently. If either changed and user approves
the new version, record the new hash as the updated baseline and note the
change in the iteration history. If a hash changed, rerun the relevant
audit-of-audit layer before trusting the verification result.

### Step 2: Run Audit Script

Execute the same audit script used in Phase 3. Capture:
- Per-expectation results (PASS/WARN/FAIL with scores)
- Overall score and grade
- CRITICAL failure count
- Raw output for any expectations that changed status

This is a full re-audit, not a partial check. Every expectation is re-evaluated.

### Step 3: Generate Comparison Report

Load `references/report-templates.md` for the comparison report format.
Load the previous round's audit report as the baseline.

For each expectation, compare current result against previous result and classify:

| Status | Definition | Display Priority |
|--------|-----------|-----------------|
| **FIXED** | Was FAIL or WARN, now PASS | Normal |
| **REGRESSED** | Was PASS or WARN, now FAIL | **Elevated — display first** |
| **IMPROVED** | Was FAIL, now WARN (or WARN→PASS partial) | Normal |
| **PERSISTENT** | Same failing result as previous round | Normal |
| **UNCHANGED** | Same passing result as previous round | Low (list for completeness) |

Calculate net change:
```
net_change = count(FIXED) + count(IMPROVED) - count(REGRESSED)
score_delta = current_score - previous_score
```

Format the comparison report per `references/report-templates.md`:
- Per-expectation delta table
- Regression alerts section (REGRESSED items highlighted, with likely cause)
- Expert finding delta: resolved, still disputed, newly disputed, unsupported
- Score delta and grade change
- Audit-of-audit delta: closed, persistent, and new commitment/script/result
  review issues; previous and current `latest_report_status`

### Step 4: Check for Regressions

Regressions (PASS→FAIL or WARN→FAIL) require special handling:

1. **Identify**: List every REGRESSED expectation with its ID, severity, and
   the fix round that likely caused it (match against fix-IDs from Phase 6)

2. **Prioritize**: Regressions are MORE urgent than persistent failures.
   In the next fix round, address regressions before continuing with the
   remaining prescription items.

3. **Evaluate severity**:
   - If a CRITICAL expectation regressed → recommend partial or full revert
     of the responsible fix before continuing
   - If a non-critical expectation regressed → can be addressed in next round
     without revert, but must be fixed before declaring success

4. **Document**: For each regression, record:
   ```
   REGRESSED: E-{id} ({Name})
     Previous: PASS (score: {X})
     Current: FAIL (score: {Y})
     Likely cause: Fix-{NNN} modified {file} which affected {function}
     Recommendation: {revert Fix-NNN / address in next round / acceptable trade-off}
   ```

### Step 5: Update Iteration History

Append a new row to the iteration history table:

```
Round | Date       | Score  | Grade | Fixed | Regressed | Net Change
------+------------+--------+-------+-------+-----------+-----------
  0   | YYYY-MM-DD | 41.3%  | D     |   -   |     -     |     -
  1   | YYYY-MM-DD | 78.6%  | C     |  14   |     1     |   +13
  2   | YYYY-MM-DD | 93.1%  | A     |   6   |     0     |    +6
```

Generate ASCII trend visualization:
```
Round  Score  Grade
  0    41.3%  D  ████░░░░░░
  1    78.6%  C  ████████░░
  2    93.1%  A  █████████░
```

Each block represents 10%. Fill proportionally to score.

### Step 6: Verify Audit-of-Audit Closure

After the verification audit produces a current report, rerun the Phase 3 audit
result self-review for that report and update `{audit_dir}/AUDIT_RESULT_REVIEW.md`
and `{audit_dir}/state.md`.

Compare audit-of-audit state against the previous round:

| Status | Definition |
|--------|------------|
| **AOO_CLOSED** | An open commitment, script, or result review issue is now resolved |
| **AOO_PERSISTENT** | The same audit-of-audit issue remains open |
| **AOO_NEW** | The verification round introduced a new audit-of-audit issue |
| **AOO_ESCALATED** | An issue moved from provisional to blocked, or now affects grade, CRITICAL status, or scope |

Rules:
- Product score improvement does not count as final success while
  `latest_report_status` is `provisional` or `blocked`.
- If script or expectations hashes changed, rerun Phase 2 script self-review
  before comparing reports. A comparison across changed instruments is
  provisional unless the user explicitly accepts the new baseline.
- If deep dive cleared weak-evidence PASS items, remove them from
  `state.md`; if new weak-evidence PASS items appear, send them to Phase 4.
- If a verification report has inconsistent totals, wrong blocker status,
  unsupported recommendations, or missing expectations, mark it `blocked` and
  return to Phase 2 or Phase 3 before continuing the fix loop.

Add an audit-of-audit section to the comparison report:

```markdown
## Audit-of-Audit Delta

Previous report status: {trusted|provisional|blocked}
Current report status: {trusted|provisional|blocked}

| Issue | Previous | Current | Delta | Action |
|---|---|---|---|---|
| weak PASS E-201 | open | cleared | AOO_CLOSED | none |
| score recomputation | clear | mismatch | AOO_NEW | return to Phase 3 |
```

### Step 7: Evaluate Termination Rules

Load `references/iteration-bounds.md`. Evaluate the 5 termination rules **in order**.
First match wins — do not evaluate further rules after a match.

#### Rule 1: SUCCESS
- **Condition**: Score >= 90% AND 0 CRITICAL FAILs AND score stable (change <= +/-2%)
  for 2 consecutive rounds AND `latest_report_status = trusted` AND no open
  grade-changing or scope-changing audit-of-audit issues remain
- **Action**: Exit the audit-fix loop
- **Report**: "Audit passed. Grade {G} confirmed across 2 stable rounds.
  Final score: {X}%. {N} expectations evaluated, all CRITICAL items resolved."

#### Rule 2: ROLLBACK
- **Condition**: Score dropped for 2 consecutive rounds
  (Round N < Round N-1 < Round N-2)
- **Action**: STOP immediately. Do not attempt further fixes.
- **Report**: "Score declining: {Round N-2 score} → {Round N-1 score} → {Round N score}.
  Last fix rounds may have introduced net regressions. Recommend: revert to
  Round {N-2} state, re-audit, try a different fix approach."

#### Rule 3: STABILITY
- **Condition**: Score change <= +/-2% for 3 consecutive rounds, regardless of grade
- **Action**: Exit the loop
- **Report**: "Score plateaued at {X}% (Grade {G}) for 3 rounds. Remaining issues
  ({list}) may require architectural changes beyond automated fixes."

#### Rule 4: MAX_ROUNDS
- **Condition**: 5 rounds completed
- **Action**: Exit the loop
- **Report**: "Maximum 5 rounds reached. Current score: {X}% (Grade {G}).
  {N} issues remain unresolved: {list}. Recommend manual review."

#### Rule 5: USER_OVERRIDE
- **Condition**: User explicitly requests "continue beyond round 5" or
  "skip rollback check" or similar override
- **Constraint**: Must be an explicit user instruction. The agent MUST NOT
  auto-continue or auto-skip any termination rule.
- **Action**: Resume the loop with the overridden rule disabled. Log the override
  in the iteration history.

#### No Rule Triggered
- **Action**: Proceed to next round. Return to Phase 4 (Deep Dive) or Phase 5
  (Diagnose) depending on whether new deep dive analysis is needed. Return to
  Phase 2 or Phase 3 first if audit-of-audit issues block trust in the current
  report.
- **Report**: "Round {N} complete. Score: {X}% (Grade {G}), {net_change} net change.
  {M} issues remain. Proceeding to next round."
- **User confirmation**: Ask user to confirm before re-entering the cycle.
  Do not auto-proceed.

### Step 8: Present Results

Show the user a complete summary:

1. **Comparison report** — per-expectation delta table, score change, grade change
2. **Regression alerts** — any REGRESSED items with severity and recommendation
3. **Iteration history** — full table with ASCII trend chart
4. **Expert-panel delta** — whether confirmed findings, disagreements, and open
   evidence gaps were resolved
5. **Audit-of-audit delta** — previous/current report status, closed issues,
   persistent issues, and new or escalated self-review issues
6. **Termination evaluation** — which rule was evaluated and result:

```
| Rule          | Condition Met? | Detail                                  |
| ------------- | -------------- | --------------------------------------- |
| SUCCESS       | NO             | Score 78.6% < 90%                       |
| ROLLBACK      | NO             | No consecutive drops (first round)      |
| STABILITY     | NO             | Only 1 round of data                    |
| MAX_ROUNDS    | NO             | Round 1 of 5                            |
| USER_OVERRIDE | N/A            | No override requested                   |

Decision: CONTINUE — proceed to Round 2
```

7. **Next steps**: What happens next (continue to Phase 2/3/4/5, or exit with final report)

## Output Artifacts

1. **Current round audit report** — same format as Phase 3 output
2. **Comparison report** — per-expectation FIXED/REGRESSED/PERSISTENT/IMPROVED/UNCHANGED
3. **Regression analysis** — detailed breakdown of any regressions with likely causes
4. **Updated iteration history** — table with new row and ASCII trend
5. **Termination evaluation** — which rule applies and the resulting decision
6. **Updated audit-of-audit state** — current trusted/provisional/blocked status,
   weak-evidence PASS list, and closed/persistent/new self-review issues

## Gate 7 Exit Checklist

- [ ] Pre-verification checks passed (audit script and EXPECTATIONS.md integrity)
- [ ] `state.md`, `AUDIT_RESULT_REVIEW.md`, and `references/audit-of-audit.md` were checked
- [ ] Verification audit ran successfully (no script errors)
- [ ] Comparison report generated with per-expectation delta
  (FIXED / REGRESSED / PERSISTENT / IMPROVED / UNCHANGED)
- [ ] Comparison report includes audit-of-audit delta
  (AOO_CLOSED / AOO_PERSISTENT / AOO_NEW / AOO_ESCALATED)
- [ ] Regressions identified, highlighted, and prioritized above persistent failures
- [ ] Iteration history updated with new row (Round, Date, Score, Grade, Fixed, Regressed, Net)
- [ ] Current report result self-review reran after verification audit
- [ ] Product score and audit-of-audit open issues were both considered before declaring success
- [ ] Termination rule evaluated in order (SUCCESS → ROLLBACK → STABILITY → MAX_ROUNDS)
- [ ] Decision documented: EXIT (which rule) or CONTINUE (to which phase)
- [ ] User informed of results, regressions, and next steps
