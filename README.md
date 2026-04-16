# product-goal-based-audit

Systematic quality audit skill for Claude Code. Extracts design expectations from project docs, generates audit scripts, scores the system, and drives iterative improvement through audit-diagnose-fix-verify cycles.

## Install

```bash
ln -sf /Users/admin/Documents/AI/product-goal-based-audit ~/.claude/skills/product-goal-based-audit
```

## Quick Start

```
/product-goal-based-audit full /path/to/project    # Complete audit cycle
/product-goal-based-audit mine /path/to/project     # Extract expectations only
/product-goal-based-audit audit                     # Re-run audit (if script exists)
/product-goal-based-audit verify                    # Verify after fixes
```

## Supported Project Types

| Type | Examples |
|------|---------|
| backend-service | Express, Django, Rails, Go services with DB/API/logs |
| frontend-app | Next.js, Vite, CRA with build pipeline |
| cli-tool | Any command-line tool with documented flags |
| sdk-library | npm packages, Python libraries, Go modules |
| data-pipeline | Airflow, dbt, Prefect, custom ETL |

## 7-Phase Workflow

```
Mine → Instrument → Audit → Deep Dive → Diagnose → Prescribe → Verify
                                                                  ↓
                                                          (iterate or exit)
```

Each phase has an exit gate. Gates are documented in `gates/gate-checklist.md`.

## Key Design Principles

- **CRITICAL blocker**: Any CRITICAL-severity FAIL caps the grade at C, regardless of total score
- **Incremental over cumulative**: Expectations track "still working" not just "ever worked"
- **Deep Dive mandatory**: Surface PASS/FAIL hides structural issues; distribution/trend/ratio analysis required
- **Iteration bounded**: Max 5 rounds, rollback on 2 consecutive drops, user override for exceptions
- **Audit infrastructure is read-only**: Fixes cannot modify expectations, scripts, or reports

## File Structure

```
SKILL.md                    # Entry point and router
phases/phase-{1-7}-*.md     # Phase modules (lazy loaded)
references/*.md             # Templates, profiles, formulas
gates/gate-checklist.md     # All transition gates
```
