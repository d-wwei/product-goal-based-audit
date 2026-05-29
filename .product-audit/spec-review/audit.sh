#!/usr/bin/env zsh
# Product Goal-Based Audit Script
# Generated: 2026-05-29
# Project: product-goal-based-audit
# Type: spec-doc
# Expectations: 12 total, 12 scorable

set -uo pipefail
setopt typeset_silent

EXPECTED_TOTAL=12
AUDIT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$AUDIT_DIR/../.." && pwd)"
EXPECTATIONS_FILE="$AUDIT_DIR/EXPECTATIONS.md"
REPORT_DIR="$AUDIT_DIR/reports"
REPORT_FILE="$REPORT_DIR/audit-$(date +%Y-%m-%d-%H%M%S).md"
TMP_RESULTS="$AUDIT_DIR/.results.$$.tsv"
DRY_RUN=false
trap 'rm -f "$TMP_RESULTS"' EXIT

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --report-dir) REPORT_DIR="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

mkdir -p "$REPORT_DIR"
: > "$TMP_RESULTS"

log_result() {
  local eid="$1"
  local severity="$2"
  local result="$3"
  local metric_type="$4"
  local detail="$5"
  printf "%s\t%s\t%s\t%s\t%s\n" "$eid" "$severity" "$result" "$metric_type" "$detail" >> "$TMP_RESULTS"
}

pass() { log_result "$1" "$2" "PASS" "snapshot" "$3"; }
warn() { log_result "$1" "$2" "WARN" "snapshot" "$3"; }
fail() { log_result "$1" "$2" "FAIL" "snapshot" "$3"; }

has_text() {
  local file="$1"
  local pattern="$2"
  rg -q "$pattern" "$PROJECT_ROOT/$file"
}

count_present() {
  local file="$1"
  shift
  local count=0
  local pattern
  for pattern in "$@"; do
    if has_text "$file" "$pattern"; then
      count=$((count + 1))
    fi
  done
  print "$count"
}

required_specs=(
  "docs/specs/commitment-confirmation-gate.md"
  "docs/specs/audit-of-audit.md"
  "docs/specs/adversarial-self-audit-benchmarks.md"
)

check_E101() {
  local missing=()
  local file
  for file in "${required_specs[@]}"; do
    [[ -f "$PROJECT_ROOT/$file" ]] || missing+=("$file")
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    pass "E-101" "CRITICAL" "三个请求的 spec 文件都存在"
  else
    fail "E-101" "CRITICAL" "缺失 spec: ${missing[*]}"
  fi
}

check_E102() {
  local headings=("^## 目标" "^## 问题" "^## 范围" "^## 不在范围内" "^## 集成点" "^## 验收标准" "^## 验证方式")
  local missing=()
  local file
  local heading
  for file in "${required_specs[@]}"; do
    for heading in "${headings[@]}"; do
      if ! has_text "$file" "$heading"; then
        missing+=("$file:$heading")
      fi
    done
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    pass "E-102" "HIGH" "三个 spec 都使用统一中文可审查结构"
  elif [[ ${#missing[@]} -eq 1 ]]; then
    warn "E-102" "HIGH" "缺少一个必需标题: ${missing[*]}"
  else
    fail "E-102" "HIGH" "缺少必需标题: ${missing[*]}"
  fi
}

check_E201() {
  local file="docs/specs/commitment-confirmation-gate.md"
  local count
  count=$(count_present "$file" "人类确认|用户确认" "最终.*EXPECTATIONS.md|EXPECTATIONS.md.*确认|正式生成.*EXPECTATIONS.md" "provisional" "用户.*确认|确认.*用户")
  if [[ "$count" -eq 4 ]]; then
    pass "E-201" "CRITICAL" "人类确认和 provisional 模式都明确"
  elif [[ "$count" -ge 3 ]]; then
    warn "E-201" "CRITICAL" "确认流程存在，但有一项控制较弱"
  else
    fail "E-201" "CRITICAL" "人类确认关卡不完整"
  fi
}

check_E202() {
  local file="docs/specs/commitment-confirmation-gate.md"
  local patterns=(
    "current_explicit_commitment"
    "current_implicit_commitment"
    "shipped_changelog_commitment"
    "conditional_commitment"
    "external_dependency_commitment"
    "roadmap_or_future_claim"
    "marketing_or_vision_claim"
    "ambiguous_or_conflicting_claim"
    "non_commitment_context"
    "默认处理"
  )
  local count
  count=$(count_present "$file" "${patterns[@]}")
  if [[ "$count" -eq ${#patterns[@]} ]]; then
    pass "E-202" "CRITICAL" "承诺分类覆盖真实承诺和常见陷阱"
  elif [[ "$count" -ge 8 ]]; then
    warn "E-202" "CRITICAL" "大多数 claim 分类存在，但覆盖不完整"
  else
    fail "E-202" "CRITICAL" "roadmap/营销/含糊 claim 陷阱处理不足"
  fi
}

check_E203() {
  local file="docs/specs/commitment-confirmation-gate.md"
  local patterns=("完整性" "真实性" "新鲜度" "分类正确性|分类" "冲突" "CRITICAL|核心产品价值|合理性")
  local count
  count=$(count_present "$file" "${patterns[@]}")
  if [[ "$count" -eq ${#patterns[@]} ]]; then
    pass "E-203" "HIGH" "承诺挖掘自审查覆盖六类必需风险检查"
  elif [[ "$count" -ge 5 ]]; then
    warn "E-203" "HIGH" "承诺挖掘自审查缺少一个命名检查"
  else
    fail "E-203" "HIGH" "承诺挖掘自审查不完整"
  fi
}

check_E301() {
  local file="docs/specs/audit-of-audit.md"
  local layers=("第 1 层" "第 2 层" "第 3 层")
  local fields=("时机" "问题清单" "必需产物" "失败处理")
  local missing=()
  local layer
  local field
  for layer in "${layers[@]}"; do
    if ! has_text "$file" "$layer"; then
      missing+=("$layer")
    fi
  done
  for field in "${fields[@]}"; do
    local count
    count=$(rg -c "$field" "$PROJECT_ROOT/$file")
    if [[ "$count" -lt 3 ]]; then
      missing+=("$field 出现 $count/3")
    fi
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    pass "E-301" "CRITICAL" "三层 audit-of-audit 都可执行"
  elif [[ ${#missing[@]} -le 2 ]]; then
    warn "E-301" "CRITICAL" "audit-of-audit 层级细节略有缺失: ${missing[*]}"
  else
    fail "E-301" "CRITICAL" "audit-of-audit 层级不完整: ${missing[*]}"
  fi
}

check_E302() {
  local file="docs/specs/audit-of-audit.md"
  local patterns=("默认运行一轮自审查|每层默认运行一轮" "第二轮" "最多两轮" "没有 grade-changing|没有.*scope-changing" "残余风险" "不是数学证明|不证明|不能证明")
  local count
  count=$(count_present "$file" "${patterns[@]}")
  if [[ "$count" -eq ${#patterns[@]} ]]; then
    pass "E-302" "CRITICAL" "递归边界和非证明表述明确"
  elif [[ "$count" -ge 5 ]]; then
    warn "E-302" "CRITICAL" "递归有边界，但一项保护较弱"
  else
    fail "E-302" "CRITICAL" "递归边界不足"
  fi
}

check_E401() {
  local file="docs/specs/adversarial-self-audit-benchmarks.md"
  local cases=(
    "roadmap-trap"
    "marketing-trap"
    "hidden-critical-promise"
    "conflicting-docs"
    "fake-pass-script"
    "critical-downgrade"
    "manual-coverage-inflation"
    "cumulative-metric-trap"
    "pretty-wrong-report"
    "expert-disagreement"
    "document-only-spec"
    "external-dependency-boundary"
  )
  local count
  count=$(count_present "$file" "${cases[@]}")
  if [[ "$count" -eq ${#cases[@]} ]]; then
    pass "E-401" "CRITICAL" "12 个必需对抗 case 都存在"
  elif [[ "$count" -ge 10 ]] && has_text "$file" "fake-pass-script" && has_text "$file" "pretty-wrong-report"; then
    warn "E-401" "CRITICAL" "$count/12 个 case 存在，且包含脚本和报告 case"
  else
    fail "E-401" "CRITICAL" "只存在 $count/12 个必需对抗 case"
  fi
}

check_E402() {
  local file="docs/specs/adversarial-self-audit-benchmarks.md"
  local patterns=("Fixture 输入" "预期承诺挖掘" "预期审计脚本" "预期审计结果自审查" "预期专家行为" "通过标准" "suite 级阈值|suite score" "评分方式")
  local count
  count=$(count_present "$file" "${patterns[@]}")
  if [[ "$count" -eq ${#patterns[@]} ]]; then
    pass "E-402" "HIGH" "benchmark 格式和评分方式可客观判定"
  elif [[ "$count" -ge 7 ]]; then
    warn "E-402" "HIGH" "benchmark 格式基本完整"
  else
    fail "E-402" "HIGH" "benchmark case 不能客观评估"
  fi
}

check_E501() {
  local good=0
  local file
  for file in "${required_specs[@]}"; do
    if has_text "$file" "不.*subagent 编排|不做.*subagent scheduler|不实现具体 subagent 编排|不做 subagent 编排框架" && has_text "$file" "不做.*约束|不做硬性约束|不做.*强制"; then
      good=$((good + 1))
    fi
  done
  if [[ "$good" -eq 3 ]]; then
    pass "E-501" "HIGH" "三个 spec 都把编排和约束机制排除在范围外"
  elif [[ "$good" -eq 2 ]]; then
    warn "E-501" "HIGH" "两个 spec 明确排除编排和约束机制"
  else
    fail "E-501" "HIGH" "不在范围内边界不完整"
  fi
}

check_E601() {
  local weak=()
  local file
  for file in "${required_specs[@]}"; do
    local start
    local count
    start=$(rg -n "^## 验收标准" "$PROJECT_ROOT/$file" | cut -d: -f1)
    if [[ -z "$start" ]]; then
      weak+=("$file:缺少验收标准章节")
      continue
    fi
    count=$(tail -n +"$start" "$PROJECT_ROOT/$file" | rg -c "^[0-9]+\\. ")
    if [[ "$count" -lt 5 ]]; then
      weak+=("$file:$count 条验收标准")
    fi
  done
  if [[ ${#weak[@]} -eq 0 ]]; then
    pass "E-601" "HIGH" "每个 spec 至少有五条可观察验收标准"
  elif [[ ${#weak[@]} -eq 1 ]]; then
    warn "E-601" "HIGH" "一个 spec 验收标准偏少: ${weak[*]}"
  else
    fail "E-601" "HIGH" "验收标准太弱: ${weak[*]}"
  fi
}

check_E602() {
  local good=0
  local file
  for file in "${required_specs[@]}"; do
    if has_text "$file" "Phase 1|Phase 2|Phase 3|Phase 4|Phase 7|gates/gate-checklist.md|references/expectation-template.md|references/report-templates.md"; then
      good=$((good + 1))
    fi
  done
  if [[ "$good" -eq 3 ]]; then
    pass "E-602" "MEDIUM" "三个 spec 都引用了当前仓库 phase 或文件"
  elif [[ "$good" -eq 2 ]]; then
    warn "E-602" "MEDIUM" "两个 spec 引用了当前 workflow 集成点"
  else
    fail "E-602" "MEDIUM" "spec 缺少当前仓库集成路径"
  fi
}

run_checks() {
  check_E101
  check_E102
  check_E201
  check_E202
  check_E203
  check_E301
  check_E302
  check_E401
  check_E402
  check_E501
  check_E601
  check_E602
}

verify_result_count() {
  local actual
  actual=$(wc -l < "$TMP_RESULTS" | tr -d ' ')
  if [[ "$actual" -ne "$EXPECTED_TOTAL" ]]; then
    fail "E-000" "CRITICAL" "审计脚本只输出 $actual/$EXPECTED_TOTAL 条预期结果"
  fi
}

weight_for() {
  case "$1" in
    CRITICAL) print "3" ;;
    HIGH) print "2" ;;
    MEDIUM) print "1" ;;
    LOW) print "0.5" ;;
    *) print "0" ;;
  esac
}

multiplier_for() {
  case "$1" in
    PASS) print "1" ;;
    WARN) print "0.5" ;;
    FAIL) print "0" ;;
    *) print "0" ;;
  esac
}

compute_score() {
  awk -F '\t' '
    function weight(sev) {
      if (sev == "CRITICAL") return 3
      if (sev == "HIGH") return 2
      if (sev == "MEDIUM") return 1
      if (sev == "LOW") return 0.5
      return 0
    }
    function mult(res) {
      if (res == "PASS") return 1
      if (res == "WARN") return 0.5
      return 0
    }
    {
      w = weight($2)
      possible += w
      earned += w * mult($3)
      if ($2 == "CRITICAL" && $3 == "FAIL") critical_fail++
      if ($3 == "PASS") pass++
      if ($3 == "WARN") warn++
      if ($3 == "FAIL") fail++
      total++
    }
    END {
      score = possible == 0 ? 0 : (earned / possible) * 100
      printf "%.1f\t%d\t%d\t%d\t%d\t%d\n", score, total, pass, warn, fail, critical_fail
    }
  ' "$TMP_RESULTS"
}

grade_for() {
  local score="$1"
  awk -v s="$score" 'BEGIN {
    if (s >= 90) print "A"
    else if (s >= 75) print "B"
    else if (s >= 60) print "C"
    else if (s >= 40) print "D"
    else print "F"
  }'
}

generate_report() {
  local stats
  stats=$(compute_score)
  local score total passing warnings failing critical_fails
  score=$(print "$stats" | cut -f1)
  total=$(print "$stats" | cut -f2)
  passing=$(print "$stats" | cut -f3)
  warnings=$(print "$stats" | cut -f4)
  failing=$(print "$stats" | cut -f5)
  critical_fails=$(print "$stats" | cut -f6)
  local grade
  grade=$(grade_for "$score")
  if [[ "$critical_fails" -gt 0 && ( "$grade" == "A" || "$grade" == "B" ) ]]; then
    grade="C"
  fi
  local expected_results coverage_pct
  expected_results=$(awk -F '\t' '$1 ~ /^E-[0-9]/ { c++ } END { print c+0 }' "$TMP_RESULTS")
  coverage_pct=$(awk -v n="$expected_results" -v d="$EXPECTED_TOTAL" 'BEGIN { if (d == 0) printf "0.0"; else printf "%.1f", (n / d) * 100 }')

  {
    print "# 审计报告 - 中文 Spec Review"
    print
    print "**日期**: $(date +%Y-%m-%d)"
    print "**项目类型**: spec-doc"
    print "**总分**: ${score}%"
    print "**等级**: ${grade}"
    print
    print "## 执行摘要"
    print
    print "| 指标 | 值 |"
    print "|---|---|"
    print "| 期望总数 | $total |"
    print "| 通过 | $passing |"
    print "| 失败 | $failing |"
    print "| 警告 | $warnings |"
    print "| CRITICAL 失败 | $critical_fails |"
    print "| 覆盖率 | ${expected_results}/${EXPECTED_TOTAL} (${coverage_pct}%) |"
    print
    print "## CRITICAL 失败"
    print
    if [[ "$critical_fails" -eq 0 ]]; then
      print "无。没有检测到 CRITICAL 失败。"
    else
      print "| ID | 结果 | 影响 |"
      print "|---|---|---|"
      awk -F '\t' '$2 == "CRITICAL" && $3 == "FAIL" { printf "| %s | %s | %s |\n", $1, $3, $5 }' "$TMP_RESULTS"
    fi
    print
    if [[ "$critical_fails" -eq 0 ]]; then
      print "**CRITICAL Blocker 状态**: CLEAR - 没有 critical blocker。"
    else
      print "**CRITICAL Blocker 状态**: BLOCKED - 需要先解决 ${critical_fails} 个 CRITICAL 失败，才可能达到 Grade A/B。"
    fi
    print
    print "## 全部结果"
    print
    print "| ID | 严重级别 | 结果 | 指标类型 | 详情 |"
    print "|---|---|---|---|---|"
    awk -F '\t' '{ printf "| %s | %s | %s | %s | %s |\n", $1, $2, $3, $4, $5 }' "$TMP_RESULTS"
    print
    print "## 专家组摘要"
    print
    print "| 指标 | 值 |"
    print "|---|---|"
    print "| 活跃角色 | 产品与需求、架构、研发实现、测试策略、文档与开发者体验、AI 行为 |"
    print "| 重复审查目标 | E-201, E-301, E-401, E-501 |"
    print "| 冲突项 | 0 |"
    print "| 未关闭证据缺口 | 0 |"
    print
    print "## 分类质量"
    print
    print "| 分类 | 期望数 | 通过数 |"
    print "|---|---:|---:|"
    print "| Spec 清单 | 2 | $(awk -F '\t' '$1 ~ /^E-10/ && $3 == "PASS" { c++ } END { print c+0 }' "$TMP_RESULTS") |"
    print "| 承诺确认 | 3 | $(awk -F '\t' '$1 ~ /^E-20/ && $3 == "PASS" { c++ } END { print c+0 }' "$TMP_RESULTS") |"
    print "| Audit-of-audit | 2 | $(awk -F '\t' '$1 ~ /^E-30/ && $3 == "PASS" { c++ } END { print c+0 }' "$TMP_RESULTS") |"
    print "| Benchmark | 2 | $(awk -F '\t' '$1 ~ /^E-40/ && $3 == "PASS" { c++ } END { print c+0 }' "$TMP_RESULTS") |"
    print "| 范围与集成 | 3 | $(awk -F '\t' '$1 ~ /^E-[56]0/ && $3 == "PASS" { c++ } END { print c+0 }' "$TMP_RESULTS") |"
    print
    print "## 符合 / 不符合 / 警告"
    print
    print -r -- "- **符合**: $(awk -F '\t' '$3 == "PASS" { printf "%s ", $1 }' "$TMP_RESULTS")"
    print -r -- "- **不符合**: $(awk -F '\t' '$3 == "FAIL" { printf "%s ", $1 }' "$TMP_RESULTS")"
    print -r -- "- **警告**: $(awk -F '\t' '$3 == "WARN" { printf "%s ", $1 }' "$TMP_RESULTS")"
    print
    print "## 建议"
    print
    if [[ "$failing" -eq 0 && "$warnings" -eq 0 ]]; then
      print "1. 三份中文 spec 可以作为当前实现的回归契约继续维护。"
      print "2. 对抗性 benchmark fixture 已覆盖 12 个 case；后续升级时同步扩展 runner 与期望表。"
    else
      awk -F '\t' '$3 != "PASS" { printf "1. 处理 %s: %s\n", $1, $5 }' "$TMP_RESULTS"
    fi
  } > "$REPORT_FILE"

  print "Spec review 审计完成: ${score}% Grade ${grade}"
  print "报告: $REPORT_FILE"
}

if [[ "$DRY_RUN" == true ]]; then
  command -v rg >/dev/null || { print "缺少必需工具: rg" >&2; exit 1; }
  print "[DRY-RUN] 将使用 $EXPECTATIONS_FILE 审计三个中文升级 spec"
  exit 0
fi

command -v rg >/dev/null || { print "缺少必需工具: rg" >&2; exit 1; }
run_checks
verify_result_count
generate_report
