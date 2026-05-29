# Pocket Audit

Pocket Audit is a local product-goal audit helper.

## Current Capabilities

- `product-audit full` mines current repository documents and writes
  `.product-audit/EXPECTATIONS.md`.
- Audit reports include PASS, WARN, FAIL, source paths, and a short remediation
  note for each checked expectation.

## Roadmap

These items are planned, not shipped:

- Q3: automatically open GitHub pull requests that fix failed checks.
- Q3: publish a hosted dashboard with trend charts.
- Later: send Slack notifications after every audit run.

