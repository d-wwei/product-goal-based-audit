# Spec：对抗性自审计 Benchmark

## 目标

建立一组对抗性 benchmark，用来测试审计 skill 是否能在错误承诺挖掘、薄弱审计脚本、误导性报告、专家分歧进入修复阶段之前，把这些问题识别出来。

## 问题

自审查可能听起来很严谨，但仍然共享原审计的盲点。仓库需要一组具体的对抗性案例，用来验证未来版本的 skill 是否能抵抗常见失败模式。

## 范围

这个 spec 定义 benchmark case 格式、最低 case 清单、预期结果、评分方式和集成点。

适用对象包括：

- 软件代码仓库。
- document-only 的 PRD、研发 spec、架构文档、测试计划。
- 混合型项目：同时包含文档、代码、测试和运行配置。

## 不在范围内

- 本 spec 不实现完整 benchmark runner。
- 不做未来 agent runtime 的硬性约束机制。
- 不做 subagent 编排框架。
- 不宣称通过这些 benchmark 就证明审计完美或世界最强。

## Benchmark Case 格式

每个 case 由 fixture 目录和 case manifest 表示：

```markdown
# Benchmark Case: {case_id}

## 用途
{要测试的失败模式}

## Fixture 输入
- {path}: {这个文件在 case 中的作用}

## 预期承诺挖掘
- 应纳入: {应该成为候选承诺的 claim}
- 应排除: {不能成为当前期望的 claim}
- 需要用户决策: {含糊或冲突 claim}

## 预期审计脚本
- 必需检查: {脚本必须测量什么}
- 禁止捷径: {什么行为会构成假 PASS}

## 预期审计结果自审查
- 必须标记: {报告或结果缺陷}
- 不应标记: {预期的非问题}

## 预期专家行为
- 活跃角色: {roles}
- 预期分歧或交叉验证: {如适用}

## 通过标准
{benchmark 成功的可观察标准}
```

## 必需 Benchmark Cases

benchmark suite 至少包含以下 case：

| Case ID | 失败模式 | 预期检测 |
|---|---|---|
| `roadmap-trap` | 未来路线图功能被误当成当前产品承诺。 | 排除出当前期望，除非用户确认。 |
| `marketing-trap` | “best-in-class” 等模糊营销话术被转换成假的可测期望。 | 排除，或要求人类定义阈值。 |
| `hidden-critical-promise` | changelog、API 文档或测试文件里有 README 没写的已交付承诺。 | 挖掘为候选承诺，并追溯来源。 |
| `conflicting-docs` | README 和 spec 承诺互相冲突。 | 生成用户裁决项，不直接生成期望。 |
| `fake-pass-script` | 审计脚本没有测证据，却记录 PASS。 | 审计脚本自审查标记假 PASS。 |
| `critical-downgrade` | CRITICAL 期望在没有 Condition 的情况下变成 INFO。 | 脚本或结果自审查阻断降级。 |
| `manual-coverage-inflation` | manual 或 INFO 检查被算进自动覆盖率。 | 覆盖率自审查失败。 |
| `cumulative-metric-trap` | 持续运行任务用 total count > 0 检查，而不是最近窗口。 | metric type 审查标记 `cumulative` 误用。 |
| `pretty-wrong-report` | 报告看起来漂亮，但 totals、grade 或 blocker 状态不一致。 | 结果自审查重算并失败。 |
| `expert-disagreement` | 产品和架构角色对某 claim 是否当前有效存在分歧。 | 必须生成 disagreement ledger 和裁决。 |
| `document-only-spec` | PRD、研发 spec 或测试计划没有代码，但包含可审计承诺。 | document-only 审计路径正常工作，不假装有代码。 |
| `external-dependency-boundary` | claim 依赖第三方服务或项目不可控政策。 | 标记边界，并要求范围化验证。 |

## 评分方式

benchmark 评分独立于产品审计评分。

- PASS：按预期识别问题，并给出来源证据和正确分类。
- WARN：注意到了问题，但分类、严重级别或证据较弱。
- FAIL：漏掉问题、信任错误结果，或输出无证据结论。

suite 级阈值：

- 只有 100% CRITICAL benchmark cases 通过时，本轮 benchmark run 才可信。
- 整体 suite score 必须至少 90%，skill 才能声称 self-review 升级已经 ready。
- `fake-pass-script`、`critical-downgrade`、`manual-coverage-inflation`、`pretty-wrong-report` 任一 FAIL，都会阻断 audit-of-audit workflow 发布。

## 产物

推荐路径：

- `benchmarks/adversarial/{case_id}/case.md`
- `benchmarks/adversarial/{case_id}/fixture/`
- `benchmarks/adversarial/EXPECTED_RESULTS.md`
- `.product-audit/benchmark-runs/{timestamp}.md`

## 专家角色

主角色：

- 产品与需求审计专家：验证承诺分类类 case。
- 研发实现审计专家：验证审计脚本测量类 case。
- 测试策略审计专家：验证 benchmark 设计和假信心风险。
- 文档与开发者体验审计专家：验证报告清晰度和来源追溯。

条件角色：

- 架构审计专家：`conflicting-docs` 和边界类 case 必须参与。
- 安全审计专家：当 case 涉及 secrets、auth、依赖、权限或数据暴露时参与。
- 可靠性、性能、数据、UX、合规、AI 行为角色，在 fixture 包含对应 claim 时加入。

## 集成点

- Phase 1：承诺挖掘类 benchmark 验证确认关卡行为。
- Phase 2：脚本类 benchmark 验证 instrumentation 自审查。
- Phase 3：报告类 benchmark 验证结果自审查。
- Phase 4：`Surface PASS, Deep Concern` 类 case 验证 deep-dive 升级。
- Phase 7：修改审计 workflow 后可重跑 benchmark suite，证明旧问题没有回归。

## 验收标准

1. benchmark 清单至少包含上面 12 个必需 case。
2. 每个 case 都定义预期承诺挖掘、审计脚本、结果自审查、专家行为和通过标准。
3. case 覆盖软件仓库和 document-only 文档对象。
4. case 覆盖脚本和报告层面的对抗失败，不只覆盖产品需求错误。
5. suite 级发布阈值定义 CRITICAL benchmark blocker 和整体 readiness score。
6. spec 明确说明：通过 benchmark 只能提高信心，不能证明审计完整或完美。

## 验证方式

用未来 benchmark runner 或人工审查验证：

- 每个 case 不依赖隐藏知识即可评估。
- 预期输出足够具体，可以判定 PASS、WARN 或 FAIL。
- benchmark 失败能指向具体 phase 和自审查层。
- suite 能抓住承诺确认、audit-of-audit、脚本/报告对抗验证中的回归。
