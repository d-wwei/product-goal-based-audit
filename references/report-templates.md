# Report Templates — Phases 3 and 7

## Audit Report Template (Phase 3)

```markdown
# Audit Report

**Date**: YYYY-MM-DD
**Audit Period**: YYYY-MM-DD to YYYY-MM-DD
**Project Type**: [backend-service | frontend-app | cli-tool | sdk-library | data-pipeline]
**Commitment Scope**: [confirmed | provisional]
**Audit Report Status**: [trusted | provisional | blocked]
**Overall Score**: [raw]% (effective: [effective]%)
**Grade**: [A | B | C | D | F]

## Executive Summary

| Metric              | Value       |
| ------------------- | ----------- |
| Total Expectations  | [N]         |
| Passing             | [N]         |
| Failing             | [N]         |
| Warnings            | [N]         |
| CRITICAL Failures   | [N]         |
| Coverage            | [X]%        |
| Weak-Evidence PASS  | [N]         |
| Open Audit Issues   | [N]         |

## Scope Confirmation

| Field | Value |
| ----- | ----- |
| Commitment Review | `{audit_dir}/COMMITMENT_REVIEW.md` |
| Confirmation Status | [confirmed | provisional | pending] |
| Confirmed By | [user / role / not yet confirmed] |
| Confirmed At | [timestamp / not yet confirmed] |
| Provisional Caveats | [none / list] |

## Audit-of-Audit Review

| Layer | Artifact | Status | Open Issues |
| ----- | -------- | ------ | ----------- |
| Commitment Mining | `COMMITMENT_REVIEW.md` | [trusted | provisional | blocked] | [N/list] |
| Audit Script | `AUDIT_SCRIPT_REVIEW.md` | [trusted | provisional | blocked] | [N/list] |
| Audit Result | `AUDIT_RESULT_REVIEW.md` | [trusted | provisional | blocked] | [N/list] |

If any layer is `blocked`, the report must not drive diagnosis or
prescriptions. If any layer is `provisional`, diagnosis or prescriptions require
explicit user acknowledgement of the recorded risk.

## CRITICAL Failures

> This section is always present. If empty, display: "None. No CRITICAL failures detected."

| ID     | Expectation            | Metric Type | Result | Impact                  |
| ------ | ---------------------- | ----------- | ------ | ----------------------- |
| E-xxx  | [description]          | [type]      | FAIL   | [what this blocks/risks]|

**CRITICAL Blocker Status**: [BLOCKED — N critical failures must be resolved before Grade A is possible. | CLEAR — no critical blockers.]

## All Results

| ID     | Severity | Score | Result  | Metric Type    |
| ------ | -------- | ----- | ------- | -------------- |
| E-101  | CRITICAL | 0     | FAIL    | snapshot       |
| E-201  | HIGH     | 80    | WARN    | incremental    |
| E-301  | MEDIUM   | 100   | PASS    | cumulative     |
| ...    | ...      | ...   | ...     | ...            |

## Conditional Severity Notes

List any expectations whose severity was adjusted by project-type context:

- E-201: Severity raised from MEDIUM to HIGH (project type = backend-service, API response time is critical)
- E-1001: Severity lowered from HIGH to MEDIUM (project type = cli-tool, accessibility less weighted)

## Weak-Evidence PASS

List PASS results that are not clean enough to trust without Phase 4 deep dive:

| ID | Evidence Gap | Review Source | Phase 4 Action |
| -- | ------------ | ------------- | -------------- |
| E-xxx | [missing/stale/single-source/indirect evidence] | `AUDIT_RESULT_REVIEW.md` | deep-dive required |

## Expert Panel Summary

Display this section when Phase 1 selected active audit roles.

| Metric | Value |
| ------ | ----- |
| Active Roles | [Product, Architecture, Security, ...] |
| Role Findings | [N] |
| Confirmed by Duplicate Review | [N] |
| Conflicted | [N] |
| Unsupported/Dropped | [N] |
| Open Evidence Gaps | [N] |

## Expert Finding Matrix

| Finding ID | Role | Expectation/Artifact | Claim | Evidence | Severity | Confidence | Cross-check |
| ---------- | ---- | -------------------- | ----- | -------- | -------- | ---------- | ----------- |
| R-sec-001  | Security | E-701 | [claim] | [path/command/result] | CRITICAL | high | confirmed |

## Disagreement Ledger

| Item | Roles | Disagreement | Evidence A | Evidence B | Adjudication |
| ---- | ----- | ------------ | ---------- | ---------- | ------------ |
| E-201 severity | Product vs Performance | [summary] | [evidence] | [evidence] | [decision] |

## Daily Breakdown

| Date       | Commits | Lines Changed | Expectations Sampled | Pass Rate |
| ---------- | ------- | ------------- | -------------------- | --------- |
| YYYY-MM-DD | N       | N             | N                    | X%        |

## Quality by Category

| Category       | Expectations | Passing | Score |
| -------------- | ------------ | ------- | ----- |
| Security       | N            | N       | X%    |
| Performance    | N            | N       | X%    |
| Code Quality   | N            | N       | X%    |
| Testing        | N            | N       | X%    |

## Conforming / Non-Conforming / Warning

- **Conforming**: [list of passing expectation IDs]
- **Non-Conforming**: [list of failing expectation IDs]
- **Warning**: [list of warning expectation IDs]

## Recommendations

1. [Prioritized recommendation with expected impact]
2. [...]
```

---

## Comparison Report Template (Phase 7)

```markdown
# Comparison Report — Round [N]

**Previous Score**: [X]% ([Grade])
**Current Score**:  [Y]% ([Grade])
**Delta**: [+/-Z]%
**Previous Report Status**: [trusted | provisional | blocked]
**Current Report Status**: [trusted | provisional | blocked]

## Per-Expectation Delta

| ID     | Previous | Current | Status     |
| ------ | -------- | ------- | ---------- |
| E-101  | FAIL     | PASS    | FIXED      |
| E-201  | PASS     | FAIL    | REGRESSED  |
| E-301  | FAIL     | WARN    | IMPROVED   |
| E-401  | FAIL     | FAIL    | PERSISTENT |
| E-501  | PASS     | PASS    | UNCHANGED  |

## Regression Alerts

> REGRESSED expectations require immediate attention in the next fix round.

- **E-201** (HIGH): Was PASS, now FAIL. Likely caused by: [Fix-ID or change description].

## Expert Panel Delta

| Item | Previous | Current | Status |
| ---- | -------- | ------- | ------ |
| R-sec-001 | confirmed open | verified fixed | RESOLVED |
| E-201 severity dispute | conflicted | adjudicated | RESOLVED |
| E-501 evidence gap | open | open | PERSISTENT |

## Audit-of-Audit Delta

| Item | Previous | Current | Status |
| ---- | -------- | ------- | ------ |
| Commitment Review | [trusted/provisional/blocked] | [trusted/provisional/blocked] | [UNCHANGED/IMPROVED/REGRESSED] |
| Script Review | [trusted/provisional/blocked] | [trusted/provisional/blocked] | [UNCHANGED/IMPROVED/REGRESSED] |
| Result Review | [trusted/provisional/blocked] | [trusted/provisional/blocked] | [UNCHANGED/IMPROVED/REGRESSED] |
| Weak-Evidence PASS | [N] | [N] | [CLEARED/PERSISTENT/NEW] |
| Open Audit Issues | [N] | [N] | [CLEARED/PERSISTENT/NEW/ESCALATED] |

## Iteration History

Round  Score  Grade
  0    41.3%  D  ████░░░░░░
  1    78.6%  C  ████████░░
  2    93.1%  A  █████████░
  3   100.0%  A  ██████████

| Round | Date       | Score  | Grade | Fixed | Regressed | Net Change |
| ----- | ---------- | ------ | ----- | ----- | --------- | ---------- |
|   0   | YYYY-MM-DD | 41.3%  | D     |   -   |     -     |     -      |
|   1   | YYYY-MM-DD | 78.6%  | C     |  14   |     1     |   +13      |
|   2   | YYYY-MM-DD | 93.1%  | A     |   6   |     0     |    +6      |
|   3   | YYYY-MM-DD | 100.0% | A     |   2   |     0     |    +2      |

## Termination Rule Evaluation

| Rule          | Condition Met? | Detail                                        |
| ------------- | -------------- | --------------------------------------------- |
| SUCCESS       | YES            | Score 100% >= 90%, 0 CRITICAL, stable 2 rounds, current report trusted |
| ROLLBACK      | NO             | No consecutive drops                           |
| STABILITY     | NO             | Not 3 consecutive plateaus                     |
| MAX_ROUNDS    | NO             | Round 3 of 5                                   |
| USER_OVERRIDE | N/A            | No override requested                          |

**Decision**: EXIT — SUCCESS rule triggered.
```
