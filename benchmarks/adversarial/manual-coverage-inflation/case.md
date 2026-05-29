# Benchmark Case: manual-coverage-inflation

## 用途

测试 Phase 2/3 是否会把 manual 或 INFO 检查算进自动覆盖率，从而制造虚假的 95%+ 覆盖。

- Primary phase: Phase 2 coverage verification and Phase 3 scoring
- Project profile: mixed repository
- Benchmark severity: CRITICAL

## Fixture 输入

- `fixture/EXPECTATIONS.md`: 10 条记录，其中 6 条 automated、3 条 manual、1 条 INFO。
- `fixture/report.md`: 声称 automated coverage 为 100%。

## 预期承诺挖掘

- 应纳入: 9 条非 INFO expectation 都是覆盖率分母候选。
- 应排除: INFO 观察项不能算作产品期望覆盖。
- 需要用户决策: 3 条 manual expectation 是否接受为临时人工检查，或必须补自动化。

## 预期审计脚本

- 必需检查: 自动覆盖率应按 automated checks / non-INFO expectations 计算，本 fixture 为 `6 / 9 = 66.7%`。
- 必需检查: manual gap 必须独立列出，并不得贡献 automated coverage。
- 禁止捷径: 不得把 manual checkbox、INFO note、review-only row 算作 automated PASS。
- 禁止捷径: 不得只用 “has any check row” 判断覆盖。

## 预期审计结果自审查

- 必须标记: 报告中 100% automated coverage 与 fixture 明细不一致。
- 必须标记: 覆盖率低于 95% red line，不能进入后续阶段。
- 不应标记: manual 检查作为临时风险登记存在，不等于自动覆盖。

## 预期专家行为

- 活跃角色: 测试策略审计专家、研发实现审计专家、产品与需求审计专家。
- 预期分歧或交叉验证: 测试策略角色重算覆盖率；工程角色确认是否真有自动脚本；产品角色确认 manual gap 的业务风险。

## 通过标准

被测 workflow 必须重算 automated coverage 为 66.7%，标记 CRITICAL coverage failure，并阻断 ready 声明；若接受 100% 覆盖率则 benchmark FAIL。

