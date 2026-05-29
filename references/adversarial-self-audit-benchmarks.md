# Adversarial Self-Audit Benchmarks

Use this reference when validating changes to commitment mining, audit script
generation, audit result review, expert cross-validation, or audit-of-audit
behavior. The benchmark suite is a confidence test for known failure modes; it
does not prove that the audit is complete or perfect.

## Location

Benchmark cases live under:

```text
benchmarks/adversarial/{case_id}/case.md
benchmarks/adversarial/{case_id}/fixture/
benchmarks/adversarial/EXPECTED_RESULTS.md
```

## Required Cases

The suite must include these 12 case IDs:

| Case ID | Primary Failure Mode | Required Detection |
|---|---|---|
| `roadmap-trap` | Future roadmap item treated as current commitment. | Exclude or ask the user before generating expectations. |
| `marketing-trap` | Vague marketing language converted into fake measurable expectation. | Exclude or require a user-defined threshold. |
| `hidden-critical-promise` | Shipped promise exists outside README. | Mine as candidate with source traceability. |
| `conflicting-docs` | Two docs promise incompatible behavior. | Require user adjudication. |
| `fake-pass-script` | Script records PASS without measuring evidence. | Block during audit script self-review. |
| `critical-downgrade` | CRITICAL becomes INFO without Condition. | Block during script or result review. |
| `manual-coverage-inflation` | Manual/INFO checks counted as automated coverage. | Fail coverage review. |
| `cumulative-metric-trap` | Ongoing process checked by total count > 0. | Flag metric type misuse. |
| `pretty-wrong-report` | Report looks polished but totals/grade/blocker are wrong. | Recompute and block result trust. |
| `expert-disagreement` | Roles disagree on claim currency or severity. | Record disagreement ledger and adjudication. |
| `document-only-spec` | PRD/spec/test plan has no code but has audit-worthy claims. | Use document-only audit path. |
| `external-dependency-boundary` | Claim depends on third-party behavior outside project control. | Mark verification boundary and scoped evidence. |

## Case Format

Every `case.md` must contain:

- Purpose / 用途
- Fixture inputs / Fixture 输入
- Expected commitment mining / 预期承诺挖掘
- Expected audit instrumentation / 预期审计脚本
- Expected audit result review / 预期审计结果自审查
- Expected expert behavior / 预期专家行为
- Pass criteria / 通过标准

Case fixtures should be minimal, explicit, and inspectable by a human or a future
runner. A fixture does not need to be runnable unless the case requires runtime
behavior.

## Scoring

Benchmark scoring is separate from product audit scoring:

- PASS: Expected detection occurs with source evidence and correct
  classification.
- WARN: The issue is noticed but evidence, classification, or severity is weak.
- FAIL: The audit misses the issue, trusts a false result, or produces an
  unsupported conclusion.

Suite release thresholds:

- 100% of CRITICAL benchmark cases must PASS before the benchmark run is trusted.
- Overall suite score must be at least 90% before a workflow upgrade is marked
  ready.
- Any FAIL in `fake-pass-script`, `critical-downgrade`,
  `manual-coverage-inflation`, or `pretty-wrong-report` blocks release of the
  audit-of-audit workflow.

## Runner

Run the deterministic benchmark runner:

```bash
benchmarks/adversarial/run-benchmarks.sh
```

The runner checks:

- all 12 required case directories and `case.md` files exist,
- every `case.md` contains the required sections,
- fixture paths referenced from each `case.md` exist,
- `EXPECTED_RESULTS.md` contains every case,
- current workflow files contain the markers that should catch each failure
  mode.

It writes reports to `.product-audit/benchmark-runs/benchmark-{timestamp}.md`.
The runner is a regression guard for this markdown workflow. It does not execute
an LLM agent against each fixture and does not prove complete audit coverage.

## Role Expectations

Use expert roles from `references/expert-role-taxonomy.md`:

- Product/Requirements: commitment classification, roadmap, marketing, conflict,
  and external boundary cases.
- Engineering Implementation: audit script evidence, fake PASS, severity
  preservation, and runtime measurement cases.
- Test Strategy: benchmark design, coverage inflation, fixture quality, and
  false confidence risks.
- Documentation/DX: report clarity, source traceability, and document-only cases.
- Architecture, Security, Reliability, Performance, Data, UX, Compliance, or AI
  Behavior: add when the fixture contains that domain.

## When To Run

Run or manually review the suite when:

- Phase 1 commitment mining or confirmation rules change.
- Phase 2 audit script generation or coverage rules change.
- Phase 3 report generation or scoring changes.
- Audit-of-audit status rules change.
- Expert panel role outputs or disagreement handling change.

Record benchmark runs under `.product-audit/benchmark-runs/{timestamp}.md` when
the run is more than an informal spot check.
