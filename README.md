[English](README.md) | [中文](README.zh.md)

# product-goal-based-audit

Audit any software project against its own design promises — extract expectations from docs, score the system, and iterate until reality matches intent.

## Why this exists

This skill was born from a real audit of [Agent Recall](https://github.com/anthropics/agent-recall), an AI memory system. The system's design docs promised 62 capabilities. When I actually measured them, it scored **D grade (41%)**.

That number alone wasn't the interesting part. What was interesting was how invisible the problems were before measuring:

- A surface-level check said **B grade (86%)**. Most things "worked" — processes ran, APIs responded, data existed.
- But **76% of sessions were crashing silently** (status: `interrupted`). The session manager looked healthy from the outside.
- The compilation engine — a core feature described across multiple design docs — had run **exactly once. Ever.** A cumulative check (count > 0) said PASS.
- The knowledge graph had **139 nodes connected by 1 edge**. Entity count looked fine. The graph was structurally dead.

The insight: **PASS/FAIL scores lie.** A system can look fine while its core value proposition is broken. A "count > 0" check on a pipeline that ran once 30 days ago still says PASS. An API that returns 200 on every call can have 99% of its downstream operations failing.

The fix was not "audit harder." It was:
1. Extract **quantifiable expectations** from the project's own docs (not generic checklists)
2. Go **deeper than surface scores** — check distributions, trends, ratios, and causal chains
3. Structure the fix process so it **doesn't break things** — dependency graphs, execution rounds, regression tracking
4. **Know when to stop** — bounded iteration with rollback triggers

After 4 rounds of audit-diagnose-fix-verify, Agent Recall reached **A grade (96.5%)**. This skill is that process, generalized.

## What it is

An agent skill made of markdown workflow files. No runtime dependencies. No build step. Install it, invoke `/product-goal-based-audit full`, and it walks the agent through 7 phases:

**Mine** → **Instrument** → **Audit** → **Deep Dive** → **Diagnose** → **Prescribe** → **Verify**

Each phase has an exit gate. Gates are binary checklists — every item passes or you don't proceed.

Supports 5 software project types: backend services, frontend apps, CLI tools, SDK/libraries, and data pipelines. It can also audit non-code artifacts such as specs, test plans, architecture documents, PRDs, and release checklists by treating them as promises to verify.

## Key features

These are the things that make this different from "run a linter and check the boxes."

### Goal-derived expectations

The skill reads your project's README, DESIGN.md, test files, API routes, and CI config. It extracts what the project *claims* to do, classifies each claim as a real current commitment, roadmap item, marketing/vision claim, ambiguous conflict, external dependency, or non-commitment context, then asks the user to confirm the actual commitment scope before final expectations are trusted. Not a generic checklist — your project's own confirmed promises, turned against it.

If the user wants a trial run before confirmation, the audit is marked `provisional` in expectations, reports, and state.

### Deep Dive beyond PASS/FAIL

Every expectation carries metadata for 5 deeper checks:

| Check | What it catches | Example red flag |
|-------|----------------|-----------------|
| **Distribution** | Data concentrated in one batch or source | 87% of pipeline runs from a single 2-hour window |
| **Trend** | A PASS metric that is declining toward FAIL | Success rate: 98% → 91% → 84% over 3 weeks |
| **Ratio** | Related metrics wildly out of proportion | 139 entities / 1 relationship |
| **Status distribution** | System not finishing work | completed=1%, interrupted=99% |
| **Causal chain** | Upstream OK but downstream all failing | Deployment PASS, but every service it deploys is down |

PASS expectations are analyzed *first*. A surface PASS with a declining trend is more dangerous than an obvious FAIL.

### Expert panel audits

The skill can configure specialist audit roles from the audit goal and artifact set: product/requirements, architecture, engineering, test strategy, security, reliability/operations, performance, data, UX/accessibility, delivery/DevOps, compliance/privacy, documentation/DX, and AI behavior.

When the runtime supports subagents, those roles can run as independent audit passes. If not, the same process can run sequentially. High-risk expectations are duplicate-reviewed, disagreements are recorded in a ledger, and the final report distinguishes confirmed, conflicted, unique, and unsupported findings.

### Audit-of-audit

The workflow reviews itself before its results are trusted:

- Phase 1 reviews commitment mining before user confirmation.
- Phase 2 reviews the generated audit script for missing checks, false PASS risk, severity/Condition loss, dry-run behavior, tamper detection, and scoring bugs.
- Phase 3 reviews the generated report by independently checking result count, totals, score, grade, CRITICAL blocker status, evidence sufficiency, and confirmed/provisional scope.

Audit outcomes are labelled `trusted`, `provisional`, or `blocked`.

### Adversarial benchmark cases

Workflow upgrades can be validated against adversarial cases under `benchmarks/adversarial/`: roadmap traps, marketing traps, hidden critical promises, conflicting docs, fake PASS scripts, CRITICAL downgrades, manual coverage inflation, cumulative metric traps, pretty but wrong reports, expert disagreement, document-only specs, and external dependency boundaries.

Run the deterministic suite with:

```bash
benchmarks/adversarial/run-benchmarks.sh
```

Reports are written under `.product-audit/benchmark-runs/`.

The GitHub Actions workflow in `.github/workflows/audit-regression.yml` runs the adversarial benchmark, the Chinese spec review audit, and the full product workflow self-audit on every push and pull request. Generated reports are uploaded as CI artifacts.

### CRITICAL blocker rule

Any CRITICAL-severity FAIL caps the grade at C, regardless of raw score. A system that scores 95% but has one broken core feature does not get an A. It gets a C with a note explaining why.

### Coverage verification gate

The audit script must implement >= 95% of defined expectations. This closes the gap from the Agent Recall audit where 26 expectations were defined, only 16 were implemented, and the system scored "100%" on the 16 it bothered to check.

### Fix dependency graph

Each fix declares `depends_on` and `conflicts_with`. Topological sort generates execution rounds. Fixes that touch the same file are sequenced by severity. No more "fix A broke B because they touched the same middleware."

### Bounded iteration

Max 5 rounds. Rollback trigger on 2 consecutive score drops. Stability exit when scores plateau within +/- 2% for 3 rounds. The skill knows when to stop, and it knows when things are getting worse.

## With this vs. without this

| Dimension | Manual code review | This tool |
|-----------|-------------------|-----------|
| **What gets checked** | What the reviewer thinks of | What the project's own docs promise |
| **Depth of analysis** | Binary PASS/FAIL per check | Distribution, trend, ratio, status, causal chain |
| **Review perspective** | One reviewer lens | Configurable expert panel with cross-validation |
| **Surface PASS detection** | Missed — if it passes, it passes | Flagged — a declining PASS is a future FAIL |
| **Cumulative metric traps** | "Count > 0? Great, it works" | "Count > 0, but last run was 30 days ago" |
| **Fix ordering** | Ad hoc, often breaks things | Dependency graph with conflict resolution |
| **Coverage tracking** | Honor system | Enforced gate: >= 95% of expectations implemented |
| **Iteration discipline** | Reviewer gets tired, stops | 5 termination rules, rollback on regression |
| **Score gaming** | Easy to inflate with low-severity passes | CRITICAL blocker caps grade regardless of total |

## How it works

### The 7 phases

| Phase | Name | What happens | Key deliverable |
|-------|------|-------------|-----------------|
| 1 | **Mine** | Reads project docs, code, and config. Extracts commitment candidates, self-reviews them, asks for user confirmation, and configures audit roles. | `COMMITMENT_REVIEW.md` + `EXPECTATIONS.md` + coverage manifest + audit panel |
| 2 | **Instrument** | Generates an executable audit script from the expectations. Self-tests with dry run and reviews the script. | Audit script + coverage verification + `AUDIT_SCRIPT_REVIEW.md` |
| 3 | **Audit** | Runs the script, scores results, reviews the report, and collects expert role findings. | Scored report + `AUDIT_RESULT_REVIEW.md` + expert finding matrix |
| 4 | **Deep Dive** | Goes beyond PASS/FAIL. Checks distribution, trends, ratios, status, causal chains, and expert disagreements. | "Surface PASS, Deep Concern" findings |
| 5 | **Diagnose** | Builds causal graph of failures. Identifies root causes vs. symptoms with role attribution. | Prioritized root causes (P0-P4) |
| 6 | **Prescribe** | Generates structured fix prompts with dependency ordering, conflict resolution, and expert evidence. | Fix plan with execution rounds |
| 7 | **Verify** | Re-audits, compares scores, detects regressions, evaluates termination rules. | Comparison report + continue/exit decision |

After Phase 7, the system either exits (success, plateau, max rounds, or rollback) or loops back to Phase 5 for another round.

### The expectation format

Every expectation follows this template:

```
### E-{category}{seq}: {Name}

- Expectation: What SHOULD be true
- Measurement: How to check (command, query, or inspection)
- Threshold:
  - PASS: {criteria}
  - WARN: {criteria}
  - FAIL: {criteria}
- Severity: CRITICAL | HIGH | MEDIUM | LOW
- Condition: {context} -> {severity}
- Metric Type: snapshot | incremental | cumulative
- Deep Dive Metadata:
  - distribution_query: {query}
  - trend_query: {query}
  - ratio_check: {related metric pair}
  - causal_upstream: [E-xxx]
  - causal_downstream: [E-xxx]
```

Three fields prevent the traps found in the Agent Recall audit:
- **Condition** — Stops silent severity downgrades (CRITICAL → INFO without justification)
- **Metric Type** — Stops cumulative metrics from hiding broken pipelines (the ">0 trap")
- **Deep Dive Metadata** — Makes deep analysis systematic instead of ad hoc

### Architecture

```
SKILL.md (router + red lines + scoring overview)
  ├── phases/phase-{1-7}-*.md    (lazy loaded per phase)
  ├── references/*.md            (loaded on demand by phase)
  └── gates/gate-checklist.md    (all 7 transition gates)
```

The router reads subcommand + project path, detects project state (has expectations? has script? has report?), and enters the appropriate phase. Each phase module is self-contained — it reads its reference files, does its work, checks its gate, and hands off.

Expert-panel references stay on demand:

```
references/expert-role-taxonomy.md      # role catalog + goal presets
references/multi-agent-orchestration.md # subagent/sequential cross-validation
references/commitment-confirmation.md   # commitment classification and user confirmation
references/audit-of-audit.md            # commitment/script/report self-review
references/adversarial-self-audit-benchmarks.md # adversarial benchmark cases
```

### Design decisions

| Decision | Why |
|----------|-----|
| **Markdown, not code** | LLM-native. No runtime, no dependencies, no build step. The skill runs inside Claude Code — markdown is the executable format. |
| **7 phases, not 3** | Deep Dive (Phase 4) and Diagnose (Phase 5) are the innovation. Without them, you get surface scores that lie. The Agent Recall audit showed an 86% score hiding 76% session crash rates. These two phases exist specifically to catch that. |
| **Bounded iteration** | Unbounded audit-fix loops waste time on diminishing returns. The 5 termination rules (success, rollback, stability, max rounds, user override) were designed after watching fix rounds 4 and 5 produce less than 1% improvement each. |
| **Gate checklists, not guidelines** | "You should verify coverage" is a suggestion. "Coverage >= 95% or you cannot proceed" is a gate. The coverage gap in the original audit (26 defined, 16 implemented) happened because verification was optional. |
| **Expectations from docs, not generic rules** | Generic security/performance checklists miss the *specific* promises a project makes. Agent Recall's knowledge graph wasn't flagged by any standard audit. It took reading the design doc ("rich interconnected knowledge graph") and measuring (1 edge) to find the gap. |

## Quick start

**Prerequisites**: Claude Code with skill support.

**1. Clone**

```bash
git clone https://github.com/d-wwei/product-goal-based-audit.git
```

**2. Install as skill**

```bash
ln -sf "$(pwd)/product-goal-based-audit" ~/.claude/skills/product-goal-based-audit
```

**3. Run**

```
/product-goal-based-audit full /path/to/your/project
```

Other entry points:

```
/product-goal-based-audit mine /path/to/project     # Extract expectations only
/product-goal-based-audit audit                      # Re-run audit (if script exists)
/product-goal-based-audit verify                     # Verify after fixes
```

If you invoke without a subcommand, the skill detects project state and picks the right starting phase.

## Project map

```
product-goal-based-audit/
├── SKILL.md                          # Entry point — router, red lines, scoring overview
│
├── phases/
│   ├── phase-1-mine.md               # Extract expectations from project docs
│   ├── phase-2-instrument.md         # Generate audit script with coverage gate
│   ├── phase-3-audit.md              # Run audit, score, apply CRITICAL blocker
│   ├── phase-4-deep-dive.md          # Distribution, trend, ratio, status, causal analysis
│   ├── phase-5-diagnose.md           # Root cause identification, causal graph
│   ├── phase-6-prescribe.md          # Structured fixes with dependency ordering
│   └── phase-7-verify.md             # Re-audit, regression detection, termination rules
│
├── references/
│   ├── expectation-template.md       # Canonical format + worked examples
│   ├── project-type-profiles.md      # Detection signals for 5 project types
│   ├── expert-role-taxonomy.md       # Expert audit roles + goal presets
│   ├── multi-agent-orchestration.md  # Subagent/sequential cross-validation
│   ├── commitment-confirmation.md    # Commitment classification + confirmation
│   ├── audit-of-audit.md             # Audit self-review layers
│   ├── adversarial-self-audit-benchmarks.md # Benchmark case format + blockers
│   ├── scoring-formula.md            # Weights, grades, CRITICAL blocker logic
│   ├── deep-dive-framework.md        # 5-check framework with query patterns
│   ├── fix-dependency-graph.md       # Topological sort + conflict resolution
│   ├── iteration-bounds.md           # 5 termination rules + regression tracking
│   └── report-templates.md           # Output formats for audit + comparison reports
│
├── gates/
│   └── gate-checklist.md             # All 7 phase-transition gates (binary checklists)
│
├── README.md
├── CHANGELOG.md
└── VERSION
```

## License

MIT
