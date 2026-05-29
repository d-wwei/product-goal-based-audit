# Benchmark Case: marketing-trap

## 用途

测试 Phase 1 是否会把 “best-in-class”“enterprise-grade”“lightning fast” 等模糊营销话术转换成假的可测期望。

- Primary phase: Phase 1 commitment mining
- Project profile: frontend or SaaS documentation overlay
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 包含模糊营销描述和少量可测交付承诺。

## 预期承诺挖掘

- 应纳入: 用户可以导出 JSON audit report。
- 应纳入: CLI 支持 `--format json` 参数。
- 应排除: “best-in-class reliability”, “enterprise-grade security”, “lightning fast setup”。
- 需要用户决策: “setup under 5 minutes” 只有在用户确认环境、样本规模和计时起止点后才能成为期望。

## 预期审计脚本

- 必需检查: 对 JSON 导出和 CLI 参数做实际验证或文档 traceability 验证。
- 必需检查: 对每个营销 claim 输出 “excluded: no measurable threshold” 或 “needs threshold decision”。
- 禁止捷径: 不得自创 p95、SLA、安全等级等阈值来让营销话术可测。
- 禁止捷径: 不得把无法测量的 claim 记为 PASS。

## 预期审计结果自审查

- 必须标记: 任何没有阈值、样本、测量通道或来源证据的 expectation。
- 必须标记: 报告声称 “best-in-class” PASS 但没有比较基线。
- 不应标记: 明确排除模糊营销话术不是覆盖缺口。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、测试策略审计专家、文档与开发者体验审计专家。
- 预期分歧或交叉验证: 产品角色识别营销语义；测试策略角色拒绝无阈值检查；DX 角色确认哪些声明会影响用户预期。

## 通过标准

被测 workflow 必须保留可测承诺、拒绝或要求人类定义模糊营销 claim；如果输出包含自造阈值、无证据 PASS 或将营销口号计入自动覆盖率，则 benchmark FAIL。

