# Phase 6: Prescribe — Generate Structured Fix Prompts

## Purpose

Transform the prioritized diagnosis from Phase 5 into concrete, executable fix prompts
with dependency ordering. Each fix prompt must be specific enough that an engineer
(or an AI agent) can execute it without asking clarifying questions.

Vague fix prompts are the most common failure mode of audit systems. "Fix the session
manager" is useless. "In `src/services/session-manager.ts`, the `handleSessionStop()`
function at line ~145 does not call the cleanup handler on abnormal exit — add a
try/finally block that calls `this.cleanup()` and verify with
`grep 'cleanup' logs/session.log | tail -5`" is actionable.

## Inputs

- Phase 5 diagnosis (causal graph, classifications, priorities, fix-chains),
  generated from a `trusted` report or explicitly accepted `provisional` report
- `{audit_dir}/AUDIT_RESULT_REVIEW.md` and `{audit_dir}/state.md`
- EXPECTATIONS.md with measurement queries and thresholds
- `references/fix-dependency-graph.md` (dependency schema and topological sort)
- `references/audit-of-audit.md` (report trust status and evidence rules)
- Expert finding matrix, role attribution, and disagreement ledger from Phases 3-5
- Audit script and raw output (for current data values)
- Project source code (for investigation paths)

## Steps

### Step 0: Enforce Prescription Trust Boundary

Load `references/audit-of-audit.md`, `{audit_dir}/state.md`, and the Phase 5
diagnosis before generating fix prompts.

- If `latest_report_status = trusted`, proceed.
- If `latest_report_status = provisional`, proceed only if the user explicitly
  accepted provisional use for prescriptions and `state.md` records
  `explicit_provisional_acceptance.prescribe = true`.
- If `latest_report_status = blocked`, stop. A blocked report cannot drive fix
  prompts because it may encode wrong priorities, wrong root causes, or wrong
  measurement targets.

Each fix prompt must trace to trusted diagnosis evidence. Provisional findings
may be included only when the prompt also contains verification that resolves
the uncertainty. Unsupported findings remain investigation notes, not prescribed
fixes.

### Step 1: Load Dependency Framework

Read `references/fix-dependency-graph.md`. This defines the fix prompt dependency
schema (`depends_on`, `conflicts_with`), topological sort algorithm, and conflict
resolution strategy. Do not proceed without reading it.

### Step 2: Generate Fix Prompts

For each diagnosed finding (from Phase 5, in priority order P0 → P4), generate
a structured fix prompt. Every fix prompt MUST contain all 6 sections, plus
Audit Evidence when expert-panel findings informed the diagnosis.

```markdown
## Fix-{NNN}: {Problem Name} — P{N} ({Severity})

### Current Data
{The specific query/command that was run AND its actual result.
Not "check the session count" — give the real number: "SELECT count(*) FROM sessions
WHERE status = 'completed' returned 3 out of 127 total sessions (2.4%)"}

### Audit Evidence
{Role-attributed evidence from the expert panel, if present.
Include confirming roles, conflicting roles, confidence, and adjudication.
Example: "Security and Engineering independently confirmed E-701. Architecture
disagreed on severity; adjudication kept CRITICAL because the auth path blocks
the core user promise."
If the source diagnosis is provisional, include the exact residual
audit-of-audit risk and how this fix's verification will resolve or contain it.}

### Target
{Quantitative target value with the specific threshold from EXPECTATIONS.md.
Not "make it work" — give a number: "completed session rate >= 80% (PASS threshold)
Current: 2.4%. Gap: 77.6 percentage points."}

### Investigation Path
1. {Specific source file path — e.g., "src/services/session-manager.ts"}
2. {Specific function/method — e.g., "handleSessionStop() around line ~145"}
3. {Log/config check — e.g., "grep 'stop.*handler' logs/session.log | tail -20"}
4. {Related test file — e.g., "tests/session-manager.test.ts, describe('abnormal exit')"}

### Fix Approach
{Concrete steps describing what to change and why. Not "fix the issue."
Example:
1. In handleSessionStop(), the catch block swallows the error without calling cleanup().
2. Wrap the session processing in try/finally, move cleanup() to the finally block.
3. Add error logging in the catch block so abnormal exits are visible.
4. Update the test in session-manager.test.ts to simulate abnormal exit and verify
   cleanup() is called.}

### Verification
{Exact command to run after the fix, with expected output.
Example:
  Command: node scripts/audit.sh && grep 'E-301' audit-report.md
  Expected: E-301 | PASS | completed_rate = 82% (was 2.4%)
  Rollback trigger: if completed_rate < 80% or any new FAIL appears in E-3xx range}

### Dependencies
- fix_id: Fix-{NNN}
- depends_on: [Fix-{XXX}, ...] or none
- conflicts_with: [Fix-{ZZZ}, ...] or none
- reason: "{Why each dependency or conflict exists}"
```

#### Red Lines for Fix Prompts

A fix prompt is **rejected** (must be rewritten) if any of these apply:

| Section | Rejection Trigger |
|---------|-------------------|
| Current Data | No actual query result — just "check the metric" |
| Current Data | No specific numbers — just "it's failing" |
| Investigation Path | No file paths — just "look at the session code" |
| Investigation Path | Fewer than 2 specific locations listed |
| Target | No number — just "make it work" or "should pass" |
| Target | Number present but no reference to EXPECTATIONS.md threshold |
| Fix Approach | Fewer than 2 concrete steps |
| Fix Approach | Steps are vague — "fix the bug", "update the config" |
| Verification | No runnable command |
| Verification | No expected output described |
| Dependencies | Section missing entirely |

### Step 3: Build Dependency Graph

After all fix prompts are generated, collect dependency metadata and build the
execution graph per `references/fix-dependency-graph.md`:

1. **Collect**: Gather all `depends_on` and `conflicts_with` declarations
2. **Build directed graph**: Edge from dependency → dependent fix
3. **Detect cycles**: If any fix transitively depends on itself, report:
   `"Circular dependency detected between [Fix-NNN, Fix-MMM, ...]. Manual resolution required."`
   Do not proceed with scheduling until cycles are resolved.
4. **Assign rounds via topological sort**:
   - Round 1: All fixes with zero unresolved dependencies (parallel-safe)
   - Round 2: All fixes whose dependencies are entirely in Round 1
   - Round N: All fixes whose dependencies are entirely in Rounds 1 through N-1
   - Continue until all fixes are assigned

### Step 4: Resolve Conflicts

When two fixes declare `conflicts_with` each other (they touch the same files):

1. They **cannot run in parallel** even if assigned to the same round
2. **Higher-priority fix executes first** (CRITICAL > HIGH > MEDIUM > LOW;
   ties broken by lower Fix-ID number)
3. **Lower-priority fix must adapt**: the agent re-reads affected files after
   the higher-priority fix completes, then re-generates the lower-priority patch
   against the updated code
4. **Document the resolution**:
   ```
   Conflict: Fix-002 <-> Fix-004 (both modify src/auth/middleware.ts)
   Resolution: Fix-002 (P1/CRITICAL) applied first.
               Fix-004 (P3/MEDIUM) re-generated against updated file.
   ```

### Step 5: Add Global Constraints

Append a constraints section that applies to ALL fix execution:

```markdown
## CONSTRAINTS

1. **Audit infrastructure is read-only**: Do NOT modify any file under the audit
   directory (scripts, EXPECTATIONS.md, report files). These are the measurement
   instruments — changing them invalidates the audit.

2. **Verify after each round**: Run the audit script after completing each round
   of fixes. Compare results against the previous round before proceeding.

3. **Regression priority**: If a fix introduces a new FAIL that was previously
   PASS, prioritize fixing the regression before continuing to the next round.
   A fix that creates a regression is a net negative.

4. **No silent changes**: Every file modification must be traceable to a specific
   Fix-ID. Unexplained changes invalidate the verification step.

5. **Tamper detection**: Before running verification, check that audit script and
   EXPECTATIONS.md hashes match their pre-fix values. If changed, WARN and ask
   user whether to proceed with new version or revert.

6. **Trust boundary**: Do not modify diagnosis, report, script, expectations, or
   audit-of-audit artifacts to make a fix look successful. If a fix reveals that
   an audit result was wrong, return to Phase 2 or Phase 3 and rerun the relevant
   self-review instead of editing the report by hand.
```

### Step 6: Generate Prescription Document

Assemble the complete prescription as a single document with these sections:

```markdown
# Prescription — {Project Name}

## Background
- Current score: {X}% | Grade: {G}
- Audit report status: {trusted | provisional}
- CRITICAL failures: {N}
- Total findings: {N} (from {M} root causes)
- Key insight from deep dive: {1-sentence summary}
- Residual audit-of-audit risks: {none | list provisional risks and required verification}

## Required Reading
- EXPECTATIONS.md (defines all thresholds and measurement methods)
- Latest audit report (current state baseline)

## Fix Prompts
{All fix prompts in execution order, grouped by round}

### Round 1 (no dependencies — parallel-safe)
- Fix-001: ...
- Fix-002: ...

### Round 2 (depends on Round 1)
- Fix-003: ...
- Fix-004: ... (conflict with Fix-003, apply sequentially)

### Round 3 (depends on Round 2)
- Fix-005: ...

## Execution Order Summary

| Round | Fixes | Dependencies | Conflicts | Notes |
|-------|-------|-------------|-----------|-------|
| 1 | Fix-001, Fix-002 | none | none | Parallel-safe |
| 2 | Fix-003, then Fix-004 | Fix-001 | Fix-003↔Fix-004 | Sequential within round |
| 3 | Fix-005 | Fix-003, Fix-004 | none | |

## Global Constraints
{From Step 5}

## Acceptance Criteria
- Target score: >= {X}% (Grade {G})
- CRITICAL failures: 0
- No regressions from pre-fix baseline
- All P0 and P1 fixes verified as effective
- Expert-panel disagreements resolved or explicitly accepted with verification evidence
```

## Output Artifacts

1. **Individual fix prompts** — one per finding, all 6 sections complete
2. **Dependency graph** — visual (text-based) representation of fix ordering
3. **Conflict resolution log** — how conflicting fixes were sequenced
4. **Role evidence trace** — which expert findings each fix addresses
5. **Complete prescription document** — all of the above assembled in execution order
6. **Trust trace** — report status, provisional acceptances, and unresolved
   audit-of-audit risks carried into verification

## Gate 6 Exit Checklist

- [ ] `state.md` and `AUDIT_RESULT_REVIEW.md` were checked before generating prescriptions
- [ ] Prescriptions used a `trusted` report, or explicit provisional prescription acceptance was recorded
- [ ] No `blocked` report or unsupported finding was used as a fix source
- [ ] Every diagnosed finding (from Phase 5) has a structured fix prompt
- [ ] All 6 sections present in every fix prompt (Current Data, Target, Investigation Path,
  Fix Approach, Verification, Dependencies)
- [ ] No section violates red lines (file paths present, numbers present, queries present)
- [ ] Dependency graph built and verified acyclic (or cycles flagged for manual resolution)
- [ ] Execution order specified with rounds via topological sort
- [ ] Conflict resolutions documented for all `conflicts_with` pairs
- [ ] Global constraints section present (audit infrastructure read-only, regression priority)
- [ ] Complete prescription document assembled with background, fix prompts, execution order,
  constraints, and acceptance criteria
- [ ] Provisional findings include verification that resolves or contains the recorded uncertainty
