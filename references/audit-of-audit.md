# Audit-of-Audit Reference

Audit-of-audit is bounded self-review of the audit workflow itself. It raises
adversarial confidence in the audit, but it is not a proof of completeness,
correctness, or adversarial safety.

## Layers

Run the three layers at these handoff points:

1. **Commitment mining review**: after Phase 1 extracts candidate expectations,
   before the user confirms them. Output: `{audit_dir}/COMMITMENT_REVIEW.md`.
2. **Audit script review**: after Phase 2 generates and self-tests the audit
   script, before the first trusted audit run. Output:
   `{audit_dir}/AUDIT_SCRIPT_REVIEW.md`.
3. **Audit result review**: after Phase 3 generates a report, before diagnosis
   or prescriptions can trust it. Output:
   `{audit_dir}/AUDIT_RESULT_REVIEW.md`.

## Minimum Review Questions

Commitment mining review must answer:
- Were all relevant source types scanned?
- Does each commitment have source evidence?
- Were roadmap items, marketing language, and non-commitment context excluded
  by default?
- Were vague or conflicting claims sent to the user for judgment?
- Are CRITICAL commitments truly core product promises?
- Are document-only promises treated as first-class audit objects?

Audit script review must answer:
- Does every scorable expectation have a check function or explicit manual
  evidence requirement?
- Are automated, manual, and INFO-only checks counted separately?
- Can any check return PASS without measuring evidence?
- Do thresholds, severities, Conditions, dry-run behavior, hashes, and report
  scoring match the expectations?

Audit result review must answer:
- Does every expectation appear in the result set?
- Do totals, score, grade, and CRITICAL blocker status independently recompute?
- Does each WARN, FAIL, INFO, expert finding, and recommendation cite evidence?
- Are expert findings cross-validated or marked unique, conflicted, or unsupported?
- Did weak-evidence PASS results enter Phase 4 deep-dive candidates?
- Is the report status clearly marked `trusted`, `provisional`, or `blocked`?

## Report Status

Record the latest report status in `{audit_dir}/state.md`.

- `trusted`: required self-review passed; no unresolved grade-changing,
  scope-changing, CRITICAL, hash, coverage, or scoring integrity issue remains.
- `provisional`: the report is usable only with explicit user acknowledgement.
  Remaining uncertainty is recorded and does not currently change grade,
  CRITICAL blocker status, or expectation scope.
- `blocked`: the report must not drive diagnosis or prescriptions. A required
  self-review artifact is missing, a hash mismatches without override, a scoring
  or coverage issue exists, a CRITICAL or scope-changing dispute is unresolved,
  or the report contains unsupported grade-changing conclusions.

Diagnosis and prescriptions may use `trusted` reports. They may use
`provisional` reports only after the user explicitly accepts the risk for that
phase. They must not use `blocked` reports.

## Recursion Boundary

Each layer runs one self-review round by default.

Run a second round only when the first round finds an issue that can affect
grade, CRITICAL blocker status, expectation scope, audit script integrity, report
integrity, or the trusted/provisional/blocked state.

Stop after two rounds per layer unless the user explicitly authorizes more.
Stop earlier when no grade-changing or scope-changing issue remains. Record
unresolved residual risks in `state.md`; do not silently close them.

## State Schema

Append or update an audit-of-audit block in `{audit_dir}/state.md`:

```yaml
audit_of_audit:
  commitment_review:
    status: trusted | provisional | blocked
    rounds: 1
    artifact: COMMITMENT_REVIEW.md
    open_issues: []
  script_review:
    status: trusted | provisional | blocked
    rounds: 1
    artifact: AUDIT_SCRIPT_REVIEW.md
    expectations_hash: sha256:...
    script_hash: sha256:...
    open_issues: []
  result_review:
    status: trusted | provisional | blocked
    rounds: 1
    artifact: AUDIT_RESULT_REVIEW.md
    report: reports/audit-YYYY-MM-DD.md
    weak_evidence_pass: []
    open_issues: []
  latest_report_status: trusted | provisional | blocked
  explicit_provisional_acceptance:
    diagnose: false
    prescribe: false
  updated_at: YYYY-MM-DD
```

## Evidence Rules

- Every PASS, WARN, FAIL, INFO, recommendation, and expert finding must cite
  evidence or be marked `unsupported`.
- PASS with weak, stale, indirect, missing, or single-source evidence is not
  treated as clean. Add it to `weak_evidence_pass` and Phase 4's
  "Surface PASS, Deep Concern" candidates.
- Expert findings must be classified as `confirmed`, `complemented`,
  `conflicted`, `unique`, or `unsupported`. Unsupported findings are leads, not
  trusted diagnosis inputs.
- Report totals, scores, grades, and CRITICAL blocker status must be recomputed
  from raw result records during result review. Summary text is never the source
  of truth.
