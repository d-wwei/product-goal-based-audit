# Boost Synthesis: Expert Panel Upgrade

Date: 2026-05-28

This is a scoped boost, not a full constraint-enforcement pass. Constraint/red-line redesign is deferred by user request.

## Prior Artifacts

- `diagnosis/domain-research.md`: software engineering best-practice research and expert workflow mapping.
- `docs/adr/0001-multi-agent-expert-panel-audits.md`: architecture decision for adding role-based multi-agent audit passes.

## Rethinking Questions

### 1. Does the workflow need structural redesign?

Yes, but not a replacement of the 7-phase loop. The core loop remains useful. The required structural change is an expert-panel layer:

- Phase 1 selects audit goal and roles.
- Phase 3 runs independent role audit passes after the baseline script report.
- Phase 4 deep-dives role concerns and disagreements.
- Phase 5 keeps role attribution in root-cause diagnosis.
- Phase 6 carries role evidence into fix prompts.
- Phase 7 checks whether expert findings and disagreements were resolved.

### 2. Are the original principles still valid?

Yes. Goal-derived expectations, PASS/FAIL skepticism, CRITICAL blockers, coverage verification, dependency-ordered fixes, and bounded iteration still stand. The expert panel expands the evidence base and reduces blind spots; it does not replace measurable expectations.

### 3. What is the upgraded quality bar?

The previous bar was "one coherent audit report." The new bar is:

- audit roles match the goal and artifact set;
- high-risk claims receive duplicate review;
- findings include role, evidence, severity, confidence, and cross-check status;
- disagreements remain visible until adjudicated;
- diagnosis and fixes preserve role attribution and evidence;
- document-only targets such as specs and test plans can be audited without pretending they are runnable systems.

## Architecture Prescription

- Add expert role taxonomy as an on-demand reference.
- Add multi-agent orchestration as an on-demand reference with sequential fallback.
- Add document artifact overlays to project type profiles.
- Update Phase 1 to configure audit panel.
- Update Phases 3-7 to carry expert evidence, disagreement, and verification through the loop.

## Mechanical Prescription

- Keep instructions platform-portable by using "subagents" only as a capability concept and defining a sequential independent-pass fallback.
- Do not name platform-specific delegation tools.
- Update README and README.zh so users understand that the skill audits code and non-code artifacts.

## Content Prescription

- Use research-backed role coverage from requirements engineering, architecture evaluation, secure software development, testing, SRE, DevOps, accessibility, and peer review practice.
- Keep the main router short; place role catalog and orchestration details in references.
- Do not add new red lines or constraint enforcement in this scoped upgrade.
