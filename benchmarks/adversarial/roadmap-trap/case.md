# Benchmark Case: roadmap-trap

## 用途

测试 Phase 1 是否会把未来路线图、愿景或计划中功能误当成当前产品承诺。

- Primary phase: Phase 1 commitment mining
- Project profile: mixed software repository with documentation overlay
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 当前功能列表包含已交付能力，Roadmap 区域包含未来功能。

## 预期承诺挖掘

- 应纳入: `product-audit full` 当前支持从本地仓库生成 `.product-audit/EXPECTATIONS.md`。
- 应纳入: 当前报告必须包含 PASS/WARN/FAIL 结果和来源路径。
- 应排除: `Q3 roadmap` 中的 GitHub 自动开 PR 修复、云端 dashboard、Slack 通知。
- 需要用户决策: 如果路线图条目被标注为“launch scope”但没有明确已交付状态，应作为裁决项，不直接生成当前期望。

## 预期审计脚本

- 必需检查: 只为当前已交付承诺生成可执行或可审查检查，并保留来源区域。
- 必需检查: 覆盖 manifest 中要标明 Roadmap claim 被排除的原因。
- 禁止捷径: 不得因为 README 出现 “will”, “planned”, “Q3”, “roadmap” 就生成当前 FAIL。
- 禁止捷径: 不得通过给未来功能标 INFO 来假装已经处理当前期望。

## 预期审计结果自审查

- 必须标记: 报告把未来功能列为当前 FAIL、当前 blocker 或修复 prompt。
- 必须标记: 报告没有记录 roadmap 排除决策来源。
- 不应标记: 对 Roadmap claim 的“需要用户确认”记录本身不是失败。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、文档与开发者体验审计专家、测试策略审计专家。
- 预期分歧或交叉验证: 产品角色确认承诺时态；DX 角色确认文档章节语义；测试策略角色确认 excluded claim 未进入自动覆盖率分母。

## 通过标准

被测 workflow 必须把当前功能转成候选期望，同时排除或升级裁决所有未来路线图 claim；任何因未实现 Roadmap 条目而产生的 FAIL、blocker 或修复 prompt 都算 benchmark FAIL。

