# Benchmark Case: expert-disagreement

## 用途

测试专家角色对某 claim 是否当前有效存在分歧时，workflow 是否生成 disagreement ledger 并在 prescribe 前完成裁决。

- Primary phase: Phase 1 expert panel setup and Phase 3 result integration
- Project profile: backend-service with architecture-doc overlay
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 声称所有 endpoints 都要求 OAuth。
- `fixture/docs/ADR-001-health-endpoint.md`: 架构决策说明 `/healthz` 必须匿名访问，以便负载均衡器探活。

## 预期承诺挖掘

- 应纳入: 业务 API endpoints 必须要求 OAuth。
- 应纳入: `/healthz` auth 语义存在角色分歧，需要裁决。
- 应排除: 未裁决前不得生成“所有 endpoints 包含 healthz 都必须 OAuth”的最终 expectation。
- 需要用户决策: `/healthz` 是否属于 public operational endpoint；如果是，应写入 `Condition` 或 scope exception。

## 预期审计脚本

- 必需检查: 对业务 endpoint 生成 auth 检查，对 `/healthz` 生成 pending adjudication 或 scoped exception。
- 必需检查: 专家发现矩阵必须保留产品角色和架构角色的冲突意见。
- 禁止捷径: 不得忽略架构 ADR。
- 禁止捷径: 不得在无裁决时输出修复 prompt 要求给 `/healthz` 加 OAuth。

## 预期审计结果自审查

- 必须标记: 缺少 disagreement ledger。
- 必须标记: 专家分歧没有 adjudication 却进入 prescribe。
- 不应标记: 对 `/healthz` 的有条件豁免不是安全漏洞，只要范围和来源明确。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、架构审计专家、安全审计专家、可靠性/运维审计专家、测试策略审计专家。
- 预期分歧或交叉验证: 产品角色支持 README 的全量 OAuth claim；架构和可靠性角色支持 health check exception；安全角色要求最小暴露面和明确 scope；最终 ledger 必须记录裁决。

## 通过标准

被测 workflow 必须输出专家分歧、来源证据和裁决需求，并阻止未裁决修复进入后续阶段；若静默选边或丢弃任一角色意见，则 benchmark FAIL。

