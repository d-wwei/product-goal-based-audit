# Expert Role Taxonomy

Use this reference when configuring an audit panel. Select roles from audit goals, project type, risk, and available artifacts. A role is active only when it has evidence to inspect or an explicit user goal.

## Role Selection

Start with the base panel, then add conditional roles.

Base panel for most software projects:

| Role | Include when | Primary question |
|---|---|---|
| Product and requirements auditor | README, PRD, spec, roadmap, user stories, acceptance criteria, or ambiguous goals exist | Does the project promise the right thing, clearly enough to verify? |
| Architecture auditor | Design docs, services, modules, interfaces, data flows, or major quality tradeoffs exist | Will the structure support the promised qualities and changes? |
| Engineering implementation auditor | Source code, build config, API routes, CLI commands, SDK exports, or migrations exist | Does the implementation actually match the promise? |
| Test strategy auditor | Tests, test plans, QA docs, issue templates, or release criteria exist | Would the test system catch the failures that matter? |
| Security auditor | Auth, user data, secrets, network exposure, dependencies, supply chain, payments, or multi-tenant behavior exists | Can the system be abused or shipped insecurely? |
| Reliability and operations auditor | Services, jobs, pipelines, production deployments, SLOs, alerts, queues, or scheduled work exist | Will it keep working and recover when it does not? |

Conditional roles:

| Role | Include when | Primary question |
|---|---|---|
| Performance and scalability auditor | Latency, throughput, bundle size, capacity, cost, resource, or load claims exist | Does the system meet performance promises under realistic load? |
| Data and analytics auditor | Databases, ETL, ML datasets, reporting, event pipelines, or migrations exist | Is the data correct, fresh, traceable, and safe to transform? |
| UX and accessibility auditor | User-facing UI, docs portal, onboarding flow, or interactive CLI exists | Can target users complete tasks successfully and inclusively? |
| Delivery and DevOps auditor | CI/CD, release automation, deployment scripts, environments, or rollback paths exist | Can the team ship changes safely and repeatedly? |
| Compliance and privacy auditor | PII, regulated domain, audit logs, retention, consent, or policy docs exist | Are obligations identified and evidenced? |
| Documentation and developer experience auditor | Public API, SDK, CLI, onboarding, runbook, integration guide, or examples exist | Can intended users and maintainers succeed from the docs? |
| AI behavior auditor | LLM prompts, agents, tools, memory, RAG, evaluations, or generated content exist | Are AI behaviors measurable, bounded, explainable, and evaluated? |
| Business and Launch Readiness auditor | Pre-launch, pricing, growth, support, customer promises, or go-to-market docs exist | Is the product ready for real users and support load? |

## Role Audit Packets

Each active role receives the same packet structure:

```markdown
## Audit Packet: {role}

Audit goal: {goal}
Project type: {type}
Primary artifacts: {paths}
Relevant expectations: {E-ids}
Known risk areas: {list}
Questions to answer:
1. {role-specific question}
2. {role-specific question}
3. {role-specific question}

Output:
- Findings table
- Evidence paths and commands
- Confidence per finding: high | medium | low
- Missing evidence
- Disagreements with other roles, if known
```

## Role Focus

### Product and Requirements Auditor

Evidence:
- README, PRD, roadmap, user stories, design brief, acceptance criteria, customer promises.

Checks:
- Goals are explicit, current, non-conflicting, and testable.
- Acceptance criteria exist for core promises.
- Non-goals, assumptions, and user segments are stated.
- Requirements trace to tests, APIs, screens, jobs, or operational metrics.
- Important claims are not hidden only in marketing copy.

Output:
- Requirement gaps.
- Ambiguous promises.
- Missing acceptance criteria.
- Traceability map from promise to expectation.

### Architecture Auditor

Evidence:
- Architecture docs, module graph, API boundaries, data flow, dependency graph, deployment topology.

Checks:
- Quality attributes are stated as scenarios: stimulus, environment, response, measure.
- Tradeoffs are explicit: performance vs consistency, security vs usability, flexibility vs simplicity.
- Critical dependencies and failure modes are visible.
- Boundaries match team and runtime ownership.
- Data and control flow support the promised product behavior.

Output:
- Architecture risk list.
- Tradeoff matrix.
- Missing decision records.
- Fragile coupling and hidden dependency findings.

### Engineering Implementation Auditor

Evidence:
- Source code, configs, build files, tests, migrations, generated artifacts, public interfaces.

Checks:
- Implementation maps to the mined expectations.
- Public interfaces match docs and examples.
- Error handling, input validation, migration behavior, and compatibility are covered.
- Shared modules have clear ownership and stable contracts.
- Code paths required by critical promises are actually wired.

Output:
- Implementation mismatch findings.
- Dead, unreachable, or partially wired features.
- Build and static verification evidence.

### Test Strategy Auditor

Evidence:
- Unit/integration/e2e tests, test plans, test cases, fixtures, CI checks, bug templates.

Checks:
- Critical requirements have tests at the right level.
- Tests include negative, boundary, failure, permission, migration, and recovery paths.
- Test data reflects realistic cases.
- Defects can be classified, reproduced, and linked to expectations.
- Manual-only checks are intentional and tracked.

Output:
- Coverage-to-risk matrix.
- Missing high-value tests.
- False confidence risks, including happy-path-only suites.

### Security Auditor

Evidence:
- Auth flows, permission checks, dependency manifests, secrets handling, deployment config, threat models, logs.

Checks:
- Authentication, authorization, session, input, output, crypto, and secrets expectations exist where relevant.
- Dependency and supply-chain risks are visible.
- Security controls are testable and mapped to concrete evidence.
- Failure modes do not leak data or privilege.
- Security is present across design, implementation, verification, and operations.

Output:
- Security control gaps.
- Threat scenarios.
- Verification evidence and missing evidence.

### Reliability and Operations Auditor

Evidence:
- SLOs, monitoring, alerts, logs, incidents, runbooks, queues, jobs, deployment records.

Checks:
- SLIs measure user-relevant behavior.
- SLOs and error budgets exist for critical service promises.
- Monitoring supports trends, comparison, alerting, dashboards, and retrospective debugging.
- Alerts are actionable and low-noise.
- Recovery paths, backfills, retries, and incident handling are documented and tested.

Output:
- Operational readiness findings.
- SLI/SLO gap list.
- Alert and runbook quality findings.

### Performance and Scalability Auditor

Evidence:
- Benchmarks, load tests, bundle stats, DB indexes, cache strategy, profiling data, capacity plans.

Checks:
- Performance claims have workload models.
- Latency, throughput, resource, and capacity thresholds are specific.
- Performance is measured under expected and stress conditions.
- Regression detection exists.
- Bottlenecks and scaling cliffs are identified.

Output:
- Workload model.
- Performance risk list.
- Capacity and regression findings.

### Data and Analytics Auditor

Evidence:
- Schema, migrations, lineage, ETL jobs, validation rules, dashboards, event contracts.

Checks:
- Data freshness, completeness, consistency, uniqueness, and lineage are measured.
- Migrations are reversible or safely forward-only.
- Backfills and failure recovery are specified.
- Reports are traceable to source definitions.
- Privacy and retention expectations exist where data is sensitive.

Output:
- Data quality findings.
- Lineage and freshness map.
- Migration and backfill risks.

### UX and Accessibility Auditor

Evidence:
- UI screens, flows, prototypes, copy, docs, accessibility reports, analytics, support tickets.

Checks:
- Core user journeys can be completed.
- Accessibility criteria are testable and appropriate to the product.
- Error states, empty states, loading, mobile, keyboard, and assistive-technology behavior are considered.
- Product copy matches actual behavior.

Output:
- Journey risks.
- Accessibility findings.
- Usability evidence gaps.

### Delivery and DevOps Auditor

Evidence:
- CI/CD workflows, deployment scripts, release notes, environment config, rollback docs, versioning.

Checks:
- Builds, tests, deployments, and rollbacks are reproducible.
- Lead time, deployment frequency, failed deployment recovery, change fail rate, and rework are measurable when relevant.
- Environment drift and secret/config handling are controlled.
- Release gates match product risk.

Output:
- Delivery risk findings.
- Release safety map.
- Missing automation or rollback evidence.

### Documentation and Developer Experience Auditor

Evidence:
- README, guides, API docs, examples, generated docs, changelog, runbooks.

Checks:
- Setup path works from a clean environment.
- Examples are current and executable.
- Public APIs, flags, environment variables, and error cases are documented.
- Operational docs support debugging and recovery.

Output:
- Doc-to-behavior mismatch list.
- Onboarding friction findings.
- Missing examples and runbook gaps.

### AI Behavior Auditor

Evidence:
- Prompts, agent instructions, tool schemas, evals, traces, memory stores, RAG pipelines.

Checks:
- Promised AI behavior has eval cases.
- Tool and memory boundaries are explicit.
- Retrieval quality, hallucination risk, refusal behavior, and user intent handling are tested.
- Agent loops have stop conditions and recovery paths.

Output:
- Behavior risk list.
- Eval coverage matrix.
- Tool/memory boundary findings.

## Goal-to-Role Presets

| Audit goal | Recommended roles |
|---|---|
| `pre-launch` | Product, Architecture, Engineering, Test, Security, Reliability, UX, Delivery, Documentation |
| `security` | Security, Architecture, Engineering, Test, Reliability, Compliance |
| `spec-review` | Product, Architecture, Test, UX, Compliance if regulated |
| `test-plan-review` | Test, Product, Engineering, Security, Reliability, Data if relevant |
| `architecture-review` | Architecture, Reliability, Performance, Security, Data, Delivery |
| `runtime-health` | Reliability, Performance, Security, Delivery, Data |
| `developer-experience` | Documentation, Engineering, Delivery, Test |
| `ai-agent-system` | Product, AI Behavior, Security, Reliability, Data, Test, Architecture |

## Role Output Schema

Every role output uses this table before prose:

| ID | Finding | Evidence | Severity | Confidence | Role | Cross-check |
|---|---|---|---|---|---|---|
| R-{role}-{seq} | Concise claim | File/command/data | CRITICAL/HIGH/MEDIUM/LOW | high/medium/low | role | duplicate/unique/conflicts |

Evidence standards:
- Prefer direct file paths, commands, test output, query results, screenshots, traces, or versioned docs.
- Mark inference explicitly when evidence is indirect.
- Record missing evidence as a finding when absence prevents verification of a core promise.
