# Project Type Profiles

Phase 1 classifier uses these profiles to detect project type and configure audit scope.

---

## 1. backend-service

**Detection Signals**: `server.ts`/`app.ts`/`main.go`, `Dockerfile`, `routes/` or `controllers/`, `migrations/`, `docker-compose.yml`, listen on port, `express`/`fastify`/`flask`/`gin` imports

**Measurement Channels**: HTTP requests, DB queries, process status, log output, container health

**Relevant Categories**: E-1xx (infra), E-2xx (API), E-3xx (deploy), E-4xx (data), E-7xx (security), E-8xx (observability)

**Audit Script Language**: Shell (curl, psql/mysql, jq, docker)

**Example Expectations**:
- E-101: All service processes running and healthy (snapshot)
- E-201: API endpoints return expected status codes (snapshot)
- E-401: Database migrations applied and schema matches expected version (cumulative)

---

## 2. frontend-app

**Detection Signals**: `next.config.*`, `vite.config.*`, `webpack.config.*`, `components/` or `src/components/`, `pages/` or `app/`, `package.json` with react/vue/svelte/angular dep, `public/index.html`

**Measurement Channels**: Build exit code, bundle size analysis, Lighthouse scores, accessibility audit, TypeScript compilation

**Relevant Categories**: E-3xx (build), E-6xx (output/bundle), E-7xx (security headers), E-10xx (UX/a11y)

**Audit Script Language**: Node.js scripts (build tools, lighthouse CLI, axe-core)

**Example Expectations**:
- E-301: Production build completes without errors (snapshot)
- E-601: Bundle size under budget (snapshot, threshold per-route)
- E-1001: No critical accessibility violations on key pages (snapshot)

---

## 3. cli-tool

**Detection Signals**: `bin` field in package.json, `#!/usr/bin/env` shebang, `argparse`/`commander`/`yargs`/`clap`/`cobra` imports, `__main__.py`, `Makefile` with install target

**Measurement Channels**: Exit codes, stdout/stderr content, flag validation, help text, error messages

**Relevant Categories**: E-2xx (interface/flags), E-6xx (output), E-8xx (error reporting), E-9xx (help docs)

**Audit Script Language**: Shell (invoke CLI directly, capture exit codes and output)

**Example Expectations**:
- E-201: All documented flags accepted without error (snapshot)
- E-202: Invalid input produces non-zero exit code and stderr message (snapshot)
- E-901: `--help` output matches documented usage (snapshot)

---

## 4. sdk-library

**Detection Signals**: `exports` or `main`/`module` in package.json, `index.ts`/`index.js` barrel exports, `*.d.ts` files, no `server`/`listen`/`port` references, `tsconfig.json` with declaration=true, `/src/` + `/dist/` structure

**Measurement Channels**: Export surface verification, type checking, test suite, example compilation, bundle analysis

**Relevant Categories**: E-2xx (API surface), E-3xx (build/publish), E-6xx (output types/dist), E-9xx (docs/examples)

**Audit Script Language**: Node.js/TypeScript (tsc, vitest/jest, API surface enumeration)

**Example Expectations**:
- E-201: All documented exports resolve without error (snapshot)
- E-301: TypeScript compilation produces zero errors (snapshot)
- E-601: Package size under published budget and no extraneous files in dist (snapshot)

---

## 5. data-pipeline

**Detection Signals**: `airflow/`/`dags/`, `dbt_project.yml`, `*.sql` in `models/`, DAG config files, `prefect`/`dagster`/`luigi` imports, `crontab`, scheduler configs

**Measurement Channels**: Job status/history, data freshness timestamps, row counts, schema validation, DAG execution logs

**Relevant Categories**: E-4xx (data integrity), E-5xx (pipeline/jobs), E-6xx (output artifacts), E-8xx (observability)

**Audit Script Language**: SQL + Shell (query data warehouse, check job scheduler, validate schemas)

**Example Expectations**:
- E-501: All DAGs completed successfully in last scheduled window (incremental)
- E-401: Output tables have fresh data within SLA (incremental)
- E-801: Pipeline failure alerts configured and firing (snapshot)

---

## Detection Priority

When multiple profiles match (e.g., a monorepo), classify per-directory or use the dominant profile. Detection order:
1. Check root config files first (package.json, Dockerfile, dbt_project.yml)
2. Check directory structure second (routes/, components/, dags/)
3. Check import patterns third (express, react, argparse)
4. If ambiguous, ask the user or classify as the type with the most detection signals
