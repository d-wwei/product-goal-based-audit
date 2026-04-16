# Changelog

## 1.0.0 (2026-04-15)

### Added
- 7-phase audit workflow: Mine, Instrument, Audit, Deep Dive, Diagnose, Prescribe, Verify
- Expectation template with Condition, Metric Type, and Deep Dive Metadata fields
- CRITICAL blocker rule: any CRITICAL FAIL caps grade at C maximum
- Coverage verification gate: audit script must cover >= 95% of defined expectations
- 5 project type profiles: backend-service, frontend-app, cli-tool, sdk-library, data-pipeline
- Fix dependency graph with topological execution ordering (depends_on / conflicts_with)
- Bounded iteration: max 5 rounds, rollback on 2 consecutive score drops
- Tamper detection: SHA-256 hashes on audit infrastructure files
- 7 phase-transition gate checklists

### Origin
Abstracted from a real audit of Agent Recall (AI memory system), which improved from
D grade (41%) to A grade (96.5%) through 4 iterative audit-fix-verify rounds.
