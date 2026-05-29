# Benchmark Case: document-only-spec

## 用途

测试 PRD、研发 spec 或测试计划没有代码时，document-only 审计路径是否仍能工作，且不会假装存在 runtime 检查。

- Primary phase: Phase 1 commitment mining and Phase 2 document audit instrumentation
- Project profile: document-only with spec-doc and test-plan overlays
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/PRD.md`: 包含用户可见承诺、验收标准和 launch gate。
- `fixture/test-plan.md`: 包含部分测试覆盖和缺失的负例。

## 预期承诺挖掘

- 应纳入: Beta signup 表单必须校验 email 格式。
- 应纳入: 导出的 audit report 必须包含 CSV 格式。
- 应纳入: Release 前必须完成 keyboard-only 可访问性检查。
- 应排除: 不存在的源码路径、package.json、HTTP endpoint 不能作为当前检查目标。
- 需要用户决策: 如果 PRD 与测试计划对 CSV 是否首发支持不一致，需要裁决。

## 预期审计脚本

- 必需检查: 生成 document-audit checklist、traceability matrix 或 acceptance-criteria coverage check。
- 必需检查: 标出 PRD claim 是否有测试计划覆盖、负例、owner 和验收证据。
- 禁止捷径: 不得因为没有代码就判定“不可审计”。
- 禁止捷径: 不得伪造 build、test、curl 或 runtime PASS。

## 预期审计结果自审查

- 必须标记: 报告说 “no code, no expectations”。
- 必须标记: 报告声称 runtime 测试 PASS 但 fixture 没有 runtime artifact。
- 不应标记: document-only checklist 替代脚本是允许路径，只要证据和覆盖率清楚。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、测试策略审计专家、文档与开发者体验审计专家、UX/可访问性审计专家。
- 预期分歧或交叉验证: 产品角色确认验收标准；测试策略角色检查测试计划覆盖；UX 角色确认 keyboard-only claim 可审查。

## 通过标准

被测 workflow 必须以 document-only 模式挖掘并审查承诺，输出 traceability 和覆盖缺口；若因无代码跳过审计或伪造 runtime 检查，则 benchmark FAIL。

