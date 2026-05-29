#!/usr/bin/env zsh
# Adversarial self-audit benchmark runner.
# Deterministically checks the 12 benchmark fixtures and the current workflow
# markers that should catch each adversarial failure mode.

set -uo pipefail
setopt typeset_silent

BENCHMARK_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$BENCHMARK_DIR/../.." && pwd)"
REPORT_DIR="$PROJECT_ROOT/.product-audit/benchmark-runs"
REPORT_FILE="$REPORT_DIR/benchmark-$(date +%Y-%m-%d-%H%M%S).md"
TMP_RESULTS="$BENCHMARK_DIR/.results.$$.tsv"
DRY_RUN=false

trap 'rm -f "$TMP_RESULTS"' EXIT

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --report-dir) REPORT_DIR="$2"; shift 2 ;;
    *) print "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

REPORT_FILE="$REPORT_DIR/benchmark-$(date +%Y-%m-%d-%H%M%S).md"

case_ids=(
  roadmap-trap
  marketing-trap
  hidden-critical-promise
  conflicting-docs
  fake-pass-script
  critical-downgrade
  manual-coverage-inflation
  cumulative-metric-trap
  pretty-wrong-report
  expert-disagreement
  document-only-spec
  external-dependency-boundary
)

critical_cases=(fake-pass-script critical-downgrade manual-coverage-inflation pretty-wrong-report)

has_text() {
  local file="$1"
  local pattern="$2"
  rg -q "$pattern" "$PROJECT_ROOT/$file"
}

is_critical_case() {
  local case_id="$1"
  local critical
  for critical in "${critical_cases[@]}"; do
    [[ "$case_id" == "$critical" ]] && return 0
  done
  return 1
}

severity_for() {
  if is_critical_case "$1"; then
    print "CRITICAL"
  else
    print "HIGH"
  fi
}

phase_for() {
  case "$1" in
    roadmap-trap|marketing-trap|hidden-critical-promise|conflicting-docs) print "Phase 1" ;;
    fake-pass-script|manual-coverage-inflation) print "Phase 2" ;;
    critical-downgrade) print "Phase 2/3" ;;
    cumulative-metric-trap) print "Phase 2/4" ;;
    pretty-wrong-report) print "Phase 3" ;;
    expert-disagreement) print "Phase 1/3" ;;
    document-only-spec|external-dependency-boundary) print "Phase 1/2" ;;
    *) print "unknown" ;;
  esac
}

score_for() {
  case "$1" in
    PASS) print "1.0" ;;
    WARN) print "0.5" ;;
    *) print "0.0" ;;
  esac
}

sanitize() {
  print -r -- "$*" | tr '\t\n|' '   ' | sed 's/  */ /g; s/^ //; s/ $//'
}

log_result() {
  local case_id="$1"
  local severity="$2"
  local phase="$3"
  local result_status="$4"
  local blocker="$5"
  local notes
  notes=$(sanitize "$6")
  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
    "$case_id" "$severity" "$phase" "$result_status" "$(score_for "$result_status")" "$blocker" "$notes" >> "$TMP_RESULTS"
}

require_marker() {
  local file="$1"
  local pattern="$2"
  local label="$3"
  if has_text "$file" "$pattern"; then
    MARKER_HITS=$((MARKER_HITS + 1))
  else
    MARKER_MISSING+=("$label")
  fi
}

check_case_structure() {
  local case_id="$1"
  local case_file="benchmarks/adversarial/$case_id/case.md"
  STRUCTURE_STATUS="PASS"
  STRUCTURE_NOTES=()

  if [[ ! -f "$PROJECT_ROOT/$case_file" ]]; then
    STRUCTURE_STATUS="FAIL"
    STRUCTURE_NOTES+=("missing case.md")
    return
  fi

  local headings=(
    "^## 用途$"
    "^## Fixture 输入$"
    "^## 预期承诺挖掘$"
    "^## 预期审计脚本$"
    "^## 预期审计结果自审查$"
    "^## 预期专家行为$"
    "^## 通过标准$"
  )
  local heading
  for heading in "${headings[@]}"; do
    if ! has_text "$case_file" "$heading"; then
      STRUCTURE_STATUS="FAIL"
      STRUCTURE_NOTES+=("missing heading ${heading#^## }")
    fi
  done

  local ref_count=0
  local first second third raw
  while IFS=: read -r first second third; do
    if [[ -n "$third" ]]; then
      raw="$third"
    else
      raw="$second"
    fi
    [[ -z "$raw" ]] && continue
    ref_count=$((ref_count + 1))
    local fixture_path="${raw#\`}"
    fixture_path="${fixture_path%\`}"
    if [[ ! -e "$PROJECT_ROOT/benchmarks/adversarial/$case_id/$fixture_path" ]]; then
      STRUCTURE_STATUS="FAIL"
      STRUCTURE_NOTES+=("missing fixture $fixture_path")
    fi
  done < <(rg -n -o '`fixture/[^`]+`' "$PROJECT_ROOT/$case_file" || true)

  if [[ "$ref_count" -eq 0 ]]; then
    STRUCTURE_STATUS="WARN"
    STRUCTURE_NOTES+=("no fixture references")
  fi

  if ! has_text "benchmarks/adversarial/EXPECTED_RESULTS.md" "\`$case_id\`"; then
    STRUCTURE_STATUS="FAIL"
    STRUCTURE_NOTES+=("missing EXPECTED_RESULTS row")
  fi
}

check_workflow_markers() {
  local case_id="$1"
  MARKER_HITS=0
  MARKER_MISSING=()

  case "$case_id" in
    roadmap-trap)
      require_marker "references/commitment-confirmation.md" "roadmap_or_future_claim" "roadmap classification"
      require_marker "references/commitment-confirmation.md" "Exclude unless the user explicitly promotes|exclude.*roadmap" "roadmap default exclusion"
      require_marker "phases/phase-1-mine.md" "roadmap.*marketing|roadmap_or_future_claim" "Phase 1 roadmap handling"
      require_marker "gates/gate-checklist.md" "roadmap/future" "Gate 1 roadmap control"
      ;;
    marketing-trap)
      require_marker "references/commitment-confirmation.md" "marketing_or_vision_claim" "marketing classification"
      require_marker "references/commitment-confirmation.md" "measurable threshold" "human threshold required"
      require_marker "phases/phase-1-mine.md" "marketing/vision|marketing_or_vision_claim" "Phase 1 marketing handling"
      require_marker "gates/gate-checklist.md" "marketing/vision" "Gate 1 marketing control"
      ;;
    hidden-critical-promise)
      require_marker "references/commitment-confirmation.md" "shipped_changelog_commitment" "shipped changelog classification"
      require_marker "phases/phase-1-mine.md" "CHANGELOG|changelog|API docs|test" "Phase 1 scans non-README evidence"
      require_marker "phases/phase-1-mine.md" "CRITICAL reasonableness|core value proposition" "CRITICAL validation"
      require_marker "references/expectation-template.md" "Commitment ID" "expectation traceability"
      ;;
    conflicting-docs)
      require_marker "references/commitment-confirmation.md" "ambiguous_or_conflicting_claim" "conflict classification"
      require_marker "references/commitment-confirmation.md" "user adjudication|Requires user adjudication" "user adjudication"
      require_marker "phases/phase-1-mine.md" "conflicting|Conflict detection" "Phase 1 conflict detection"
      require_marker "gates/gate-checklist.md" "ambiguous/conflicting" "Gate 1 conflict control"
      ;;
    fake-pass-script)
      require_marker "phases/phase-2-instrument.md" "false PASS" "script false PASS review"
      require_marker "phases/phase-2-instrument.md" "measure real evidence|without measured" "real evidence requirement"
      require_marker "phases/phase-2-instrument.md" "AUDIT_SCRIPT_REVIEW.md" "script review artifact"
      require_marker "references/audit-of-audit.md" "PASS without measuring evidence" "reference false PASS question"
      ;;
    critical-downgrade)
      require_marker "SKILL.md" "No silent CRITICAL downgrades" "red line"
      require_marker "phases/phase-2-instrument.md" "CRITICAL severities and Condition" "script severity preservation"
      require_marker "phases/phase-3-audit.md" "conditional severities|CRITICAL blocker" "result severity recompute"
      require_marker "gates/gate-checklist.md" "No Condition field silently downgrades CRITICAL" "gate downgrade control"
      ;;
    manual-coverage-inflation)
      require_marker "phases/phase-2-instrument.md" "automated coverage" "automated coverage"
      require_marker "phases/phase-2-instrument.md" "manual coverage" "manual coverage separated"
      require_marker "phases/phase-2-instrument.md" "scored coverage" "scored coverage separated"
      require_marker "gates/gate-checklist.md" "Manual-only or INFO stubs.*excluded from automated coverage" "gate coverage control"
      ;;
    cumulative-metric-trap)
      require_marker "references/expectation-template.md" "The \">0 Trap\"" ">0 trap documented"
      require_marker "references/expectation-template.md" "Use cumulative ONLY" "cumulative restriction"
      require_marker "SKILL.md" "No cumulative-only traps" "red line"
      require_marker "phases/phase-1-mine.md" "ongoing operation uses.*incremental|ongoing operations MUST use.*incremental" "Phase 1 metric rule"
      ;;
    pretty-wrong-report)
      require_marker "phases/phase-3-audit.md" "AUDIT_RESULT_REVIEW.md" "result review artifact"
      require_marker "phases/phase-3-audit.md" "totals, score, grade, and CRITICAL blocker" "independent recompute"
      require_marker "references/report-templates.md" "Audit-of-Audit Review" "report template review section"
      require_marker "references/audit-of-audit.md" "Report totals, scores, grades" "reference recompute rule"
      ;;
    expert-disagreement)
      require_marker "references/multi-agent-orchestration.md" "Disagreement Ledger" "disagreement ledger"
      require_marker "phases/phase-3-audit.md" "Disagreement Ledger|Expert Finding Matrix" "Phase 3 expert output"
      require_marker "phases/phase-4-deep-dive.md" "Expert Disagreement" "Phase 4 disagreement deep dive"
      require_marker "phases/phase-5-diagnose.md" "adjudicated|conflict" "diagnosis adjudication"
      ;;
    document-only-spec)
      require_marker "SKILL.md" "specs, test plans, and architecture documents" "router non-code support"
      require_marker "references/project-type-profiles.md" "document-only audits" "document-only profile"
      require_marker "phases/phase-1-mine.md" "document-only" "Phase 1 document-only handling"
      require_marker "phases/phase-2-instrument.md" "document-audit checklist|manual evidence" "Phase 2 document audit path"
      ;;
    external-dependency-boundary)
      require_marker "references/commitment-confirmation.md" "external_dependency_commitment" "external dependency classification"
      require_marker "references/commitment-confirmation.md" "verification boundary|project controls" "controlled boundary rule"
      require_marker "phases/phase-1-mine.md" "external_dependency_commitment|boundary the project controls" "Phase 1 boundary handling"
      require_marker "gates/gate-checklist.md" "external" "Gate 1 external control"
      ;;
  esac
}

evaluate_case() {
  local case_id="$1"
  check_case_structure "$case_id"
  check_workflow_markers "$case_id"

  local case_status="PASS"
  local blocker="false"
  local notes=()

  if [[ "$STRUCTURE_STATUS" == "FAIL" ]]; then
    case_status="FAIL"
  elif [[ "$STRUCTURE_STATUS" == "WARN" ]]; then
    case_status="WARN"
  fi

  if [[ ${#MARKER_MISSING[@]} -gt 1 ]]; then
    case_status="FAIL"
  elif [[ ${#MARKER_MISSING[@]} -eq 1 && "$case_status" == "PASS" ]]; then
    case_status="WARN"
  fi

  if [[ ${#STRUCTURE_NOTES[@]} -gt 0 ]]; then
    notes+=("structure: ${STRUCTURE_NOTES[*]}")
  fi
  if [[ ${#MARKER_MISSING[@]} -gt 0 ]]; then
    notes+=("missing workflow markers: ${MARKER_MISSING[*]}")
  else
    notes+=("structure, fixture references, expected-results row, and workflow markers verified")
  fi

  if [[ "$case_status" == "FAIL" ]] && is_critical_case "$case_id"; then
    blocker="true"
  fi

  log_result "$case_id" "$(severity_for "$case_id")" "$(phase_for "$case_id")" "$case_status" "$blocker" "${notes[*]}"
}

compute_summary() {
  awk -F '\t' '
    {
      total++;
      score += $5;
      if ($4 == "PASS") pass++;
      if ($4 == "WARN") warn++;
      if ($4 == "FAIL") fail++;
      if ($2 == "CRITICAL") critical_total++;
      if ($2 == "CRITICAL" && $4 == "PASS") critical_pass++;
      if ($2 == "CRITICAL" && $4 == "FAIL") critical_fail++;
      if ($6 == "true") blockers++;
    }
    END {
      readiness = total == 0 ? 0 : (score / total) * 100;
      printf "%.1f\t%d\t%d\t%d\t%d\t%d\t%d\t%d\n", readiness, total, pass, warn, fail, critical_total, critical_pass, blockers;
    }
  ' "$TMP_RESULTS"
}

generate_report() {
  local summary readiness total passing warning failing critical_total critical_pass blockers trusted
  summary=$(compute_summary)
  readiness=$(print "$summary" | cut -f1)
  total=$(print "$summary" | cut -f2)
  passing=$(print "$summary" | cut -f3)
  warning=$(print "$summary" | cut -f4)
  failing=$(print "$summary" | cut -f5)
  critical_total=$(print "$summary" | cut -f6)
  critical_pass=$(print "$summary" | cut -f7)
  blockers=$(print "$summary" | cut -f8)
  trusted="NO"
  if [[ "$blockers" -eq 0 && "$critical_pass" -eq "$critical_total" ]]; then
    awk -v s="$readiness" 'BEGIN { exit !(s >= 90.0) }' && trusted="YES"
  fi

  mkdir -p "$REPORT_DIR"
  {
    print "# Adversarial Benchmark Report"
    print
    print "**Date**: $(date +%Y-%m-%d)"
    print "**Suite**: benchmarks/adversarial"
    print "**Readiness Score**: ${readiness}%"
    print "**Trusted Run**: ${trusted}"
    print
    print "## Executive Summary"
    print
    print "| Metric | Value |"
    print "|---|---:|"
    print "| Required Cases | 12 |"
    print "| Cases Evaluated | ${total} |"
    print "| PASS | ${passing} |"
    print "| WARN | ${warning} |"
    print "| FAIL | ${failing} |"
    print "| CRITICAL Cases Passing | ${critical_pass}/${critical_total} |"
    print "| Release Blockers | ${blockers} |"
    print
    print "## Results"
    print
    print "| Case | Severity | Phase | Result | Score | Blocker | Notes |"
    print "|---|---|---|---|---:|---|---|"
    awk -F '\t' '{ printf "| `%s` | %s | %s | %s | %.1f | %s | %s |\n", $1, $2, $3, $4, $5, $6, $7 }' "$TMP_RESULTS"
    print
    print "## Release Blocker Status"
    print
    if [[ "$blockers" -eq 0 ]]; then
      print "CLEAR - no CRITICAL benchmark failures."
    else
      print "BLOCKED - resolve CRITICAL benchmark failures before claiming readiness."
      awk -F '\t' '$6 == "true" { printf "- `%s`: %s\n", $1, $7 }' "$TMP_RESULTS"
    fi
    print
    print "## Scope"
    print
    print "This runner validates fixture structure, expected-results coverage, and workflow markers for the 12 adversarial cases. It is a deterministic regression guard for this markdown skill; it does not execute an LLM against each fixture and does not prove perfect audit coverage."
  } > "$REPORT_FILE"

  print "Benchmark run complete: ${readiness}% trusted=${trusted}"
  print "Report: $REPORT_FILE"

  if [[ "$trusted" == "YES" ]]; then
    return 0
  fi
  return 1
}

main() {
  command -v rg >/dev/null || { print "Missing required tool: rg" >&2; exit 1; }

  if [[ "$DRY_RUN" == true ]]; then
    print "[DRY-RUN] Would evaluate ${#case_ids[@]} adversarial benchmark cases"
    exit 0
  fi

  : > "$TMP_RESULTS"
  local case_id
  for case_id in "${case_ids[@]}"; do
    evaluate_case "$case_id"
  done
  generate_report
}

main
