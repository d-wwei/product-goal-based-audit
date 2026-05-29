# Phase 5: Diagnose — Root Cause Identification

## Purpose

Transform the raw list of failures and deep concerns from Phases 3 and 4 into
a structured diagnosis: what is actually broken, why, and in what order to fix it.

Without diagnosis, fix efforts scatter across symptoms. A system with 8 FAILs
might have 2 root causes — fixing those 2 resolves the other 6 automatically.
This phase finds those root causes.

## Inputs

- Phase 3 audit report (FAIL/WARN results with scores), only if `trusted` or
  explicitly accepted as `provisional`
- `{audit_dir}/AUDIT_RESULT_REVIEW.md` and `{audit_dir}/state.md`
- Phase 4 deep dive analysis ("Surface PASS, Deep Concern" + causal chains)
- Expert finding matrix and disagreement ledger from Phases 3-4, if present
- EXPECTATIONS.md with causal_upstream/causal_downstream metadata
- Audit script output (raw data for investigation queries)
- `references/audit-of-audit.md` (report trust status and evidence rules)

## Steps

### Step 0: Enforce Report Trust Boundary

Load `references/audit-of-audit.md`, `{audit_dir}/state.md`, and
`{audit_dir}/AUDIT_RESULT_REVIEW.md` before collecting findings.

- If `latest_report_status = trusted`, proceed.
- If `latest_report_status = provisional`, ask the user to explicitly accept
  the recorded risks for diagnosis and write that acceptance to `state.md` under
  `explicit_provisional_acceptance.diagnose`. Diagnosis output must keep the
  provisional caveats attached to affected classifications and priorities.
- If `latest_report_status = blocked`, stop. Return to Phase 2, Phase 3, or
  Phase 4 to resolve the blocking issue before diagnosing product causes.

Only use evidence that is confirmed, complemented, unique with sufficient
evidence, or adjudicated after conflict. Unsupported expert findings and
unsupported recommendations may be listed as investigation leads, but they must
not become root causes, priorities, or fix-chain inputs.

### Step 1: Collect All Findings

Gather every item that needs attention into a single working list:

| Source | What to collect |
|--------|----------------|
| Phase 3 | All FAIL expectations |
| Phase 3 | All WARN expectations |
| Phase 3 | Expert role findings marked confirmed, complemented, adjudicated-conflicted, or evidence-supported unique |
| Phase 4 | All "Surface PASS, Deep Concern" expectations |
| Phase 4 | All causal chain observations |
| Phase 4 | All adjudicated expert disagreements |

Each item enters diagnosis with its expectation ID, current result (FAIL/WARN/PASS),
severity, role attribution, confidence, cross-check status, and any deep dive
annotations.

Do not collect:
- Results from a `blocked` report.
- Unsupported expert findings as diagnosis facts.
- Recommendations that do not trace to FAIL, WARN, weak-evidence PASS, Deep
  Concern, or an explicitly recorded evidence gap.
- Weak-evidence PASS items that Phase 4 cleared with strong evidence.

### Step 2: Build Causal Graph

Construct a directed graph from the causal metadata:

- **Nodes** = expectations that are FAIL, WARN, or Deep Concern
- **Edges** = `causal_upstream` / `causal_downstream` relationships from expectation metadata
  plus role-supported causal links from the expert finding matrix
- **Direction** = upstream → downstream (cause → effect)

Identify **root nodes**: expectations with no upstream dependency that is also
failing or flagged. These are candidate root causes.

Identify **leaf nodes**: expectations with no downstream dependency. These are
terminal symptoms.

Identify **bridge nodes**: expectations that are both caused by an upstream failure
AND cause downstream failures. Fixing a bridge can break the propagation chain
even if the true root is not yet fixed.

Present the graph in text form:
```
E-301 (Session Lifecycle) [FAIL — root]
  └→ E-501 (Compilation Pipeline) [FAIL — downstream]
       ├→ E-601 (Output Artifacts) [FAIL — downstream]
       └→ E-701 (Knowledge Graph Update) [FAIL — downstream]

E-201 (API Response Time) [Deep Concern — independent]
  (no causal links to other failures)
```

### Step 3: Classify Each Finding

Apply a 5-way classification to every finding. The classification determines
investigation strategy and fix approach.

| Classification | Signal | Typical Investigation |
|---------------|--------|----------------------|
| `never_worked` | total = 0, no history of success | Feature flag off, config missing, code path not wired, dead import |
| `regressed` | total > 0 but recent = 0 | `git log` for breaking changes in the relevant timeframe |
| `degrading` | trend declining toward threshold | Recent commits, load changes, resource limits, dependency upgrades |
| `data_quality` | metric PASS but data unhealthy | Data distribution patterns, cleanup + code fix needed |
| `false_pass` | PASS but downstream all FAIL | Threshold too lenient, wrong metric measured, needs tightening |

**Classification rules**:
- If the expectation has never produced a single successful data point → `never_worked`
- If historical data shows it once worked but recent data is zero → `regressed`
- If trend_query shows declining values → `degrading`
- If Phase 4 flagged it as "Surface PASS, Deep Concern" → `data_quality` or `false_pass`
- If PASS but all causal_downstream expectations are FAIL → `false_pass`
- If expert roles disagree and evidence is not decisive → keep the classification
  provisional and mark confidence `medium` or `low`

### Step 4: Assign Priorities

Every finding gets a priority level. Priority determines fix order in Phase 6.

| Priority | Criteria | Examples |
|----------|----------|---------|
| **P0** | Root cause in causal graph — fixing this cascades to fix downstream problems | Session lifecycle failure causing 4 downstream FAILs |
| **P1** | CRITICAL FAIL with no upstream cause (independent critical failure) | Security header missing, no causal link to other failures |
| **P2** | HIGH FAIL, or PASS with deep structural issue (data_quality/false_pass) | API latency degrading, knowledge graph structurally empty |
| **P3** | WARN items, data quality issues, medium-severity findings | Test coverage declining, minor config drift |
| **P4** | LOW FAIL, cosmetic issues, documentation gaps | Missing changelog entry, non-critical log format |

**Priority assignment rules**:
- A finding that is a root cause in the causal graph is always P0
- CRITICAL FAIL without upstream cause is always P1 (even if it has no downstream)
- `false_pass` classification raises priority by one level (a MEDIUM false_pass → P2)
- Multiple findings sharing a root cause inherit the root's priority for grouping

### Step 5: Identify Fix-Chains

Map which problems share a root cause. A fix-chain is a group of findings
where fixing the root cause is expected to resolve all downstream items.

Format:
```
Fix-Chain A: Session Lifecycle (P0)
  Root cause: "Session lifecycle manager does not call stop handler on abnormal exit"
  Classification: regressed
  Downstream effects (auto-resolve expected):
    - E-501: Compilation not triggered (FAIL)
    - E-601: Output artifacts missing (FAIL)
    - E-701: Knowledge graph stale (FAIL)
    - E-801: Observability gaps in session metrics (WARN)
  Fix the root → 4 downstream issues resolve automatically

Fix-Chain B: API Performance (P2)
  Root cause: "Connection pool exhaustion under concurrent load"
  Classification: degrading
  Downstream effects:
    - E-202: Timeout rate increasing (Deep Concern)
  Fix the root → 1 downstream issue resolves

Independent: E-701 (P1)
  "Security headers not configured"
  Classification: never_worked
  No upstream or downstream links. Must be fixed independently.
```

**Count the leverage**: A P0 root cause that resolves 4 downstream issues
is higher-leverage than 4 independent P2 fixes. Report this explicitly:
"Fixing 2 root causes addresses 7 of 11 total findings."

### Step 6: Present Diagnosis

Present the complete diagnosis to the user with:

1. **Causal graph** (text-based tree from Step 2)
2. **Classification table** (expectation ID, classification, evidence)
3. **Priority list** (P0 through P4, grouped by fix-chain)
4. **Leverage summary**: "N root causes explain M total findings"
5. **Question to user**: "Does this diagnosis match your understanding?
   Are there root causes I may have missed or misidentified?"

Do not proceed to Phase 6 until the user confirms the diagnosis makes sense.
If the user disagrees with a classification or priority, adjust before continuing.

When expert roles disagree, present the disagreement instead of forcing a false
consensus. A diagnosis can proceed with a provisional classification only if the
uncertainty is recorded and the fix prompt includes verification that resolves it.
If the source report is provisional, the diagnosis must state which findings,
classifications, priorities, or causal links depend on provisional evidence.

## Output Artifacts

1. **Causal graph** — text-based directed graph of failures and their relationships
2. **Classification table** — every finding with its 5-way classification and evidence
3. **Prioritized fix list** — P0 through P4 with fix-chain grouping
4. **Leverage summary** — how many findings each root cause explains
5. **Role attribution and confidence** — which role raised or confirmed each finding
6. **Open disagreement list** — unresolved conflicts that affect priority or fix design
7. **Trust boundary note** — whether the diagnosis used a trusted report or an
   explicitly accepted provisional report, with residual audit-of-audit risks

## Gate 5 Exit Checklist

- [ ] `state.md` and `AUDIT_RESULT_REVIEW.md` were checked before diagnosis
- [ ] Diagnosis used a `trusted` report, or explicit provisional acceptance was recorded
- [ ] No `blocked` report was used
- [ ] Unsupported expert findings were excluded from root causes, priorities, and fix-chains
- [ ] Every FAIL, WARN, and Deep Concern finding has a classification
  (never_worked / regressed / degrading / data_quality / false_pass)
- [ ] Causal graph documented (even if it is a simple linear chain or single node)
- [ ] Priorities assigned: P0 through P4 for every finding
- [ ] CRITICAL root-cause failures with downstream leverage are P0; independent CRITICAL failures may be P1 and are explicitly marked independent
- [ ] Fix-chains mapped: which downstream problems share each root cause
- [ ] Leverage summary computed: "N root causes → M total findings"
- [ ] Provisional classifications and residual audit-of-audit risks are explicitly marked
- [ ] User reviewed the diagnosis and confirmed (or adjustments made per feedback)
