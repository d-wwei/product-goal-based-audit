# Expectations — product-goal-based-audit Self Audit

**Project Type**: skill-workflow
**Secondary Types**: spec-doc, architecture-doc, test-plan
**Date**: 2026-05-28
**Version**: 1.0
**Total Expectations**: 15
**Audit Goal**: self-optimization
**Active Audit Roles**: Product/Requirements, Architecture, Engineering, Test Strategy, Documentation/DX, AI Behavior

---

## Audit Panel

Audit Goal: self-optimization
Active Roles: Product/Requirements, Architecture, Engineering Implementation, Test Strategy, Documentation/DX, AI Behavior
Deferred Roles:
- Security: no runtime, auth, secrets, network surface, or dependency execution surface in this repository.
- Reliability/Operations: no production service or operational runtime.
- Performance: no runtime performance claim beyond token/word size.
Duplicate Review Targets:
- E-202 Expert panel orchestration is wired through the lifecycle
- E-301 Gate rules do not contradict phase priority rules
- E-302 Coverage gate cannot be bypassed by INFO stubs
- E-303 Audit artifact location is explicit and resumable
Execution Mode: sequential independent passes

---

### E-101: Skill Entrypoint Is Valid

- **Expectation**: `SKILL.md` has valid frontmatter, trigger description, subcommands, stance, red lines, acceptance criteria, phase modules, references, and gate-system sections.
- **Measurement**: Parse `SKILL.md` for required headings and frontmatter fields.
- **Threshold**:
  - PASS: All required fields and sections are present.
  - WARN: One non-critical section missing.
  - FAIL: Frontmatter, phase module list, references, or red lines missing.
- **Severity**: CRITICAL
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Count required sections by router area.
  - trend_query: N/A, current entrypoint contract.
  - ratio_check: Required sections present vs required sections total.
  - causal_upstream: N/A
  - causal_downstream: [E-102, E-201, E-202]

### E-102: Referenced Workflow Files Exist

- **Expectation**: Every phase/reference/gate file named in `SKILL.md`, README, and phase modules exists in the repository.
- **Measurement**: Extract markdown paths matching `phases/`, `references/`, and `gates/`; check filesystem existence.
- **Threshold**:
  - PASS: 100% of referenced files exist.
  - WARN: Only documentation examples reference missing optional files.
  - FAIL: Any active workflow reference is missing.
- **Severity**: CRITICAL
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Missing references grouped by source file.
  - trend_query: N/A, current repository state.
  - ratio_check: Existing references vs total references.
  - causal_upstream: [E-101]
  - causal_downstream: [E-202, E-401]

### E-201: Non-Code Artifact Audits Are Supported

- **Expectation**: The workflow explicitly supports specs, PRDs, test plans, architecture documents, and launch-readiness documents without pretending they are runnable code.
- **Measurement**: Check `README.md`, `README.zh.md`, `SKILL.md`, `references/project-type-profiles.md`, and `phases/phase-1-mine.md`.
- **Threshold**:
  - PASS: All five files contain document-artifact support or overlays.
  - WARN: Support appears in references but not both READMEs.
  - FAIL: Document-only audit path is absent or ambiguous.
- **Severity**: HIGH
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Mentions grouped by file.
  - trend_query: N/A, documentation state.
  - ratio_check: Files with support vs required files.
  - causal_upstream: [E-101]
  - causal_downstream: [E-202]

### E-202: Expert Panel Orchestration Is Wired Through the Lifecycle

- **Expectation**: Expert role selection, subagent/sequential independent passes, duplicate review, cross-validation, disagreement ledger, and integrated findings appear in the router and phases 1, 3, 4, 5, 6, and 7.
- **Measurement**: Search each required file for expert-panel lifecycle markers.
- **Threshold**:
  - PASS: All required lifecycle files contain their relevant expert-panel markers.
  - WARN: One downstream phase mentions expert findings but lacks detail.
  - FAIL: Role selection or cross-validation is not wired into the phase flow.
- **Severity**: CRITICAL
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Expert-panel markers by lifecycle phase.
  - trend_query: N/A, current workflow state.
  - ratio_check: Lifecycle phases wired vs phases requiring wiring.
  - causal_upstream: [E-102, E-201]
  - causal_downstream: [E-203, E-501]

### E-203: Expert Role Taxonomy Is Broad Enough For Software Engineering Audits

- **Expectation**: `references/expert-role-taxonomy.md` includes role definitions for product/requirements, architecture, engineering, test strategy, security, reliability/operations, performance, data, UX/accessibility, delivery/DevOps, compliance/privacy, documentation/DX, AI behavior, and launch readiness.
- **Measurement**: Search the taxonomy file for required role names and goal presets.
- **Threshold**:
  - PASS: All required role families and goal presets are present.
  - WARN: One conditional role lacks role focus.
  - FAIL: More than one major audit discipline is missing.
- **Severity**: HIGH
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Roles grouped by base vs conditional.
  - trend_query: N/A, current taxonomy.
  - ratio_check: Required roles present vs required roles total.
  - causal_upstream: [E-202]
  - causal_downstream: [E-501]

### E-301: Gate Rules Do Not Contradict Phase Priority Rules

- **Expectation**: Gate 5 allows the priority model in Phase 5; independent CRITICAL failures may be P1 and do not require an artificial P0.
- **Measurement**: Compare `phases/phase-5-diagnose.md` priority rules with `gates/gate-checklist.md` Gate 5.
- **Threshold**:
  - PASS: Gate wording permits root-cause CRITICAL as P0 and independent CRITICAL as P1.
  - WARN: Gate wording is ambiguous but not blocking.
  - FAIL: Gate requires at least one P0 whenever any CRITICAL FAIL exists while Phase 5 allows independent CRITICAL P1.
- **Severity**: CRITICAL
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Contradictory rule locations.
  - trend_query: N/A, current gate contract.
  - ratio_check: Compatible priority rules vs total priority rules.
  - causal_upstream: [E-101]
  - causal_downstream: [E-502]

### E-302: Coverage Gate Cannot Be Bypassed By INFO Stubs

- **Expectation**: Phase 2 distinguishes automated coverage, manual coverage, and scored coverage; INFO/manual stubs do not satisfy the >=95% automated coverage gate.
- **Measurement**: Inspect `SKILL.md`, `phases/phase-2-instrument.md`, and `gates/gate-checklist.md` for coverage semantics.
- **Threshold**:
  - PASS: Automated coverage >=95% is separate from manual/INFO stubs; exceptions are reported outside scored coverage.
  - WARN: Manual stubs are allowed but clearly lower confidence and require user approval.
  - FAIL: INFO stubs can satisfy the same coverage gate while INFO is excluded from scoring.
- **Severity**: CRITICAL
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Coverage terms by file.
  - trend_query: N/A, current gate design.
  - ratio_check: Automated expectations vs manual/INFO expectations.
  - causal_upstream: [E-101]
  - causal_downstream: [E-502]

### E-303: Audit Artifact Location Is Explicit And Resumable

- **Expectation**: The skill defines a default audit directory and state files so `mine`, `instrument`, `audit`, and `verify` can resume consistently.
- **Measurement**: Search `SKILL.md`, phase files, and README for a default audit directory and state manifest.
- **Threshold**:
  - PASS: Default audit directory and state manifest are named and used consistently.
  - WARN: Directory is implied but not used in all phase docs.
  - FAIL: `{audit_dir}` appears without a defined default or state manifest.
- **Severity**: HIGH
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: `{audit_dir}` references by file.
  - trend_query: N/A, current workflow state.
  - ratio_check: Defined artifact locations vs artifact references.
  - causal_upstream: [E-101]
  - causal_downstream: [E-502]

### E-304: Condition Syntax Is Canonical And Parseable

- **Expectation**: The Condition field uses one canonical parseable syntax across template, examples, phase instructions, and scoring reference.
- **Measurement**: Compare condition examples in `references/expectation-template.md`, `phases/phase-1-mine.md`, `phases/phase-2-instrument.md`, and `references/scoring-formula.md`.
- **Threshold**:
  - PASS: All examples use `{condition} -> {severity}; else -> {severity}` or explicitly mark prose as display-only.
  - WARN: One prose example remains but canonical syntax is dominant.
  - FAIL: At least two incompatible condition syntaxes are presented as valid.
- **Severity**: HIGH
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Condition syntax variants by file.
  - trend_query: N/A, current template state.
  - ratio_check: Canonical examples vs total condition examples.
  - causal_upstream: [E-101]
  - causal_downstream: [E-502]

### E-305: Script Examples Are Executable Or Clearly Marked Pseudocode

- **Expectation**: Code blocks labeled `bash` or `zsh` contain executable shell syntax; algorithm sketches are labeled pseudocode.
- **Measurement**: Search Phase 2 script examples for non-shell pseudocode inside shell blocks.
- **Threshold**:
  - PASS: No shell-labeled block contains `for each`, SQL-like pseudo-queries, or placeholder syntax that looks executable.
  - WARN: Pseudocode appears but is clearly fenced as text/pseudocode.
  - FAIL: Non-shell pseudocode appears inside bash/zsh examples.
- **Severity**: HIGH
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Pseudocode markers by code block.
  - trend_query: N/A, current docs state.
  - ratio_check: Executable shell examples vs shell-labeled blocks.
  - causal_upstream: [E-101]
  - causal_downstream: [E-502]

### E-401: Research And ADR Back Major Workflow Upgrades

- **Expectation**: The expert-panel upgrade has a research trail with at least 5 independent sources and an ADR for the multi-file architecture decision.
- **Measurement**: Count source rows in `diagnosis/domain-research.md`; check `docs/adr/0001-multi-agent-expert-panel-audits.md`.
- **Threshold**:
  - PASS: Research has >=5 sources and ADR exists with context, decision, consequences, alternatives, and verification.
  - WARN: Research exists but fewer than 8 sources or ADR lacks one section.
  - FAIL: Research or ADR is missing.
- **Severity**: MEDIUM
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Sources grouped by discipline.
  - trend_query: N/A, current upgrade evidence.
  - ratio_check: Research sources vs minimum source count.
  - causal_upstream: [E-102]
  - causal_downstream: [E-203]

### E-402: README Files Describe The Current Workflow

- **Expectation**: English and Chinese READMEs mention expert panel audits, non-code audit targets, and the new reference files; neither relies on stale markdown file counts.
- **Measurement**: Search `README.md` and `README.zh.md` for current workflow terms and stale count patterns.
- **Threshold**:
  - PASS: Both READMEs describe current workflow and contain no stale exact file/line counts.
  - WARN: One README lacks a secondary detail but main workflow is current.
  - FAIL: README contradicts the current workflow.
- **Severity**: MEDIUM
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Current workflow mentions by README.
  - trend_query: N/A, current docs.
  - ratio_check: Updated README sections vs total required sections.
  - causal_upstream: [E-202]
  - causal_downstream: [E-501]

### E-403: License Claim Has A License File

- **Expectation**: If README claims MIT, the repository contains a standard `LICENSE` or `LICENSE.md` file.
- **Measurement**: Check README license section and filesystem.
- **Threshold**:
  - PASS: License file exists.
  - WARN: License text is embedded in README only.
  - FAIL: README says MIT but no license file exists.
- **Severity**: MEDIUM
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: License claims by file.
  - trend_query: N/A, current repo state.
  - ratio_check: License claims vs license files.
  - causal_upstream: N/A
  - causal_downstream: [E-501]

### E-501: Markdown Structure Is Mechanically Healthy

- **Expectation**: Markdown code fences are balanced, no trailing whitespace is introduced, and generated workflow artifacts are included in the project map or intentionally excluded.
- **Measurement**: Run code fence pairing check and `git diff --check`.
- **Threshold**:
  - PASS: Fence check and diff whitespace check pass.
  - WARN: Non-blocking formatting issue in generated audit report only.
  - FAIL: Unbalanced fences or whitespace errors in tracked docs.
- **Severity**: MEDIUM
- **Metric Type**: snapshot
- **Deep Dive Metadata**:
  - distribution_query: Formatting failures by file.
  - trend_query: N/A, current repo state.
  - ratio_check: Healthy markdown files vs total markdown files.
  - causal_upstream: [E-102]
  - causal_downstream: N/A

### E-502: Self-Audit Produces Reproducible Artifacts

- **Expectation**: The repository can audit itself with `.product-audit/EXPECTATIONS.md`, `.product-audit/audit.sh`, and timestamped reports.
- **Measurement**: Check self-audit artifacts and run `.product-audit/audit.sh`.
- **Threshold**:
  - PASS: Audit script exits 0 or 1 with a report and no infrastructure crash.
  - WARN: Report generated but one manual check remains.
  - FAIL: Self-audit artifacts missing or script crashes before reporting.
- **Severity**: HIGH
- **Metric Type**: incremental
- **Deep Dive Metadata**:
  - distribution_query: Self-audit artifacts by directory.
  - trend_query: Compare reports across rounds.
  - ratio_check: Expectations reported vs total expectations.
  - causal_upstream: [E-301, E-302, E-303, E-304, E-305]
  - causal_downstream: N/A

---

## Coverage Manifest

| # | Source File | Goal | Line/Section | Expectations Generated | Coverage |
|---|---|---|---|---|---|
| 1 | SKILL.md | Valid router and phase contract | Entrypoint | E-101, E-102 | Covered |
| 2 | SKILL.md / README | Expert-panel audit support | Expert Panel Mode | E-202, E-203 | Covered |
| 3 | README / project-type-profiles | Non-code artifact audit support | What it is / overlays | E-201 | Covered |
| 4 | phases / gates | Gate and phase consistency | Phase 5 / Gate 5 | E-301 | Covered |
| 5 | phases / scoring | Coverage and scoring integrity | Phase 2 / scoring formula | E-302 | Covered |
| 6 | phases | Resumable audit state | audit_dir references | E-303 | Covered |
| 7 | templates / phases | Condition syntax consistency | Condition field | E-304 | Covered |
| 8 | phase-2 | Script generation quality | code examples | E-305 | Covered |
| 9 | diagnosis / docs/adr | Research-backed architecture change | boost artifacts | E-401 | Covered |
| 10 | README.md / README.zh.md | User-facing docs current | project map | E-402 | Covered |
| 11 | README.md / README.zh.md | License claim | License section | E-403 | Covered |
| 12 | all markdown | Mechanical health | formatting | E-501 | Covered |
| 13 | .product-audit | Self-audit reproducibility | audit artifacts | E-502 | Covered |

### Summary

- Total goals extracted: 13
- Goals with expectations: 13 (100%)
- Goals not covered: 0
