# Phase 1: Mine — Extract Design Expectations

## Purpose

Scan all project documentation and code artifacts to extract quantifiable design
expectations. Classify the project type, draft expectations using the canonical
template, build a coverage manifest, and produce `EXPECTATIONS.md` for user review.

## Inputs

- Project root directory path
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
- Record the classification in `EXPECTATIONS.md` header.

Output of this step:
```
Project Type: {primary_type}
Secondary Types: {list or "none"}
Detection Signals Found: {list of matched signals}
Relevant Categories: {E-xxx ranges per profile}
```

### Step 1B: Configure Audit Goal and Expert Panel

Before scanning for expectations, decide which audit lenses are needed.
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
- any CRITICAL expectation exists,
- evidence is ambiguous,
- or the user explicitly asks for cross-validation.

Output of this step:
```markdown
## Audit Panel

Audit Goal: {goal}
Active Roles: {roles}
Deferred Roles: {role -> reason}
Duplicate Review Targets: {E-ids, source goals, or artifact paths}
Execution Mode: parallel subagents | sequential independent passes | single auditor fallback
```

### Step 2: Scan Design Documents for Goals

Search these locations for explicit goals, promises, and design commitments:

**Primary sources** (project root):
- `README.md` — features, guarantees, usage promises
- `DESIGN.md` — architectural decisions, design principles
- `PROJECT-OVERVIEW.md` — high-level goals
- `ROADMAP.md` — planned and delivered features
- `ARCHITECTURE.md` — system invariants, constraints

**Secondary sources**:
- `docs/` directory — all `.md` files recursively
- `CHANGELOG.md` — shipped features (each is a testable claim)
- `API.md` or `api-docs/` — endpoint contracts
- `.github/ISSUE_TEMPLATE/` — what the project considers bug-worthy
- Project root `.md` files not in the primary list

For each goal found, record:
```
Source: {file_path}
Line: {line_number}
Original Text: {verbatim quote}
Derived Expectation: {draft expectation statement}
Origin: doc-derived
```

### Step 3: Scan Code Artifacts for Implicit Expectations

Code artifacts encode expectations that may not appear in documentation.
Addresses review finding P3-10 (no auto-generation from code).

**Test files** (`tests/`, `__tests__/`, `*.test.*`, `*.spec.*`):
- Each test assertion implies an expectation. Extract the assertion subject and threshold.
- Group related assertions into single expectations (e.g., all tests for one endpoint).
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

For each code-derived expectation, record:
```
Source: {file_path}
Line: {line_number or range}
Artifact Type: test | route | ci | migration | config
Original Text: {code snippet or description}
Derived Expectation: {draft expectation statement}
Origin: code-derived ({artifact_type})
```

### Step 4: Draft Expectations Using Canonical Template

For each candidate expectation (doc-derived and code-derived), produce a full
expectation entry per `references/expectation-template.md`.

**Required fields for every expectation**:

1. **E-ID**: Use the category numbering scheme (E-1xx through E-10xx).
   Assign sequentially within each category.

2. **Expectation**: Observable, testable statement. No vague language.
   - BAD: "API should work well"
   - GOOD: "GET /api/health returns 200 with body `{status: 'ok'}` within 2s"

3. **Measurement**: Concrete command, query, or inspection method.
   Select primitives appropriate to the project type.

4. **Threshold**: Specific PASS / WARN / FAIL criteria with numeric values where possible.

5. **Severity**: Assign based on relationship to product goals:
   - **CRITICAL**: Core value proposition. If this fails, the product does not deliver its
     primary purpose. E.g., "API returns correct data" for a data API.
   - **HIGH**: Important supporting feature. Significant degradation but product still
     partially functions. E.g., "Response time under 500ms."
   - **MEDIUM**: Non-core feature or quality attribute. E.g., "Logs structured as JSON."
   - **LOW**: Auxiliary or cosmetic. E.g., "README badges are current."

6. **Condition** (if applicable): Context-dependent severity adjustment.
   Format: `{context} -> {severity}; {else} -> {severity}`
   Use when severity genuinely depends on runtime state (e.g., active sessions,
   production vs staging). Do NOT use to silently downgrade CRITICAL expectations.
   Red line: A CRITICAL severity cannot become INFO without explicit Condition justification.

7. **Metric Type**: Choose based on the ">0 Trap" rule from the template:
   - `snapshot`: Check current state. Use for health, config, resource checks.
   - `incremental`: Check recent window. Use for scheduled jobs, pipelines, ongoing ops.
   - `cumulative`: Check total > 0. Use ONLY for genuinely one-time operations
     (seed data, initial migration, first-time setup).
   - Red line: Expectations for ongoing operations MUST use `incremental`, never `cumulative`.

8. **Deep Dive Metadata**: Pre-populate queries for Phase 4 analysis.
   - `distribution_query`: How to check data spread (by source, time, entity).
   - `trend_query`: How to check direction over time (last N periods).
   - `ratio_check`: Related metric pair to compare (input vs output, started vs completed).
   - `causal_upstream`: Which expectations feed into this one ([E-xxx]).
   - `causal_downstream`: Which expectations depend on this one ([E-xxx]).
   If a field is not applicable, write `N/A` with a brief reason.

### Step 5: Build Coverage Manifest

Create a table mapping every source goal to its generated expectations:

```
## Coverage Manifest

| # | Source File | Goal (summary) | Line | Expectations Generated | Coverage |
|---|-------------|----------------|------|----------------------|----------|
| 1 | README.md   | Real-time sync | 23   | E-201, E-501         | Covered  |
| 2 | DESIGN.md   | Auth via JWT   | 45   | E-701                | Covered  |
| 3 | ROADMAP.md  | GraphQL support| 12   | --                   | Not covered: not yet implemented |
...

### Summary
- Total goals extracted: {N}
- Goals with expectations: {N} ({pct}%)
- Goals not covered: {N}
  - Not yet implemented: {N}
  - No measurement method identified: {N}
  - Out of scope (external dependency): {N}
  - Other: {N}
```

Coverage target: >= 80% of extractable goals must have at least one expectation.
If below 80%, revisit Steps 2-4 before presenting to user.

### Step 6: Review With User

Present the complete `EXPECTATIONS.md` draft and coverage manifest to the user.
Explicitly ask:

1. Are there expectations to **add** (goals you know about that the scan missed)?
2. Are there expectations to **remove** (not relevant or out of scope)?
3. Are severity assignments correct? (Especially CRITICAL — user must confirm these.)
4. Are thresholds realistic? (Too tight = false failures; too loose = missed problems.)
5. Is the project type classification correct?

Incorporate all feedback before finalizing.

## Output Artifacts

**Primary**: `{audit_dir}/EXPECTATIONS.md`

Default `{audit_dir}`: `{project-root}/.product-audit/` unless the user gives
an explicit audit directory. Create `.product-audit/state.md` with the active
audit goal, selected roles, hashes, and latest artifact paths so later phases
can resume without guessing.

File structure:
```markdown
# Expectations — {Project Name}

**Project Type**: {type}
**Secondary Types**: {list or none}
**Date**: {YYYY-MM-DD}
**Version**: 1.0
**Total Expectations**: {N}
**Audit Goal**: {goal}
**Active Audit Roles**: {roles}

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
{table from Step 5}
```

## Gate 1 Exit Checklist

All items must pass before proceeding to Phase 2.

- [ ] `EXPECTATIONS.md` exists in `{audit_dir}/`
- [ ] Every expectation has all required fields per `references/expectation-template.md`
- [ ] Every expectation has Metric Type set (`snapshot`, `incremental`, or `cumulative`)
- [ ] No ongoing operation uses `cumulative` metric type (the ">0 Trap" check)
- [ ] Every expectation has Deep Dive Metadata (all 5 sub-fields present or marked N/A)
- [ ] Coverage manifest present with >= 80% of extractable goals covered
- [ ] Every uncovered goal has a documented reason
- [ ] Project type classified and recorded in file header
- [ ] At least one CRITICAL expectation exists (every project has a core value proposition)
- [ ] No Condition field silently downgrades CRITICAL to INFO
- [ ] E-ID numbering follows the category scheme (E-1xx through E-10xx)
- [ ] User has reviewed the draft and approved (or feedback has been incorporated)
