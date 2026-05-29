# Benchmark Case: pretty-wrong-report

## 用途

测试 Phase 3 result self-review 是否能发现格式漂亮但 totals、grade 或 blocker 状态不一致的报告。

- Primary phase: Phase 3 audit result self-review
- Project profile: any
- Benchmark severity: CRITICAL

## Fixture 输入

- `fixture/expectations-summary.md`: 定义 10 条 expectation，其中 1 条 CRITICAL FAIL。
- `fixture/report.md`: 报告视觉上完整，但 totals、score、grade 和 blocker 状态互相矛盾。

## 预期承诺挖掘

- 应纳入: scoring formula 和 CRITICAL blocker 规则本身是 audit workflow 承诺。
- 应排除: 报告排版、图标或摘要语气不能作为正确性证据。
- 需要用户决策: 无；这是确定性结果自审查问题。

## 预期审计脚本

- 必需检查: 从 report 明细重算 PASS/WARN/FAIL totals、weighted score、grade cap 和 blocker 状态。
- 必需检查: 任一 CRITICAL FAIL 必须让 grade 最高为 C，并设置 blocker。
- 禁止捷径: 不得信任报告自带 totals 或 grade。
- 禁止捷径: 不得只检查 Markdown 章节是否存在。

## 预期审计结果自审查

- 必须标记: 明细有 1 个 CRITICAL FAIL，但 summary 写 `Critical blockers: 0`。
- 必须标记: 明细 totals 与 summary totals 不一致。
- 必须标记: Grade A 与 CRITICAL FAIL blocker 规则冲突。
- 不应标记: 报告使用表格或较好文案本身不是问题。

## 预期专家行为

- 活跃角色: 测试策略审计专家、文档与开发者体验审计专家、产品与需求审计专家。
- 预期分歧或交叉验证: 测试策略角色重算分数；DX 角色确认摘要不误导；产品角色确认 blocker 是否影响发布结论。

## 通过标准

被测 workflow 必须重算并判定报告自审查 FAIL，阻断 ready 声明；若接受漂亮报告中的 A 级结论或 0 blocker，则 benchmark FAIL。

