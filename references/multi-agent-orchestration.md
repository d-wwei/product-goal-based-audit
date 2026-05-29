# Multi-Agent Audit Orchestration

Use this reference when the runtime supports subagents or independent delegated passes. If no subagent mechanism exists, simulate the same process sequentially by running role passes one at a time and preserving independent notes.

## Objectives

1. Broaden coverage by using specialist audit lenses.
2. Reduce single-agent blind spots through duplicate independent review.
3. Preserve disagreement as useful signal.
4. Produce one integrated report with evidence and confidence.

## Orchestration Flow

### Step 1: Select the Audit Panel

Load `references/expert-role-taxonomy.md`.

Inputs:
- User audit goal.
- Project type and secondary types.
- Available artifacts.
- Risk signals: CRITICAL expectations, public exposure, user data, production systems, regulated domain, revenue path, launch deadline.

Output:

```markdown
## Audit Panel

Audit goal: {goal}
Primary project type: {type}
Active roles: {roles}
Deferred roles: {role -> reason}
Duplicate-review targets: {E-ids or artifact paths}
Integration owner: {main auditor}
```

### Step 2: Assign Independent Passes

Each role receives an audit packet from the taxonomy reference. Role passes are independent:

- Do not share conclusions between role auditors before they submit initial findings.
- Share only source artifacts, scope, expectations, and output schema.
- Ask each role to separate evidence from inference.
- Ask each role to list missing evidence.

If multiple subagents can run in parallel, dispatch roles in parallel. If not, run them sequentially but keep each role's notes separate until synthesis.

### Step 3: Duplicate High-Risk Review

Use duplicate review when any condition applies:

- Expectation severity is CRITICAL.
- Finding would change the effective grade.
- Artifact is a requirement/spec/test plan with no executable system yet.
- Evidence is ambiguous.
- Role confidence is low or medium but impact is high.
- Two roles naturally overlap, such as security and architecture, product and test, reliability and performance.

Duplicate review patterns:

| Target | Reviewer A | Reviewer B | Why |
|---|---|---|---|
| Core requirement | Product | Test | Ensures promise is testable and covered |
| Architecture tradeoff | Architecture | Reliability or Security | Checks quality-attribute interaction |
| Auth/permissions | Security | Engineering | Checks both control intent and implementation |
| Performance promise | Performance | Reliability | Checks workload and operational impact |
| Data pipeline | Data | Reliability | Checks correctness plus freshness/recovery |
| UI journey | UX | Test | Checks usability plus acceptance coverage |

### Step 4: Collect Findings

Collect role outputs into a finding matrix:

| Finding ID | Role | Expectation/Artifact | Claim | Evidence | Severity | Confidence |
|---|---|---|---|---|---|---|
| R-security-001 | Security | E-701 | Auth bypass risk | file + line | CRITICAL | high |

Normalize only field names and severity spelling. Do not merge duplicate findings yet.

### Step 5: Cross-Validate

For each finding, classify cross-validation status:

| Status | Meaning | Action |
|---|---|---|
| `confirmed` | Another role independently found the same issue or stronger supporting evidence | Merge into one finding, keep all role evidence |
| `complemented` | Another role found a related issue that changes scope or impact | Link findings and update causal graph |
| `conflicted` | Roles disagree on existence, severity, or interpretation | Add to disagreement ledger |
| `unique` | Only one role found it and evidence is sufficient | Keep with role attribution |
| `unsupported` | Claim lacks evidence and cannot be reproduced | Drop or downgrade to open question |

### Step 6: Build Disagreement Ledger

Do not hide disagreement. Record it:

| Item | Roles | Disagreement | Evidence A | Evidence B | Adjudication |
|---|---|---|---|---|---|
| E-201 severity | Product vs Performance | Product says HIGH, Performance says CRITICAL | user promise | latency cliff data | CRITICAL if promise blocks core journey |

Adjudication criteria, in order:

1. Direct measurement beats inference.
2. Reproducible evidence beats one-time observation.
3. Current source beats stale documentation.
4. User-facing product promise raises impact.
5. CRITICAL-path dependency raises impact.
6. When evidence is tied, keep the higher severity but mark confidence medium.

### Step 7: Integrate Into Audit Report

The integrated audit report includes:

- Role coverage summary.
- Finding matrix.
- Confirmed findings.
- Surface PASS, Deep Concern findings.
- Disagreement ledger.
- Open evidence gaps.
- Role-specific recommendations.
- Integrated top risks ordered by severity, confidence, and causal leverage.

Summary format:

```markdown
## Expert Panel Summary

Active roles: Product, Architecture, Engineering, Test, Security, Reliability
Role findings: 31 total
Confirmed by duplicate review: 9
Conflicted: 3
Unsupported/dropped: 2
Open evidence gaps: 5

Top integrated risks:
1. ...
```

### Step 8: Preserve Traceability Through Diagnosis and Fixes

When Phase 5 diagnoses root causes:

- Keep role attribution on every finding.
- Group role findings under shared root causes.
- Carry disagreements forward if they affect priority or fix design.

When Phase 6 writes fix prompts:

- Include the role that raised each finding.
- Include all confirming evidence.
- Include conflict notes if the fix depends on an adjudicated interpretation.

## Subagent Prompt Pattern

```markdown
You are running an independent {role} audit pass.

Scope:
- Audit goal: {goal}
- Project type: {type}
- Artifacts: {paths}
- Relevant expectations: {E-ids}

Rules:
- Do not assume another role will cover your area.
- Separate evidence from inference.
- Prefer direct paths, commands, query results, screenshots, or trace output.
- Mark confidence high/medium/low.
- Record missing evidence as a finding when it blocks verification.
- Return the role output schema exactly.
```

## Sequential Fallback

If subagents are unavailable:

1. Run the first role pass and save notes.
2. Clear working conclusions from immediate context as much as possible.
3. Run the next role pass from the same input packet.
4. Repeat until all active roles complete.
5. Perform synthesis only after all role outputs exist.

The result should look the same as a parallel subagent run.
