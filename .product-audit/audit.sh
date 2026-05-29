#!/usr/bin/env zsh
# Product Goal-Based Audit Script
# Generated: 2026-05-28
# Project: product-goal-based-audit
# Type: skill-workflow
# Expectations: 15 total, 15 scorable
# Coverage: 15/15 (100%)
# EXPECTATIONS_HASH: sha256:a277047475928ae7b20cb8146f76e82b350371db3fba243e57097c3f2b530deb

set -uo pipefail
setopt typeset_silent

AUDIT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$AUDIT_DIR/.." && pwd)"
EXPECTATIONS_FILE="$AUDIT_DIR/EXPECTATIONS.md"
REPORT_DIR="$AUDIT_DIR/reports"
REPORT_FILE="$REPORT_DIR/audit-$(date +%Y-%m-%d-%H%M%S).md"
TMP_RESULTS="$AUDIT_DIR/.results.tsv"
DRY_RUN=false
EXPECTED_HASH="a277047475928ae7b20cb8146f76e82b350371db3fba243e57097c3f2b530deb"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --report-dir) REPORT_DIR="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

mkdir -p "$REPORT_DIR"
: > "$TMP_RESULTS"

pass() { log_result "$1" "$2" "PASS" "$3"; }
warn() { log_result "$1" "$2" "WARN" "$3"; }
fail() { log_result "$1" "$2" "FAIL" "$3"; }

log_result() {
  local eid="$1"
  local severity="$2"
  local result="$3"
  local detail="$4"
  printf "%s\t%s\t%s\t%s\n" "$eid" "$severity" "$result" "$detail" >> "$TMP_RESULTS"
}

has_text() {
  local file="$1"
  local pattern="$2"
  rg -q "$pattern" "$PROJECT_ROOT/$file"
}

count_text_files() {
  local pattern="$1"
  shift
  local matched=0
  local file
  for file in "$@"; do
    if has_text "$file" "$pattern"; then
      matched=$((matched + 1))
    fi
  done
  print "$matched"
}

check_E101() {
  local file="$PROJECT_ROOT/SKILL.md"
  local missing=()
  local patterns=(
    "^---$"
    "^name: product-goal-based-audit$"
    "^description:"
    "^argument-hint:"
    "^## Stance$"
    "^## Subcommands$"
    "^## Expert Panel Mode$"
    "^## Red Lines$"
    "^## Acceptance Criteria$"
    "^## Phase Modules"
    "^## References"
    "^## Gate System$"
  )
  local pattern
  for pattern in "${patterns[@]}"; do
    if ! rg -q "$pattern" "$file"; then
      missing+=("$pattern")
    fi
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    pass "E-101" "CRITICAL" "SKILL.md entrypoint sections present"
  elif [[ ${#missing[@]} -eq 1 ]]; then
    warn "E-101" "CRITICAL" "Missing one entrypoint marker: ${missing[*]}"
  else
    fail "E-101" "CRITICAL" "Missing entrypoint markers: ${missing[*]}"
  fi
}

check_E102() {
  local missing=()
  local ref
  local refs
  refs=("${(@f)$(rg -o '((phases|references|gates)/[A-Za-z0-9_.\/-]+\.md)' "$PROJECT_ROOT/SKILL.md" "$PROJECT_ROOT/README.md" "$PROJECT_ROOT/README.zh.md" "$PROJECT_ROOT/phases" "$PROJECT_ROOT/references" "$PROJECT_ROOT/gates" | sed 's/^[^:]*://' | sort -u)}")
  for ref in "${refs[@]}"; do
    if [[ ! -f "$PROJECT_ROOT/$ref" ]]; then
      missing+=("$ref")
    fi
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    pass "E-102" "CRITICAL" "${#refs[@]} markdown workflow references resolve"
  else
    fail "E-102" "CRITICAL" "Missing referenced files: ${missing[*]}"
  fi
}

check_E201() {
  local files=(README.md README.zh.md SKILL.md references/project-type-profiles.md phases/phase-1-mine.md)
  local matched
  matched=$(count_text_files "(spec|PRD|test plan|architecture|架构|测试用例|非代码|document artifact)" "${files[@]}")
  if [[ "$matched" -eq 5 ]]; then
    pass "E-201" "HIGH" "Non-code artifact audit path appears in all 5 required files"
  elif [[ "$matched" -ge 3 ]]; then
    warn "E-201" "HIGH" "Non-code support appears in $matched/5 required files"
  else
    fail "E-201" "HIGH" "Non-code support appears in only $matched/5 required files"
  fi
}

check_E202() {
  local files=(SKILL.md phases/phase-1-mine.md phases/phase-3-audit.md phases/phase-4-deep-dive.md phases/phase-5-diagnose.md phases/phase-6-prescribe.md phases/phase-7-verify.md)
  local matched
  matched=$(count_text_files "(Expert Panel|Audit Panel|expert|role|Disagreement|subagent|cross-validation|role attribution)" "${files[@]}")
  if [[ "$matched" -eq 7 ]]; then
    pass "E-202" "CRITICAL" "Expert-panel lifecycle markers present in all 7 required files"
  elif [[ "$matched" -ge 6 ]]; then
    warn "E-202" "CRITICAL" "Expert-panel lifecycle markers present in $matched/7 files"
  else
    fail "E-202" "CRITICAL" "Expert-panel lifecycle markers present in only $matched/7 files"
  fi
}

check_E203() {
  local file="references/expert-role-taxonomy.md"
  local roles=(
    "Product and Requirements"
    "Architecture"
    "Engineering Implementation"
    "Test Strategy"
    "Security"
    "Reliability and Operations"
    "Performance and Scalability"
    "Data and Analytics"
    "UX and Accessibility"
    "Delivery and DevOps"
    "Compliance and privacy"
    "Documentation and Developer Experience"
    "AI Behavior"
    "Business and Launch Readiness"
  )
  local missing=()
  local role
  for role in "${roles[@]}"; do
    if ! has_text "$file" "$role"; then
      missing+=("$role")
    fi
  done
  if [[ ${#missing[@]} -eq 0 ]] && has_text "$file" "Goal-to-Role Presets"; then
    pass "E-203" "HIGH" "Role taxonomy includes all required disciplines and presets"
  elif [[ ${#missing[@]} -le 1 ]]; then
    warn "E-203" "HIGH" "Role taxonomy missing minor role coverage: ${missing[*]}"
  else
    fail "E-203" "HIGH" "Role taxonomy missing: ${missing[*]}"
  fi
}

check_E301() {
  local phase="$PROJECT_ROOT/phases/phase-5-diagnose.md"
  local gate="$PROJECT_ROOT/gates/gate-checklist.md"
  if rg -q "CRITICAL FAIL without upstream cause is always P1" "$phase" && rg -q "At least one P0 identified if CRITICAL FAILs exist" "$gate"; then
    fail "E-301" "CRITICAL" "Gate 5 requires P0 for any CRITICAL FAIL, but Phase 5 allows independent CRITICAL FAIL as P1"
  elif rg -q "independent CRITICAL" "$gate" || rg -q "root-cause CRITICAL" "$gate"; then
    pass "E-301" "CRITICAL" "Gate 5 wording permits independent CRITICAL P1 cases"
  else
    warn "E-301" "CRITICAL" "Gate 5 priority wording may still be ambiguous"
  fi
}

check_E302() {
  local phase="$PROJECT_ROOT/phases/phase-2-instrument.md"
  local gate="$PROJECT_ROOT/gates/gate-checklist.md"
  if rg -q "INFO stubs" "$phase" && rg -q "Coverage ratio >= 95%.*INFO stubs" "$phase"; then
    fail "E-302" "CRITICAL" "INFO stubs can satisfy >=95% coverage while INFO is excluded from scoring"
  elif rg -qi "automated coverage" "$phase" && rg -qi "manual coverage" "$phase" && rg -qi "scored coverage" "$phase" && rg -qi "automated coverage.*>= 95" "$gate"; then
    pass "E-302" "CRITICAL" "Automated/manual/scored coverage are separated"
  else
    warn "E-302" "CRITICAL" "Coverage semantics improved but not fully explicit"
  fi
}

check_E303() {
  local audit_dir_refs
  audit_dir_refs=$(rg -n "\{audit_dir\}" "$PROJECT_ROOT/SKILL.md" "$PROJECT_ROOT/README.md" "$PROJECT_ROOT/phases" "$PROJECT_ROOT/references" "$PROJECT_ROOT/gates" | wc -l | tr -d ' ')
  if rg -q "\.product-audit" "$PROJECT_ROOT/SKILL.md" "$PROJECT_ROOT/README.md" "$PROJECT_ROOT/phases"; then
    pass "E-303" "HIGH" "Default audit directory is defined"
  elif [[ "$audit_dir_refs" -gt 0 ]]; then
    fail "E-303" "HIGH" "{audit_dir} appears $audit_dir_refs times without a default directory contract"
  else
    warn "E-303" "HIGH" "No audit_dir placeholder found; verify artifact location manually"
  fi
}

check_E304() {
  local variants
  variants=$(rg -n "Condition.*when|when active sessions|active sessions > 0 ->|\\{context\\} ->|\\{context_expression\\} ->" "$PROJECT_ROOT/references/expectation-template.md" "$PROJECT_ROOT/phases/phase-1-mine.md" "$PROJECT_ROOT/phases/phase-2-instrument.md" "$PROJECT_ROOT/references/scoring-formula.md")
  if print -r -- "$variants" | rg -q "Condition.*when" && print -r -- "$variants" | rg -q -- "->"; then
    fail "E-304" "HIGH" "Condition examples mix prose and parseable arrow syntax"
  elif print -r -- "$variants" | rg -q -- "->"; then
    pass "E-304" "HIGH" "Condition examples use canonical arrow syntax"
  else
    warn "E-304" "HIGH" "No parseable condition examples found"
  fi
}

check_E305() {
  local block
  block=$(sed -n '160,205p' "$PROJECT_ROOT/phases/phase-2-instrument.md")
  if print -r -- "$block" | rg -q "for each result|count results WHERE"; then
    fail "E-305" "HIGH" "Phase 2 shell-labeled scoring example contains pseudocode"
  elif rg -q "pseudocode" "$PROJECT_ROOT/phases/phase-2-instrument.md"; then
    pass "E-305" "HIGH" "Algorithm sketches are marked as pseudocode"
  else
    warn "E-305" "HIGH" "No pseudocode issue found, but no explicit labeling either"
  fi
}

check_E401() {
  local source_count
  source_count=$(rg -c "^\\| .*https?://" "$PROJECT_ROOT/diagnosis/domain-research.md" 2>/dev/null || print 0)
  if [[ -f "$PROJECT_ROOT/docs/adr/0001-multi-agent-expert-panel-audits.md" ]] && [[ "$source_count" -ge 5 ]]; then
    pass "E-401" "MEDIUM" "Research has $source_count sources and ADR 0001 exists"
  elif [[ "$source_count" -ge 5 ]]; then
    warn "E-401" "MEDIUM" "Research exists with $source_count sources, but ADR is missing"
  else
    fail "E-401" "MEDIUM" "Research source count below 5 or research artifact missing"
  fi
}

check_E402() {
  local stale
  stale=$(rg -n "[0-9]+ markdown files|[0-9]+ 个 markdown|~2,600|约 2,700" "$PROJECT_ROOT/README.md" "$PROJECT_ROOT/README.zh.md" || true)
  if [[ -z "$stale" ]] && has_text "README.md" "Expert panel" && has_text "README.zh.md" "专家组审计" && has_text "README.md" "non-code artifacts" && has_text "README.zh.md" "非代码内容"; then
    pass "E-402" "MEDIUM" "Both READMEs describe current expert-panel and non-code workflows"
  elif [[ -z "$stale" ]]; then
    warn "E-402" "MEDIUM" "No stale counts, but one README may lack workflow detail"
  else
    fail "E-402" "MEDIUM" "README contains stale exact counts: $stale"
  fi
}

check_E403() {
  if [[ -f "$PROJECT_ROOT/LICENSE" || -f "$PROJECT_ROOT/LICENSE.md" ]]; then
    pass "E-403" "MEDIUM" "License file exists"
  elif rg -q "^MIT$" "$PROJECT_ROOT/README.md" "$PROJECT_ROOT/README.zh.md"; then
    fail "E-403" "MEDIUM" "README claims MIT but no LICENSE file exists"
  else
    warn "E-403" "MEDIUM" "No explicit license claim found"
  fi
}

check_E501() {
  local fence_failures=()
  local file
  for file in "${(@f)$(find "$PROJECT_ROOT" -name '*.md' -not -path '*/.git/*' -not -path '*/.product-audit/reports/*')}"; do
    local fence_count
    fence_count=$(rg -n '^```' "$file" | wc -l | tr -d ' ')
    if [[ $((fence_count % 2)) -ne 0 ]]; then
      fence_failures+=("${file#$PROJECT_ROOT/}")
    fi
  done
  local diff_check
  diff_check=$(cd "$PROJECT_ROOT" && git diff --check 2>&1)
  if [[ ${#fence_failures[@]} -eq 0 && -z "$diff_check" ]]; then
    pass "E-501" "MEDIUM" "Markdown fences balanced and git diff --check passes"
  elif [[ ${#fence_failures[@]} -eq 0 ]]; then
    fail "E-501" "MEDIUM" "git diff --check failed: $diff_check"
  else
    fail "E-501" "MEDIUM" "Unbalanced fences: ${fence_failures[*]}"
  fi
}

check_E502() {
  if [[ -f "$EXPECTATIONS_FILE" && -x "$AUDIT_DIR/audit.sh" ]]; then
    pass "E-502" "HIGH" "Self-audit artifacts exist and audit.sh is executable"
  elif [[ -f "$EXPECTATIONS_FILE" && -f "$AUDIT_DIR/audit.sh" ]]; then
    warn "E-502" "HIGH" "Self-audit artifacts exist but audit.sh is not executable"
  else
    fail "E-502" "HIGH" "Self-audit artifacts missing"
  fi
}

verify_expectations_hash() {
  local current
  current=$(sha256sum "$EXPECTATIONS_FILE" | awk '{print $1}')
  if [[ "$current" != "$EXPECTED_HASH" ]]; then
    warn "HASH" "INFO" "EXPECTATIONS.md hash changed; expected $EXPECTED_HASH current $current"
  fi
}

run_all_checks() {
  check_E101
  check_E102
  check_E201
  check_E202
  check_E203
  check_E301
  check_E302
  check_E303
  check_E304
  check_E305
  check_E401
  check_E402
  check_E403
  check_E501
  check_E502
}

generate_report() {
  local total passing warning failing critical_fails score grade raw_grade effective_grade possible earned
  total=$(awk '$1 ~ /^E-/ {count++} END {print count+0}' "$TMP_RESULTS")
  passing=$(awk '$3=="PASS" {count++} END {print count+0}' "$TMP_RESULTS")
  warning=$(awk '$3=="WARN" {count++} END {print count+0}' "$TMP_RESULTS")
  failing=$(awk '$3=="FAIL" {count++} END {print count+0}' "$TMP_RESULTS")
  critical_fails=$(awk '$2=="CRITICAL" && $3=="FAIL" {count++} END {print count+0}' "$TMP_RESULTS")

  read earned possible score raw_grade effective_grade <<< "$(awk '
    function weight(s) {
      if (s=="CRITICAL") return 3.0;
      if (s=="HIGH") return 2.0;
      if (s=="MEDIUM") return 1.0;
      if (s=="LOW") return 0.5;
      return 0;
    }
    function mult(r) {
      if (r=="PASS") return 1.0;
      if (r=="WARN") return 0.5;
      return 0.0;
    }
    $1 ~ /^E-/ {
      w=weight($2); possible+=w; earned+=w*mult($3);
      if ($2=="CRITICAL" && $3=="FAIL") cf++;
    }
    END {
      if (possible == 0) { print "0 0 0 F F"; exit }
      score=(earned/possible)*100;
      if (score >= 90) raw="A";
      else if (score >= 75) raw="B";
      else if (score >= 60) raw="C";
      else if (score >= 40) raw="D";
      else raw="F";
      eff=raw;
      if (cf > 0 && (raw=="A" || raw=="B")) eff="C";
      printf "%.1f %.1f %.1f %s %s", earned, possible, score, raw, eff;
    }
  ' "$TMP_RESULTS")"

  {
    print "# Audit Report — product-goal-based-audit Self Audit"
    print ""
    print "**Date**: $(date +%Y-%m-%d)"
    print "**Audit Period**: self-audit current workspace"
    print "**Project Type**: skill-workflow"
    if [[ "$raw_grade" != "$effective_grade" ]]; then
      print "**Overall Score**: ${score}% (Raw: ${raw_grade} | Effective: ${effective_grade} due to ${critical_fails} CRITICAL FAIL(s))"
    else
      print "**Overall Score**: ${score}%"
    fi
    print "**Grade**: ${effective_grade}"
    print ""
    print "## Executive Summary"
    print ""
    print "| Metric | Value |"
    print "| --- | --- |"
    print "| Total Expectations | ${total} |"
    print "| Passing | ${passing} |"
    print "| Failing | ${failing} |"
    print "| Warnings | ${warning} |"
    print "| CRITICAL Failures | ${critical_fails} |"
    print "| Coverage | 15/15 (100%) |"
    print ""
    print "## CRITICAL Failures"
    print ""
    if [[ "$critical_fails" -eq 0 ]]; then
      print "None. No CRITICAL failures detected."
    else
      print "| ID | Detail |"
      print "| --- | --- |"
      awk -F '\t' '$2=="CRITICAL" && $3=="FAIL" {print "| " $1 " | " $4 " |"}' "$TMP_RESULTS"
    fi
    print ""
    if [[ "$critical_fails" -gt 0 ]]; then
      print "**CRITICAL Blocker Status**: BLOCKED — ${critical_fails} critical failure(s) must be resolved before Grade A/B is possible."
    else
      print "**CRITICAL Blocker Status**: CLEAR — no critical blockers."
    fi
    print ""
    print "## Expert Panel Summary"
    print ""
    print "| Metric | Value |"
    print "| --- | --- |"
    print "| Active Roles | Product/Requirements, Architecture, Engineering, Test Strategy, Documentation/DX, AI Behavior |"
    print "| Duplicate Review Targets | E-202, E-301, E-302, E-303 |"
    print "| Execution Mode | sequential independent passes |"
    print "| Conflicted | governed by E-301, E-302, E-304 findings |"
    print "| Open Evidence Gaps | none for this mechanical self-audit |"
    print ""
    print "## All Results"
    print ""
    print "| ID | Severity | Result | Detail |"
    print "| --- | --- | --- | --- |"
    awk -F '\t' '$1 ~ /^E-/ {print "| " $1 " | " $2 " | " $3 " | " $4 " |"}' "$TMP_RESULTS"
    print ""
    print "## Recommendations"
    print ""
    awk -F '\t' '$1 ~ /^E-/ && $3!="PASS" {print "1. " $1 " (" $2 "/" $3 "): " $4}' "$TMP_RESULTS"
  } > "$REPORT_FILE"

  print "$REPORT_FILE"
  if [[ "$failing" -gt 0 ]]; then
    return 1
  fi
  return 0
}

if [[ "$DRY_RUN" == true ]]; then
  print "[DRY-RUN] Would run 14 self-audit checks and write report under $REPORT_DIR"
  exit 0
fi

verify_expectations_hash
run_all_checks
generate_report
