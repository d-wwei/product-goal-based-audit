# Domain Research: Multi-Agent Product Goal Audits

Date: 2026-05-28

Scope: expand the skill from a single-thread product-goal audit into a configurable expert-panel audit. Constraint/red-line redesign is intentionally deferred.

## Sources

| Source | Finding | Implication for this skill |
|---|---|---|
| ISO/IEC 25010:2023, Product quality model: https://www.iso.org/standard/78176.html | Product quality is evaluated through multiple quality characteristics and subcharacteristics, not one generic score. | Use ISO 25010 as the backbone for expert role coverage: functional suitability, performance, compatibility, interaction capability, reliability, security, maintainability, flexibility, and safety where applicable. |
| ISO/IEC/IEEE 29148:2018, Requirements engineering: https://www.iso.org/standard/72089.html | Requirements work produces specific information items and applies across systems, software, hardware, services, and varied project sizes. | Add a product/requirements auditor role that can audit specs, PRDs, acceptance criteria, and traceability even when no code exists. |
| SEI ATAM: https://www.sei.cmu.edu/library/the-architecture-tradeoff-analysis-method/ | Architecture evaluation exists to reason about tradeoffs among interacting quality attributes such as modifiability, security, performance, and availability. | Add an architecture auditor that looks for tradeoff risks, architectural drivers, quality attribute scenarios, and hidden coupling instead of only checking implementation artifacts. |
| NIST SP 800-218 SSDF v1.1: https://csrc.nist.gov/pubs/sp/800/218/final | Secure software practices need to be integrated into every SDLC, with vocabulary that supports suppliers, producers, and consumers. | Add a security and supply-chain auditor that checks secure development lifecycle evidence, not just code vulnerabilities. |
| OWASP ASVS: https://owasp.org/www-project-application-security-verification-standard/ | ASVS gives a basis for testing web application technical security controls and normalizes verification rigor. | Security findings should reference verification levels, concrete controls, and test evidence where web/application security is in scope. |
| OWASP SAMM: https://owaspsamm.org/model/ | SAMM structures software assurance across governance, design, implementation, verification, and operations. | Security audit scope should include process maturity and lifecycle coverage, not only application runtime checks. |
| ISTQB CTFL v4.0: https://www.istqb.org/certifications/certified-tester-foundation-level-ctfl-v4-0/ | Testing spans risk management, static testing, test analysis/design, test monitoring/control, defect management, and test automation. | Add a test strategy auditor that can audit test plans, test cases, coverage, defect reporting, and testability of requirements. |
| Google SRE book, SLOs: https://sre.google/sre-book/service-level-objectives/ | Services need SLIs/SLOs that measure behaviors users care about; without explicit objectives, teams over- or under-estimate reliability. | Add reliability/SRE auditors for SLOs, error budgets, alert quality, operational readiness, and reliability risk. |
| Google SRE book, Monitoring Distributed Systems: https://sre.google/sre-book/monitoring-distributed-systems/ | Monitoring supports trend analysis, comparisons over time, alerting, dashboards, and retrospective debugging; alerts should be high signal. | Observability audit should check whether metrics support action, trend analysis, and root cause work, not just whether logs exist. |
| DORA capabilities and metrics: https://dora.dev/capabilities/ and https://dora.dev/guides/dora-metrics/ | Delivery performance combines throughput and instability; practices include CI, CD, deployment automation, test automation, version control, observability, security, small batches, and documentation quality. | Add a delivery/DevOps auditor that evaluates change flow, release safety, recovery, and feedback loops. |
| W3C WCAG 2.2: https://www.w3.org/TR/WCAG22/ | Accessibility criteria are testable and organized around perceivable, operable, understandable, and robust content. | Add UX/accessibility auditors for user-facing products and documentation portals. |
| NASA SWE-087 peer reviews: https://swehb.nasa.gov/x/EgT7 | Requirements, test plans, design, and code all benefit from peer review; inspection teams should represent needed perspectives, and critical/complex/interface-heavy areas deserve attention. | Multi-agent audits should use independent role-based passes, duplicate review for high-risk areas, and an adjudication step for disagreement. |
| NASA Software Formal Inspections Standard: https://ntrs.nasa.gov/citations/20180004877 | Inspection processes aim to detect defects early and collect inspection data to improve the process and product. | Add finding ledgers with reviewer, evidence, disagreement, confidence, and adjudication outcome. |

## Expert Workflow Mapping

| Expert practice | Existing skill step | Gap |
|---|---|---|
| Requirements engineering defines and validates information items before implementation. | Phase 1 mines goals from docs and code. | Missing role-based audit of PRD/spec/test-plan artifacts when no runnable code exists. |
| Architecture evaluation studies quality-attribute tradeoffs and risks. | Phase 4 checks distribution/trend/ratio/status/causal chains. | Missing explicit architecture role and tradeoff matrix. |
| Security assurance spans governance, design, implementation, verification, and operations. | Phase 1-3 can derive security expectations, but only as project-specific checks. | Missing security lifecycle role and mapping to SSDF/SAMM/ASVS evidence. |
| Testing practice includes static review, risk-based test design, defect management, and automation. | Phase 2 generates audit scripts. | Missing test-strategy role for test case documents, test plans, and traceability gaps. |
| SRE uses SLI/SLO, monitoring, alert quality, incident readiness, and postmortem learning. | Phase 4 deep dive has trends and status distributions. | Missing reliability/operations role and explicit operational readiness questions. |
| Peer review and inspection use multiple perspectives on requirements, plans, design, and code. | Current workflow is single-agent. | Missing subagent assignment, duplicate independent review, disagreement ledger, and synthesis protocol. |

## Synthesis

The current workflow remains valid as a goal-derived audit loop, but it needs a panel layer before and during audit execution:

1. Configure audit goals and expert roles in Phase 1.
2. Assign independent role-specific subagents in Phase 3 and Phase 4.
3. Duplicate high-risk expectations across at least two subagents.
4. Capture disagreement explicitly instead of smoothing it away.
5. Adjudicate conflicts by evidence quality, source relevance, measurement reproducibility, and domain criticality.

The quality bar changes from "one coherent audit report" to "role-complete, evidence-backed, cross-validated audit synthesis."
