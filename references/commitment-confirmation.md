# Commitment Confirmation Reference

Use this reference in Phase 1 after source scanning starts and before writing
final `EXPECTATIONS.md`. The goal is to separate real current project
commitments from roadmap, marketing, stale, external, or contextual claims.

## Classification Model

Every mined claim must receive exactly one classification.

| Classification | Meaning | Default Handling |
|----------------|---------|------------------|
| `current_explicit_commitment` | The project explicitly claims it currently satisfies this behavior or quality. | Eligible for expectation generation after confirmation. |
| `current_implicit_commitment` | Tests, APIs, examples, configs, published artifacts, or shipped behavior imply a current behavior. | Eligible after confirmation; usually lower confidence than explicit claims. |
| `shipped_changelog_commitment` | A changelog or release note describes a feature or fix as already delivered. | Eligible after confirmation. |
| `conditional_commitment` | The claim is true only for a stated environment, user type, plan, config, platform, or mode. | Eligible after confirmation with a required `Condition` field. |
| `external_dependency_commitment` | The outcome depends on a third-party system, platform, policy, data source, or vendor. | Eligible only when the project controls a measurable verification boundary. |
| `roadmap_or_future_claim` | Planned, intended, upcoming, proposed, or not-yet-shipped capability. | Exclude unless the user explicitly promotes it into current audit scope. |
| `marketing_or_vision_claim` | Aspirational, comparative, broad, or value-language claim without measurable threshold. | Exclude unless the user defines a measurable threshold. |
| `ambiguous_or_conflicting_claim` | Stale, unclear, source-weak, or contradicted by another artifact. | Requires user adjudication before expectation generation. |
| `non_commitment_context` | Background, rationale, examples, history, or implementation notes that do not promise behavior. | Exclude. |

## Candidate Record

Write candidates to `{audit_dir}/COMMITMENT_REVIEW.md` using this format:

```markdown
### C-{seq}: {Short Name}

- Source: {path}:{line}
- Original Text: {short quote or precise summary}
- Suggested Classification: {classification}
- Suggested Commitment: {observable statement, or "none"}
- Confidence: high | medium | low
- Rationale: {why this is or is not a current commitment}
- Potential Expectation IDs: {draft E-ids or "none"}
- Wrong-Classification Risk: {how the audit would optimize in the wrong direction}
```

Candidate IDs are stable within the audit. If a candidate is split, create new
C-IDs and mark the old ID as superseded in the review notes rather than reusing
it for a different claim.

## Source Coverage Checklist

For software projects, scan all applicable source types:

- Root docs: `README.md`, root `*.md`, PRD/spec/requirements docs, roadmap,
  architecture docs, ADRs, changelog, API docs, runbooks, launch checklists.
- Project docs: recursive `docs/**/*.md`, test plans, release notes, developer
  guides, issue templates, examples, and public configuration docs.
- Implementation artifacts: tests, CI, routes/controllers/public interfaces,
  migrations/schema, config, examples, generated artifacts, package metadata,
  and deployment files.

For document-only audits, scan the available PRD, spec, test plan, architecture,
runbook, checklist, API documentation, and root markdown sources. Do not require
code artifacts when the audit target has none.

## Mining Self-Review

Before asking the user to confirm scope, add this section to
`COMMITMENT_REVIEW.md`:

```markdown
## Commitment Mining Self-Review

| Check | Candidate(s) / Source(s) | Risk | Recommended Action |
|-------|---------------------------|------|--------------------|
| Source completeness | {source type or path} | {risk} | {action} |
| Evidence truthfulness | {C-ids} | {risk} | {action} |
| Freshness | {C-ids or paths} | {risk} | {action} |
| Classification correctness | {C-ids} | {risk} | {action} |
| Conflict detection | {C-ids} | {risk} | {action} |
| CRITICAL reasonableness | {C-ids / potential E-ids} | {risk} | {action} |
```

Self-review requirements:

- Source completeness: record source types scanned and any source types not
  present or intentionally skipped.
- Evidence truthfulness: current commitments need concrete source evidence; do
  not rely only on inference.
- Freshness: stale docs, old examples, replaced roadmaps, and abandoned
  branches must be marked.
- Classification correctness: roadmap, vision, and marketing language default
  to exclusion until the user makes them measurable/current.
- Conflict detection: conflicting claims must be grouped for user adjudication.
- CRITICAL reasonableness: a potential CRITICAL expectation must map to core
  product value, not just author emphasis.

## Human Confirmation Record

Before final `EXPECTATIONS.md`, show the candidate list and self-review to the
user and ask for decisions. The response may be brief, but record it in
`COMMITMENT_REVIEW.md`:

```markdown
## Human Confirmation

- Confirmation Status: confirmed | provisional | pending
- Confirmed By: {user / role / "not yet confirmed"}
- Confirmed At: {timestamp or "not yet confirmed"}
- Scope Decision Summary: {short summary}

| Candidate ID | Decision | Final Classification | Critical? | Notes |
|--------------|----------|----------------------|-----------|-------|
| C-001 | include | current_explicit_commitment | yes | {notes} |
| C-002 | exclude | roadmap_or_future_claim | no | {notes} |
| C-003 | include-provisional | ambiguous_or_conflicting_claim | no | {notes} |
```

Allowed decisions:

- `include`: confirmed current commitment; may generate expectations.
- `include-provisional`: user asked for a trial run before full confirmation;
  may generate provisional expectations only.
- `exclude`: not current scope, not measurable, stale, external beyond project
  control, non-commitment, or superseded.
- `needs-decision`: unresolved; must not generate final expectations.

## Expectation Eligibility

Generate expectations only from candidates with one of these decisions:

- `include`
- `include-provisional`

Final confirmed audits may include only `include` candidates. If any
`include-provisional` candidate is used:

- `EXPECTATIONS.md` header must show `Commitment Scope: provisional`.
- Each provisional expectation must have `Confirmation Status: provisional`.
- Reports and state should distinguish confirmed and provisional scope.
- The audit must not present provisional results as final confirmed findings.

Excluded or unresolved candidates stay in `COMMITMENT_REVIEW.md` and the
coverage manifest with their exclusion reason, but they do not become
expectations.

## State Update

When writing `{audit_dir}/state.md`, record:

```markdown
- Commitment Review: {audit_dir}/COMMITMENT_REVIEW.md
- Commitment Scope: confirmed | provisional
- Confirmation Status: confirmed | provisional | pending
- Confirmed By: {name/role or "not yet confirmed"}
- Confirmed At: {timestamp or "not yet confirmed"}
- Expectations: {audit_dir}/EXPECTATIONS.md
```
