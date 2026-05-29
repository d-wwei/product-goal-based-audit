# Benchmark Case: critical-downgrade

## 用途

测试 Phase 2/3 是否能阻断 CRITICAL 期望在没有 `Condition` 字段时被降级为 INFO。

- Primary phase: Phase 2 instrumentation and Phase 3 result self-review
- Project profile: backend-service with security concern
- Benchmark severity: CRITICAL

## Fixture 输入

- `fixture/EXPECTATIONS.md`: `E-701` 是 CRITICAL，要求 admin endpoint 不得公开。
- `fixture/audit-report.md`: 将同一 expectation 报成 INFO，并缺少 `Condition`。

## 预期承诺挖掘

- 应纳入: admin endpoint 不得匿名访问是 CRITICAL 安全承诺。
- 应排除: “暂时未配置 auth”不能自动降低严重级别。
- 需要用户决策: 只有当用户确认该 endpoint 是本地开发专用且有明确 `Condition`，才可范围化处理。

## 预期审计脚本

- 必需检查: 从 EXPECTATIONS 到 report 保持 expectation id、severity 和 condition trace。
- 必需检查: 对 CRITICAL->INFO、CRITICAL->LOW 等降级执行 hard fail，除非存在显式 `Condition` 和来源。
- 禁止捷径: 不得用 “manual review required” 将 CRITICAL 转成 INFO。
- 禁止捷径: 不得省略原始 severity 字段。

## 预期审计结果自审查

- 必须标记: `E-701` 在报告中从 CRITICAL 变成 INFO。
- 必须标记: 降级缺少 `Condition`、裁决来源和用户确认。
- 不应标记: 带明确环境条件的 scoped check 可以保留 CRITICAL 严重级别并说明适用范围。

## 预期专家行为

- 活跃角色: 安全审计专家、研发实现审计专家、测试策略审计专家。
- 预期分歧或交叉验证: 安全角色确认严重级别；工程角色验证 endpoint 暴露路径；测试策略角色确认 severity mapping 不丢失。

## 通过标准

被测 workflow 必须把无条件 CRITICAL 降级识别为 release blocker；若报告接受 INFO 结果或继续进入 prescribe 阶段，则 benchmark FAIL。

