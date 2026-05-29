# ADR 0001: Multi-Agent Expert Panel Audits

Date: 2026-05-28

## Status

Accepted

## Context

The skill currently runs a linear audit workflow: mine expectations, generate checks, audit, deep dive, diagnose, prescribe, and verify. This works for one coherent pass, but it has two limitations:

- A single auditor can miss domain-specific risks outside its default lens.
- Different auditors can reasonably disagree when interpreting ambiguous product promises, architectural tradeoffs, or evidence quality.

Modern agent runtimes often support spawning subagents or delegated reviewers. The skill should benefit from that without requiring a specific platform mechanism.

## Decision

Add an expert-panel layer with two portable references:

- `references/expert-role-taxonomy.md` defines audit roles, inclusion triggers, evidence expectations, and role outputs.
- `references/multi-agent-orchestration.md` defines role selection, independent subagent passes, duplicate review, disagreement capture, and synthesis.

Phase 1 configures an audit panel. Phases 3 and 4 can dispatch role-specific audit passes. Phases 5 and 6 preserve role disagreement and convert it into diagnosis and fix planning.

No new red lines or constraint enforcement mechanisms are added in this change because constraint work is explicitly deferred.

## Consequences

- Audits become broader and more professional by default.
- High-risk findings can be cross-validated instead of accepted from one pass.
- Reports need an evidence matrix and disagreement ledger.
- The workflow remains portable because it says "delegate an independent pass" rather than naming platform-specific subagent tools.

## Alternatives Considered

- Add one giant checklist. Rejected because it would flatten expert judgment and increase always-loaded tokens.
- Add one new "enterprise audit" phase. Rejected because expert role selection belongs near expectation mining and evidence review, not as a late-stage appendix.
- Make all expert roles mandatory. Rejected because a CLI tool, PRD, backend service, and accessibility-heavy web app need different audit panels.

## Verification

The upgrade is complete when:

- SKILL.md references both new files.
- Phase 1 records selected audit roles.
- Phase 3 or Phase 4 describes independent role passes and cross-validation.
- Phase 5/6 preserves disagreement and role ownership through diagnosis and prescriptions.
