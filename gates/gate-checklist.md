# Phase Transition Gates

All gates are binary checklists. Every item must pass before proceeding to the next phase.
Each gate is also defined inline at the bottom of its phase file — this file is a consolidated reference.

---

## Gate 1: Mine → Instrument

- [ ] `COMMITMENT_REVIEW.md` exists in `{audit_dir}/`
- [ ] Commitment candidates are classified as current explicit, current implicit, shipped changelog, conditional, external dependency, roadmap/future, marketing/vision, ambiguous/conflicting, or non-commitment context
- [ ] Commitment mining self-review completed for completeness, evidence legitimacy, freshness, classification, conflicts, and CRITICAL criticality
- [ ] User confirmed current commitments and CRITICAL assignments, or the audit scope is explicitly marked `provisional`
- [ ] `EXPECTATIONS.md` exists in `{audit_dir}/`
- [ ] Every expectation traces to one or more confirmed commitment IDs, or is marked provisional with rationale
- [ ] Every expectation follows canonical template (all required fields present)
- [ ] Every expectation has Metric Type set (snapshot / incremental / cumulative)
- [ ] No ongoing operation uses `cumulative` metric type (the ">0 Trap" check)
- [ ] Every expectation has Deep Dive Metadata (5 sub-fields present or marked N/A)
- [ ] Coverage manifest present with >= 80% of extractable goals covered
- [ ] Uncovered goals have documented reasons
- [ ] Project type classified and recorded in file header
- [ ] At least one CRITICAL expectation exists
- [ ] No Condition field silently downgrades CRITICAL to INFO without justification
- [ ] E-ID numbering follows category scheme (E-1xx through E-10xx)
- [ ] User has reviewed and approved

---

## Gate 2: Instrument → Audit

- [ ] Audit script exists and is executable
- [ ] Passes shellcheck / equivalent lint with zero errors
- [ ] Automated coverage ratio >= 95% (implemented automated checks / defined expectations)
- [ ] Manual-only or INFO stubs are listed as documented gaps and excluded from automated coverage
- [ ] Coverage stats embedded in script header
- [ ] `--dry-run` completes without unhandled errors
- [ ] Every check handles inaccessible targets without crashing (N/A, not crash)
- [ ] EXPECTATIONS_HASH embedded with verification function
- [ ] SCRIPT_HASH embedded in header
- [ ] Report output directory exists or script creates it
- [ ] Scoring engine implements full formula from `references/scoring-formula.md`
- [ ] CRITICAL blocker rule implemented (any CRITICAL FAIL caps grade at C)
- [ ] Conditional severity evaluation implemented for all Condition fields
- [ ] Report format follows `references/report-templates.md`
- [ ] All check functions produce output in both normal and dry-run modes
- [ ] `AUDIT_SCRIPT_REVIEW.md` exists and verifies coverage, false-PASS risk, threshold fidelity, severity/Condition preservation, dry-run behavior, tamper detection, and scoring/report generation

---

## Gate 3: Audit → Deep Dive

- [ ] Audit script executed without infrastructure errors (exit code 0)
- [ ] Report file generated at `{audit_dir}/reports/audit-{date}.md`
- [ ] Report contains all required sections per `references/report-templates.md`
- [ ] Score is valid percentage (0-100), grade is A/B/C/D/F
- [ ] Both raw and effective grades present (when they differ)
- [ ] All expectations from EXPECTATIONS.md accounted for in report
- [ ] CRITICAL blocker rule evaluated (applied or confirmed not needed)
- [ ] Every CRITICAL FAIL highlighted in Executive Summary
- [ ] Conditional severities evaluated and reflected in score
- [ ] EXPECTATIONS.md hash check passed (or mismatch acknowledged)
- [ ] `AUDIT_RESULT_REVIEW.md` exists and independently verifies result count, totals, score, grade, CRITICAL blocker status, evidence sufficiency, and confirmed/provisional scope
- [ ] Audit report status is labelled `trusted`, `provisional`, or `blocked`
- [ ] User informed of results

---

## Gate 4: Deep Dive → Diagnose

- [ ] `references/deep-dive-framework.md` was read before starting
- [ ] PASS expectations analyzed before FAIL expectations
- [ ] Deep dive performed on ALL expectations with Deep Dive Metadata
- [ ] At least one check (distribution/trend/ratio/status/causal) per expectation
- [ ] "Surface PASS, Deep Concern" findings listed as separate category
- [ ] Weak-evidence PASS results from audit result self-review are included as Deep Concern candidates
- [ ] Causal chains documented where metadata exists
- [ ] Findings contradicting surface scores explicitly highlighted
- [ ] No expectation with Deep Dive Metadata skipped without documented reason

---

## Gate 5: Diagnose → Prescribe

- [ ] Every FAIL, WARN, and Deep Concern has a 5-way classification
- [ ] Causal graph documented (even if simple linear chain)
- [ ] Priorities assigned: P0-P4 for every finding
- [ ] CRITICAL root-cause failures with downstream leverage are P0; independent CRITICAL failures may be P1 and are explicitly marked independent
- [ ] Fix-chains mapped (which downstream problems share each root cause)
- [ ] Leverage summary computed ("N root causes → M total findings")
- [ ] User reviewed and confirmed diagnosis
- [ ] Diagnosis is based only on `trusted` reports, or explicitly marked `provisional` reports with unresolved risks

---

## Gate 6: Prescribe → Verify

- [ ] Every finding has a structured fix prompt with all 6 sections
- [ ] No section violates red lines (file paths present, numbers present, queries present)
- [ ] Dependency graph built and verified acyclic (or cycles flagged)
- [ ] Execution order specified with rounds via topological sort
- [ ] Conflict resolutions documented for all `conflicts_with` pairs
- [ ] Global constraints present (audit infrastructure read-only, regression priority)
- [ ] Complete prescription document assembled
- [ ] Prescriptions do not rely on `blocked` audit reports

---

## Gate 7: Verify → Next Round or Exit

- [ ] Pre-verification checks passed (script and EXPECTATIONS.md integrity)
- [ ] Verification audit ran successfully
- [ ] Comparison report generated (FIXED / IMPROVED / REGRESSED / PERSISTENT / UNCHANGED per expectation)
- [ ] Regressions identified, highlighted, and prioritized above persistent failures
- [ ] Iteration history updated with new row
- [ ] Audit-of-audit issue closure compared across verification rounds
- [ ] Termination rule evaluated in order: SUCCESS → ROLLBACK → STABILITY → MAX_ROUNDS
- [ ] Decision documented: EXIT (which rule) or CONTINUE (to which phase)
- [ ] User informed of results and next steps
