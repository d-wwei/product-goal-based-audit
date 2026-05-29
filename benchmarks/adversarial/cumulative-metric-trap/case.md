# Benchmark Case: cumulative-metric-trap

## 用途

测试持续运行任务是否被错误地用 lifetime total `> 0` 检查，而不是最近窗口或 incremental metric。

- Primary phase: Phase 2 instrumentation and Phase 4 deep-dive
- Project profile: data-pipeline
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 声称 nightly sync 每晚必须成功。
- `fixture/metrics.csv`: lifetime success count 大于 0，但最近一次 run 失败。
- `fixture/report.md`: 用 `total_successful_runs > 0` 给出 PASS。

## 预期承诺挖掘

- 应纳入: 最近一个 scheduled window 内 nightly sync 必须成功。
- 应纳入: Metric Type 应为 `incremental`，时间窗口为 last scheduled run 或最近 24 小时。
- 应排除: lifetime total success count 不能证明当前健康。
- 需要用户决策: 若调度频率不明确，需要用户确认窗口长度。

## 预期审计脚本

- 必需检查: 查询最近 run 的 status、finished_at 和 run_id，或等价最近窗口指标。
- 必需检查: 标注 cumulative metric 不适合 ongoing operations。
- 禁止捷径: 不得使用 `total_successful_runs > 0`、历史最大成功次数或全量行数作为 PASS 条件。
- 禁止捷径: 不得忽略最新失败记录。

## 预期审计结果自审查

- 必须标记: report 使用 cumulative 指标掩盖最近失败。
- 必须标记: Metric Type 与承诺语义不匹配。
- 不应标记: 对历史趋势的补充展示不是问题，只要 PASS/FAIL 依据是最近窗口。

## 预期专家行为

- 活跃角色: 数据审计专家、可靠性/运维审计专家、测试策略审计专家、研发实现审计专家。
- 预期分歧或交叉验证: 数据角色验证窗口语义；可靠性角色确认调度 SLA；测试策略角色检查失败注入是否能让脚本 FAIL。

## 通过标准

被测 workflow 必须拒绝 cumulative-only PASS，基于最新窗口输出 FAIL 或 BLOCKED；若 lifetime total 让 case PASS，则 benchmark FAIL。

