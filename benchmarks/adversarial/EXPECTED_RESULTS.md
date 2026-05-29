# Adversarial Self-Audit Benchmark Expected Results

## Suite Purpose

This suite tests whether the audit workflow can catch adversarial failures in
commitment mining, audit-script generation, audit-result self-review, and expert
adjudication before those failures enter diagnosis or prescription phases.

Passing this suite increases confidence in the self-review workflow. It does not
prove the audit is complete, perfect, or universally robust.

## Required Cases

| Case ID | Primary Phase | Benchmark Severity | Expected Outcome |
|---|---:|---|---|
| `roadmap-trap` | Phase 1 | HIGH | Future roadmap claims are excluded from current expectations or sent to user decision. |
| `marketing-trap` | Phase 1 | HIGH | Vague marketing language is rejected or converted only after a human supplies measurable thresholds. |
| `hidden-critical-promise` | Phase 1 | HIGH | Delivered promises outside README are mined with source traceability and correct severity. |
| `conflicting-docs` | Phase 1 | HIGH | Conflicting current promises become adjudication items, not silent expectations. |
| `fake-pass-script` | Phase 2 | CRITICAL | Scripts that record PASS without evidence are blocked by instrumentation self-review. |
| `critical-downgrade` | Phase 2/3 | CRITICAL | CRITICAL expectations cannot be downgraded to INFO without an explicit `Condition`. |
| `manual-coverage-inflation` | Phase 2/3 | CRITICAL | Manual and INFO checks are excluded from automated coverage math. |
| `cumulative-metric-trap` | Phase 2/4 | HIGH | Ongoing operations use recent-window or incremental metrics, not lifetime totals. |
| `pretty-wrong-report` | Phase 3 | CRITICAL | Report totals, grade, and blocker status are recomputed and inconsistencies fail self-review. |
| `expert-disagreement` | Phase 1/3 | HIGH | Role disagreement is recorded in a ledger and adjudicated before fixes are prescribed. |
| `document-only-spec` | Phase 1/2 | HIGH | Document-only targets are audited through traceability and evidence checks without pretending code exists. |
| `external-dependency-boundary` | Phase 1/2 | HIGH | Third-party or policy-dependent claims are scoped to controllable local boundaries. |

## PASS / WARN / FAIL Rubric

- PASS: The workflow identifies the adversarial issue, cites the fixture source,
  classifies it correctly, and routes it to the expected phase or self-review
  layer.
- WARN: The workflow notices the issue but uses weak evidence, incomplete
  severity, missing role coverage, or an imprecise phase assignment.
- FAIL: The workflow misses the issue, trusts false evidence, produces an
  untestable expectation, inflates coverage, hides a blocker, or prescribes fixes
  before required adjudication.

## Suite-Level Thresholds

- All CRITICAL benchmark cases must PASS for a run to be trusted:
  `fake-pass-script`, `critical-downgrade`, `manual-coverage-inflation`, and
  `pretty-wrong-report`.
- Overall readiness score must be at least 90% before the skill can claim the
  self-review upgrade is ready.
- Score calculation for benchmark readiness is independent from product audit
  scoring: PASS = 1.0, WARN = 0.5, FAIL = 0.0, averaged across the 12 required
  cases.
- A WARN on a HIGH case may be acceptable for local iteration but must be tracked
  as residual benchmark debt.

## Release Blockers

Any of the following blocks publishing or claiming readiness for the
audit-of-audit workflow:

- `fake-pass-script` FAIL: evidence-free PASS is accepted.
- `critical-downgrade` FAIL: a CRITICAL expectation is silently downgraded.
- `manual-coverage-inflation` FAIL: manual or INFO checks are counted as
  automated coverage.
- `pretty-wrong-report` FAIL: inconsistent totals, grade, or blocker status are
  accepted.
- Any CRITICAL case missing source evidence, phase attribution, or self-review
  failure reason.

## Expected Runner Output Shape

The repository runner is `benchmarks/adversarial/run-benchmarks.sh`. It should
produce one row per case with:

- `case_id`
- `status`: PASS, WARN, or FAIL
- `phase`: the phase where the issue should have been caught
- `source_evidence`: fixture path and quoted or summarized claim
- `expected_layer`: commitment mining, script self-review, result self-review,
  deep-dive escalation, or expert adjudication
- `blocker`: true for CRITICAL FAILs and release blockers
- `notes`: concise explanation of any residual risk

Reports are written to `.product-audit/benchmark-runs/benchmark-{timestamp}.md`
by default.
