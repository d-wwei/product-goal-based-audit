# Phase 1: Mine — Confirm Commitments and Extract Expectations

## Purpose

Scan all project documentation and code artifacts to extract project commitment
candidates. Classify each claim, self-review the mining result, get human
confirmation or explicit provisional scope, then draft quantifiable expectations
using only confirmed/provisional commitments.

## Inputs

- Project root directory path
- `references/commitment-confirmation.md` (claim classification and confirmation gate)
- `references/expectation-template.md` (canonical field schema)
- `references/project-type-profiles.md` (detection signals and category relevance)
- `references/expert-role-taxonomy.md` (audit role selection and role output schema)
- `references/multi-agent-orchestration.md` (panel plan and duplicate-review strategy)

## Steps

### Step 1: Classify Project Type

Scan the project for detection signals defined in `references/project-type-profiles.md`.
Evaluate in detection priority order:

1. **Root config files**: `package.json` (check `bin`, `exports`, `main`, dependencies),
   `Dockerfile`, `dbt_project.yml`, `docker-compose.yml`, `Makefile`
2. **Directory structure**: `routes/`, `controllers/`, `components/`, `pages/`,
   `dags/`, `models/`, `src/`, `dist/`, `tests/`
3. **Document artifact overlays**: PRD, SPEC, requirements docs, test plans,
   architecture docs, ADRs, runbooks, release checklists
4. **Import patterns**: Grep for `express`/`fastify`/`flask`/`gin`, `react`/`vue`/`svelte`,
   `argparse`/`commander`/`clap`/`cobra`, `airflow`/`prefect`/`dagster`

Classification rules:
- Count matching signals per profile. The profile with the most matches is the primary type.
- If two profiles tie or overlap (e.g., monorepo with backend + frontend), classify
  the primary type as the one with more signals and record secondary types.
- If ambiguous after signal counting, ask the user.
- Record the classification in `COMMITMENT_REVIEW.md` and `EXPECTATIONS.md` headers.

Output of this step:
```
Project Type: {primary_type}
Secondary Types: {list or "none"}
Detection Signals Found: {list of matched signals}
Relevant Categories: {E-xxx ranges per profile}
```

### Step 1B: Configure Audit Goal and Expert Panel

Before scanning for commitment candidates, decide which audit lenses are needed.
Load `references/expert-role-taxonomy.md`.

Determine the audit goal:
- If the user gave an explicit goal, use it directly (`pre-launch`, `security`,
  `spec-review`, `test-plan-review`, `architecture-review`, `runtime-health`,
  `developer-experience`, `ai-agent-system`, or a custom goal).
- If no goal is given, infer a default from the project type and artifacts:
  - runnable software project -> `pre-launch`
  - only PRD/spec/design docs -> `spec-review`
  - only test plans/cases -> `test-plan-review`
  - architecture-heavy repo -> `architecture-review`

Select active roles using the taxonomy:
- Always consider product/requirements, architecture, engineering, test strategy,
  security, and reliability/operations for software projects.
- Add performance, data, UX/accessibility, delivery/DevOps, compliance/privacy,
  documentation/DX, AI behavior, or business/launch readiness when the artifacts
  or user goal make them relevant.
- For document-only audits, skip engineering/runtime roles unless code artifacts
  exist; keep product, architecture, test, compliance, UX, or documentation roles
  as applicable.

Load `references/multi-agent-orchestration.md` if:
- the runtime supports subagents,
- the audit has 4 or more active roles,
- any candidate is likely to produce a CRITICAL expectation,
- evidence is ambiguous,
- or the user explicitly asks for cross-validation.

Output of this step:
```markdown
## Audit Panel

Audit Goal: {goal}
Active Roles: {roles}
Deferred Roles: {role -> reason}
Duplicate Review Targets: {C-ids, E-ids, source claims, or artifact paths}
Execution Mode: parallel subagents | sequential independent passes | single auditor fallback
```

### Step 2: Scan Design Documents for Commitment Candidates

Load `references/commitment-confirmation.md`. Search these locations for
explicit claims, goals, promises, constraints, exclusions, and design
commitments:

**Primary sources** (project root):
- `README.md` — features, guarantees, usage promises
- `DESIGN.md` — architectural decisions, design principles
- `PROJECT-OVERVIEW.md` — high-level goals
- `ROADMAP.md` — planned and delivered features
- `ARCHITECTURE.md` — system invariants, constraints
- PRD, SPEC, requirements docs, test plans, ADRs, runbooks, and launch checklists

**Secondary sources**:
- `docs/` directory — all `.md` files recursively
- `CHANGELOG.md` — shipped features (each is a testable claim)
- `API.md` or `api-docs/` — endpoint contracts
- `.github/ISSUE_TEMPLATE/` — what the project considers bug-worthy
- examples, public config docs, release notes, developer guides
- Project root `.md` files not in the primary list

For each claim found, create a commitment candidate in
`{audit_dir}/COMMITMENT_REVIEW.md`:
```
Candidate ID: C-{seq}
Source: {file_path}:{line_number}
Original Text: {short quote or precise summary}
Suggested Classification: {classification from commitment-confirmation.md}
Suggested Commitment: {observable statement, or "none"}
Confidence: high | medium | low
Rationale: {why this is or is not a current commitment}
Potential Expectation IDs: {draft E-ids or "none"}
Wrong-Classification Risk: {how the audit would optimize in the wrong direction}
Origin: doc-derived
```

Do not generate final expectations in this step. Roadmap, future, marketing,
ambiguous, conflicting, stale, external, and contextual claims remain candidates
until the confirmation gate decides their scope.

### Step 3: Scan Code Artifacts for Implicit Commitment Candidates

Code artifacts encode implicit commitments that may not appear in documentation.
Addresses review finding P3-10 (no auto-generation from code).

**Test files** (`tests/`, `__tests__/`, `*.test.*`, `*.spec.*`):
- Each test assertion may imply a current behavior commitment. Extract the
  assertion subject and threshold.
- Group related assertions into single candidates (e.g., all tests for one endpoint).
- Mark as `origin: code-derived (test)`

**API route definitions** (framework-specific):
- Express/Fastify: `app.get()`, `app.post()`, `router.*`
- Flask: `@app.route`, `@blueprint.route`
- Each endpoint becomes a candidate availability/correctness check.
- Mark as `origin: code-derived (route)`

**CI/CD configurations** (`.github/workflows/`, `.gitlab-ci.yml`, `Jenkinsfile`,
`Makefile` with test/lint/build targets):
- Each CI job represents a quality gate the project considers important.
- Extract: job name, what it runs, what constitutes failure.
- Mark as `origin: code-derived (ci)`

**Database migrations** (`migrations/`, `alembic/`, `prisma/migrations/`, `db/migrate/`):
- Each migration that creates a table implies a data integrity expectation.
- Mark as `origin: code-derived (migration)`

**Configuration files** (`.env.example`, `config/`, `*.config.*`):
- Required environment variables imply configuration expectations.
- Mark as `origin: code-derived (config)`

For each code-derived commitment candidate, record:
```
Candidate ID: C-{seq}
Source: {file_path}:{line_number or range}
Artifact Type: test | route | ci | migration | config
Original Text: {code snippet or description}
Suggested Classification: current_implicit_commitment | conditional_commitment | external_dependency_commitment | ambiguous_or_conflicting_claim
Suggested Commitment: {observable statement, or "none"}
Confidence: high | medium | low
Rationale: {why this artifact implies current behavior}
Potential Expectation IDs: {draft E-ids or "none"}
Wrong-Classification Risk: {how the audit would optimize in the wrong direction}
Origin: code-derived ({artifact_type})
```

### Step 4: Self-Review Commitment Mining

Before showing candidates to the user, review the mining result and append
`## Commitment Mining Self-Review` to `{audit_dir}/COMMITMENT_REVIEW.md`.
Use the table and checks from `references/commitment-confirmation.md`.

Required self-review checks:

1. **Source completeness**: list source types scanned, source types absent, and
   any source type skipped with a reason. Document-only audits pass this check
   when the available document sources were scanned and code artifacts are not
   part of the target.
2. **Evidence truthfulness**: every current commitment candidate must have
   concrete source evidence; pure inference is low confidence or excluded.
3. **Freshness**: stale docs, replaced roadmaps, old examples, or superseded
   release notes are marked as stale/ambiguous until confirmed.
4. **Classification correctness**: roadmap and marketing language default to
   exclusion unless the user makes it current and measurable.
5. **Conflict detection**: contradictory claims are grouped under the relevant
   C-IDs and marked `ambiguous_or_conflicting_claim`.
6. **CRITICAL reasonableness**: potential CRITICAL expectations must be tied to
   core product value, not merely strong wording in the source.

If self-review finds a likely missed source or misclassified candidate, fix the
candidate list before asking for human confirmation.

### Step 5: Confirm Commitment Scope With User

Present `COMMITMENT_REVIEW.md` to the user before writing final
`EXPECTATIONS.md`. Explicitly ask:

1. Which candidates are real current commitments?
2. Which candidates are future plans, vision, stale content, external beyond
   project control, non-commitments, or out of scope?
3. Which ambiguous/conflicting candidates should be resolved, and which source
   version wins?
4. Which included commitments are CRITICAL?
5. Are proposed thresholds realistic enough to avoid false failures and missed
   issues?

Record the decision table in `## Human Confirmation` in
`COMMITMENT_REVIEW.md`. Allowed decisions are:

- `include`: confirmed current commitment; eligible for final expectations.
- `include-provisional`: user requested a trial run before full confirmation;
  eligible only for provisional expectations.
- `exclude`: not current scope or not measurable/controllable.
- `needs-decision`: unresolved; must not generate expectations.

If the user confirms the scope, continue with `Commitment Scope: confirmed`.
If the user explicitly asks to run before full confirmation, continue only in
`Commitment Scope: provisional` and keep confirmed and provisional commitments
separate in expectations, state, and later reports.

Update `{audit_dir}/state.md` with:

```
- Commitment Review: {audit_dir}/COMMITMENT_REVIEW.md
- Commitment Scope: confirmed | provisional
- Confirmation Status: confirmed | provisional | pending
- Confirmed By: {name/role or "not yet confirmed"}
- Confirmed At: {timestamp or "not yet confirmed"}
- Expectations: {audit_dir}/EXPECTATIONS.md
```

Do not write a final confirmed `EXPECTATIONS.md` while any included candidate is
unconfirmed. Unresolved candidates stay in `COMMITMENT_REVIEW.md` and the
coverage manifest with their exclusion/decision reason.

### Step 6: Draft Expectations Using Canonical Template

For each `include` candidate, and for each `include-provisional` candidate only
when the user explicitly requested provisional scope, produce a full expectation
entry per `references/expectation-template.md`.

Eligibility rules:

- `current_explicit_commitment`, `current_implicit_commitment`,
  `shipped_changelog_commitment`, and confirmed `conditional_commitment`
  candidates may generate expectations.
- `conditional_commitment` expectations must include a `Condition` field.
- `external_dependency_commitment` candidates may generate expectations only for
  the boundary the project controls.
- `roadmap_or_future_claim`, `marketing_or_vision_claim`,
  `ambiguous_or_conflicting_claim`, and `non_commitment_context` candidates do
  not generate expectations unless the human confirmation record explicitly
  converts them into current, measurable audit scope.
- Every generated expectation must reference the source `Commitment ID` and
  `Confirmation Status`.

**Required fields for every expectation**:

1. **E-ID**: Use the category numbering scheme (E-1xx through E-10xx).
   Assign sequentially within each category.

2. **Commitment ID**: The C-ID from `COMMITMENT_REVIEW.md` that authorized this
   expectation. Use multiple C-IDs only when the same expectation combines
   confirmed commitments.

3. **Confirmation Status**: `confirmed` or `provisional`. Final confirmed audits
   must not contain provisional expectations.

4. **Expectation**: Observable, testable statement. No vague language.
   - BAD: "API should work well"
   - GOOD: "GET /api/health returns 200 with body `{status: 'ok'}` within 2s"

5. **Measurement**: Concrete command, query, or inspection method.
   Select primitives appropriate to the project type.

6. **Threshold**: Specific PASS / WARN / FAIL criteria with numeric values where possible.

7. **Severity**: Assign based on relationship to confirmed product commitments:
   - **CRITICAL**: Core value proposition. If this fails, the product does not deliver its
     primary purpose. E.g., "API returns correct data" for a data API.
   - **HIGH**: Important supporting feature. Significant degradation but product still
     partially functions. E.g., "Response time under 500ms."
   - **MEDIUM**: Non-core feature or quality attribute. E.g., "Logs structured as JSON."
   - **LOW**: Auxiliary or cosmetic. E.g., "README badges are current."

8. **Condition** (if applicable): Context-dependent severity adjustment.
   Format: `{context} -> {severity}; {else} -> {severity}`
   Use when severity genuinely depends on runtime state (e.g., active sessions,
   production vs staging). Do NOT use to silently downgrade CRITICAL expectations.
   Red line: A CRITICAL severity cannot become INFO without explicit Condition justification.

9. **Metric Type**: Choose based on the ">0 Trap" rule from the template:
   - `snapshot`: Check current state. Use for health, config, resource checks.
   - `incremental`: Check recent window. Use for scheduled jobs, pipelines, ongoing ops.
   - `cumulative`: Check total > 0. Use ONLY for genuinely one-time operations
     (seed data, initial migration, first-time setup).
   - Red line: Expectations for ongoing operations MUST use `incremental`, never `cumulative`.

10. **Deep Dive Metadata**: Pre-populate queries for Phase 4 analysis.
   - `distribution_query`: How to check data spread (by source, time, entity).
   - `trend_query`: How to check direction over time (last N periods).
   - `ratio_check`: Related metric pair to compare (input vs output, started vs completed).
   - `causal_upstream`: Which expectations feed into this one ([E-xxx]).
   - `causal_downstream`: Which expectations depend on this one ([E-xxx]).
   If a field is not applicable, write `N/A` with a brief reason.

### Step 7: Build Coverage Manifest

Create a table mapping every commitment candidate to its generated expectations:

```
## Coverage Manifest

| Candidate ID | Source File | Claim Summary | Classification | Decision | Expectations Generated | Coverage |
|--------------|-------------|---------------|----------------|----------|------------------------|----------|
| C-001 | README.md:23 | Real-time sync | current_explicit_commitment | include | E-201, E-501 | Covered |
| C-002 | DESIGN.md:45 | Auth via JWT | conditional_commitment | include | E-701 | Covered |
| C-003 | ROADMAP.md:12 | GraphQL support | roadmap_or_future_claim | exclude | -- | Not covered: future roadmap |
...

### Summary
- Total commitment candidates extracted: {N}
- Included confirmed commitments: {N}
- Included provisional commitments: {N}
- Included commitments with expectations: {N} ({pct}%)
- Excluded or unresolved candidates: {N}
  - Roadmap/future: {N}
  - Marketing/vision without threshold: {N}
  - Ambiguous/conflicting pending decision: {N}
  - External dependency outside project control: {N}
  - Non-commitment context: {N}
  - Other: {N}
```

Coverage target: >= 80% of included confirmed/provisional commitments must have
at least one expectation. If below 80%, revisit Steps 2-6 before presenting to
user. Excluded or `needs-decision` candidates do not count against coverage, but
their reason must be documented.

### Step 8: Review Expectations With User

Present the complete `EXPECTATIONS.md` draft and coverage manifest to the user
after commitment confirmation. Explicitly ask:

1. Are there expectations to **add** (goals you know about that the scan missed)?
2. Are there expectations to **remove** (not relevant or out of scope)?
3. Are severity assignments correct? (Especially CRITICAL — user must confirm these.)
4. Are thresholds realistic? (Too tight = false failures; too loose = missed problems.)
5. Is the project type classification correct?
6. Does every expectation trace back to the correct confirmed/provisional C-ID?

Incorporate all feedback before finalizing.
If user feedback adds a new expectation, first add or update the corresponding
C-ID in `COMMITMENT_REVIEW.md`, record the confirmation decision, then generate
the expectation from that C-ID.

## Output Artifacts

**Primary**:
- `{audit_dir}/COMMITMENT_REVIEW.md`
- `{audit_dir}/EXPECTATIONS.md`

Default `{audit_dir}`: `{project-root}/.product-audit/` unless the user gives
an explicit audit directory. Create `.product-audit/state.md` with the active
audit goal, selected roles, commitment confirmation state, hashes, and latest
artifact paths so later phases can resume without guessing.

`COMMITMENT_REVIEW.md` structure:
```markdown
# Commitment Review — {Project Name}

**Project Type**: {type}
**Audit Goal**: {goal}
**Commitment Scope**: confirmed | provisional | pending
**Confirmation Status**: confirmed | provisional | pending

## Commitment Candidates
{candidate records C-001..C-N}

## Commitment Mining Self-Review
{self-review table from Step 4}

## Human Confirmation
{confirmation record from Step 5}
```

`EXPECTATIONS.md` structure:
```markdown
# Expectations — {Project Name}

**Project Type**: {type}
**Secondary Types**: {list or none}
**Date**: {YYYY-MM-DD}
**Version**: 1.0
**Total Expectations**: {N}
**Audit Goal**: {goal}
**Active Audit Roles**: {roles}
**Commitment Scope**: confirmed | provisional
**Commitment Review**: {audit_dir}/COMMITMENT_REVIEW.md

---

## Audit Panel
{panel output from Step 1B}

### E-1xx: {Name}
{full canonical template fields}

### E-2xx: {Name}
{full canonical template fields}

...

---

## Coverage Manifest
{table from Step 7}
```

## Gate 1 Exit Checklist

All items must pass before proceeding to Phase 2.

- [ ] `EXPECTATIONS.md` exists in `{audit_dir}/`
- [ ] `COMMITMENT_REVIEW.md` exists in `{audit_dir}/`
- [ ] Every commitment candidate has source, original text/summary, classification, confidence, rationale, potential E-IDs, and wrong-classification risk
- [ ] Commitment mining self-review covers source completeness, evidence truthfulness, freshness, classification correctness, conflicts, and CRITICAL reasonableness
- [ ] Human confirmation is recorded, or the audit is explicitly marked `provisional`
- [ ] No roadmap/future, marketing/vision, ambiguous/conflicting, external-out-of-boundary, or non-commitment claim enters final expectations without confirmation/conversion
- [ ] Every expectation has all required fields per `references/expectation-template.md`
- [ ] Every expectation has `Commitment ID` tracing to included C-ID(s)
- [ ] Every expectation has `Confirmation Status` set to `confirmed` or `provisional`
- [ ] Final confirmed audits contain no provisional expectations
- [ ] Every expectation has Metric Type set (`snapshot`, `incremental`, or `cumulative`)
- [ ] No ongoing operation uses `cumulative` metric type (the ">0 Trap" check)
- [ ] Every expectation has Deep Dive Metadata (all 5 sub-fields present or marked N/A)
- [ ] Coverage manifest present with >= 80% of included confirmed/provisional commitments covered
- [ ] Every excluded, unresolved, or uncovered candidate has a documented reason
- [ ] Project type classified and recorded in file header
- [ ] At least one CRITICAL expectation exists (every project has a core value proposition)
- [ ] No Condition field silently downgrades CRITICAL to INFO
- [ ] E-ID numbering follows the category scheme (E-1xx through E-10xx)
- [ ] User has reviewed the draft and approved (or feedback has been incorporated)
