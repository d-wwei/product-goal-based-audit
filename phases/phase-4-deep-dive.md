# Phase 4: Deep Dive — Beyond PASS/FAIL

## Purpose

Surface scores lie. A system can score B (86%) while having 76% session failures,
a compilation pipeline that ran once ever, and a knowledge graph with 139 nodes and 1 edge.

This phase applies the 5-check deep dive framework to every expectation with
Deep Dive Metadata, with priority on PASS expectations — they are the ones hiding problems.
FAIL expectations are already visible; PASS expectations with unhealthy internals are the
high-value findings that justify this entire skill's existence.

## Inputs

- Scored audit report from Phase 3 (all expectation results: PASS/WARN/FAIL)
- EXPECTATIONS.md with Deep Dive Metadata per expectation
- Phase 3 expert finding matrix and disagreement ledger, if present
- `references/deep-dive-framework.md` (5-check framework)
- `references/multi-agent-orchestration.md` (duplicate review and disagreement handling)

## Steps

### Step 1: Load Framework

Read `references/deep-dive-framework.md`. This defines the 5 checks, red flags,
and query patterns by project type. Do not proceed without reading it.

### Step 2: Prioritize Expectations for Deep Dive

Sort expectations into two groups, in this order:

1. **PASS expectations with Deep Dive Metadata** — analyze these first.
   These are the dangerous ones: they passed the threshold check, so no alarm fired,
   but the data underneath may be rotten.

2. **FAIL/WARN expectations with Deep Dive Metadata** — analyze second.
   These already have a visible problem, but deep dive reveals root cause and severity.

3. **Expert concerns and disagreements** — analyze third unless they involve
   CRITICAL expectations, in which case analyze them with the first group.

Skip expectations without Deep Dive Metadata only when no role raised a concern.
If a role flagged a concern without metadata, document the missing metadata and
perform the most relevant role-specific check from `references/expert-role-taxonomy.md`.

### Step 3: Run the 5-Check Framework

For each expectation with Deep Dive Metadata, execute the applicable checks.
Not every expectation will have all 5 metadata fields — run what is available.
At least one check must be performed per expectation.

#### Check 1: Distribution

Execute `distribution_query` from the expectation's Deep Dive Metadata.

**Question**: Is data evenly spread, or concentrated in one batch/day/type?

**Red flags**:
- >50% of data from a single day → batch artifact, not organic activity
- All timestamps within a narrow window → bulk import disguised as real usage
- Only 1-2 categories in what should be diverse data → feature only partially working

**Example finding**:
```
E-501: Compilation Pipeline — PASS (surface)
  [Distribution] 87% of successful runs from single 2-hour window on March 3.
  Only 2 of 14 expected source types ever compiled.
```

#### Check 2: Trend

Execute `trend_query` from the expectation's Deep Dive Metadata.

**Question**: Is this metric improving, stable, or declining over time?

**Red flags**:
- PASS but declining → will become FAIL soon without intervention
- No data in recent period → feature may have stopped working entirely
- Oscillating between PASS and FAIL → unstable system, fragile threshold
- Flat trend at exactly the threshold boundary → one bad day away from FAIL

**Example finding**:
```
E-201: API Response Time — PASS (surface)
  [Trend] p99 latency: 180ms → 220ms → 310ms over last 3 weeks.
  Threshold is 500ms. At current rate, will breach in ~2 weeks.
```

#### Check 3: Ratio

Execute `ratio_check` from the expectation's Deep Dive Metadata.

**Question**: Do related metrics have a reasonable ratio to each other?

**Red flags**:
- 139 entities / 1 fact → graph has nodes but no edges (structurally empty)
- 4 syncs / 533 observations → 0.7% sync rate (pipeline barely running)
- 10,000 requests / 0 errors → suspiciously perfect over a long window
- 500 started / 3 completed → 99.4% drop-off rate

**Example finding**:
```
E-401: Knowledge Graph Population — PASS (surface, count > 0)
  [Ratio] 139 entities / 1 relationship. Entity-to-relationship ratio is 139:1.
  A healthy graph has ratio 1:3 to 1:10. This graph is structurally empty.
```

#### Check 4: Status Distribution

For expectations on entities with status/state fields, group by status.
This check may not have explicit metadata — derive it from the measurement query
by adding a GROUP BY on the status column.

**Red flags**:
- completed=1%, interrupted=99% → chronic failure to finish work
- Only one status value ever used → lifecycle enum is cosmetic, not functional
- pending=95%, processing=5% → bottleneck or stall
- No items in terminal state → nothing is completing

**Example finding**:
```
E-301: Session Lifecycle — PASS (surface, sessions exist)
  [Status] completed=24%, interrupted=76%. 3 out of 4 sessions never finish.
  The "PASS" means sessions start. It does not mean they succeed.
```

#### Check 5: Causal Chain Trace

Using `causal_upstream` and `causal_downstream` links from Deep Dive Metadata:

1. For each FAIL expectation, trace upstream — if upstream also FAILs, it is
   the more likely root cause. Continue until finding a FAIL with no failed upstream.
2. For each PASS expectation, check downstream — if a PASS has all downstream
   expectations FAILing, the PASS check is not measuring what matters.
   This is a **false PASS**: the measurement is too lenient or misaligned.
3. Group chains: a root cause FAIL with N downstream FAILs is one problem, not N+1.

**Red flags**:
- Upstream PASS but all downstream FAIL → upstream is a false PASS (measurement gap)
- Long chain of FAILs → systemic/infrastructure issue, not isolated bug
- FAIL with all upstream PASS → this IS the root cause, not a symptom

**Example finding**:
```
E-501: Compilation Pipeline — FAIL (root cause)
  [Causal] Upstream E-401 (source data) = PASS. Upstream E-301 (session lifecycle) = FAIL.
  Downstream E-601 (output artifacts) = FAIL, E-701 (knowledge graph update) = FAIL.
  Root: E-301 session lifecycle failure prevents compilation from triggering.
  E-601 and E-701 are downstream symptoms, not independent problems.
```

### Step 4: Classify Findings

Sort all deep dive results into two categories:

#### Category A: Surface PASS, Deep Concern

Expectations that passed the threshold check but show problems on deep analysis.
These are the highest-value findings — they would be invisible without this phase.

Format:
```
E-{id}: {Name} — PASS (surface)
  [{Check}] {Finding}
  [{Check}] {Finding}
  ASSESSMENT: {Why this matters, projected timeline to failure if applicable}
```

#### Category B: Confirmed Failure with Root Cause

FAIL expectations with causal explanation from the deep dive.
Group by causal chain — do not list downstream symptoms as independent failures.

Format:
```
Root: E-{id} ({Name}) — FAIL
  [{Check}] {Root cause evidence}
  Downstream: E-{id} ({Name}) — FAIL (explained by root)
  Downstream: E-{id} ({Name}) — FAIL (explained by root)
  ROOT CAUSE: {One-sentence root cause statement}
```

#### Category C: Expert Disagreement Requiring Adjudication

Role findings that conflict on severity, interpretation, evidence quality, or
whether a PASS is trustworthy.

Format:
```
E-{id}: {Name}
  Roles: {Role A} vs {Role B}
  Disagreement: {what differs}
  Evidence A: {path/query/result}
  Evidence B: {path/query/result}
  Adjudication: {decision and why}
  Confidence: high | medium | low
```

### Step 5: Present Findings

Show the deep dive results to the user. Structure the presentation as:

1. **Surface PASS, Deep Concern summary** — count and list. Lead with these.
   Emphasize: "These expectations passed the audit but are unhealthy."

2. **Confirmed Failures with Root Cause** — grouped by causal chain.
   Emphasize: "N failures trace to M root causes."

3. **Expert disagreement ledger** — show conflicts, adjudication, and confidence.

4. **Expectations with no deep dive concerns** — brief list for completeness.

5. **Overall assessment**: Does the deep dive change the effective picture?
   Example: "Surface score is B (82%). After deep dive, 4 of 12 PASS expectations
   show structural concerns. Effective health is closer to C."

## Output Artifacts

1. **Deep dive analysis** appended to or alongside the Phase 3 audit report
2. **Per-expectation deep analysis** with check results and red flag annotations
3. **"Surface PASS, Deep Concern" summary** — the headline finding list
4. **Causal chain map** — text-based graph of root causes and downstream symptoms
5. **Expert disagreement ledger** — conflicts and adjudication from role passes

## Gate 4 Exit Checklist

- [ ] `references/deep-dive-framework.md` was read before starting
- [ ] PASS expectations analyzed before FAIL expectations
- [ ] Deep dive performed on ALL expectations with Deep Dive Metadata
- [ ] At least one check (distribution/trend/ratio/status/causal) executed per expectation
- [ ] "Surface PASS, Deep Concern" findings listed as a separate category
- [ ] Causal chains documented where causal_upstream/causal_downstream metadata exists
- [ ] Findings that contradict surface scores are explicitly highlighted to user
- [ ] No expectation with Deep Dive Metadata was skipped without documented reason
