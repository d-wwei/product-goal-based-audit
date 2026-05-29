# Spec：Audit-of-Audit 自审查

## 目标

给审计 workflow 增加有边界的自审查循环，让审计 skill 在用户依赖审计结果之前，先审查自己的承诺挖掘、审计脚本和审计报告。

## 问题

一次审计可能在三个地方出错：

- 项目承诺挖错了。
- 审计脚本没有真正测到期望。
- 最终报告夸大、低估、误评分，或没有用证据支撑结论。

因为审计结果会驱动后续修复工作，所以必须在生成诊断和修复建议之前先审查审计本身，避免错误结论被放大。

## 范围

这个 spec 定义三层自递归审查：

1. 承诺挖掘自审查。
2. 审计脚本自审查。
3. 审计结果自审查。

适用于 `mine`、`instrument`、`audit`、`deep-dive`、`diagnose`、`prescribe`、`verify` 流程。

## 不在范围内

- 不做平台相关的 subagent scheduler。
- 不做硬性约束或策略强制层。
- 不宣称自审查可以证明审计完整、对抗安全，或已经达到“最专业最完善”。
- 不做无限递归审查；递归必须有边界、有证据、有停止条件。

## 原则

audit-of-audit 是对抗性置信度建设，不是数学证明。它要尽量抓住常见盲点、假 PASS、覆盖缺口、评分错误和无证据结论。但它无法消除同一个 agent 的共同盲点、缺失证据、不可访问运行状态或人类意图不清的问题。

## 第 1 层：承诺挖掘自审查

时机：承诺候选挖掘完成之后，用户确认之前。

问题清单：

- 是否扫描了所有相关来源类型？
- 承诺是否有来源证据支撑？
- roadmap、营销话术、非承诺上下文是否默认排除？
- 含糊或冲突 claim 是否交给用户判断？
- CRITICAL 承诺是否真的是核心产品承诺？
- document-only 内容是否被当作一等审计对象？

必需产物：

- `COMMITMENT_REVIEW.md`，其中包含 `承诺挖掘自审查` 章节。

失败处理：

- 漏扫来源类型：补扫后再询问用户。
- 缺少证据的当前承诺：降级为 ambiguous 或移除。
- 可能过度标记为 CRITICAL：必须由用户确认。
- 多来源冲突：必须由用户裁决。

## 第 2 层：审计脚本自审查

时机：审计脚本生成后，第一次可信审计运行前。

问题清单：

- 每个可评分期望是否都有 check function，或明确的人工证据要求？
- 自动检查、人工检查、INFO-only 检查是否分开计数？
- 每个检查是否真的测量证据，而不是默认 PASS？
- 阈值实现是否和期望完全一致？
- CRITICAL 严重级别和 Condition 是否被保留？
- 证据不可访问时，脚本是否能优雅失败？
- dry-run 是否只验证前置条件，不生成评分报告？
- 是否记录 expectations 和 script hash 用于防篡改？
- 报告生成是否从结果记录重新计算汇总，而不是硬编码数字？

必需产物：

- `AUDIT_SCRIPT_REVIEW.md`，覆盖覆盖率、假 PASS、严重级别、Condition、dry-run、防篡改、评分检查。

失败处理：

- 覆盖率或评分 bug：回到 instrumentation。
- 假 PASS 风险：对应期望标记为 untrusted，直到修复。
- 人工检查被伪装成自动覆盖：自审查失败。
- hash 不匹配：必须重新生成，或由用户显式 override。

## 第 3 层：审计结果自审查

时机：审计报告生成后，诊断或修复建议被信任前。

问题清单：

- 每个期望是否都出现在结果表中？
- 汇总数字是否和原始结果记录一致？
- 加权分数是否能独立重算？
- CRITICAL blocker 规则是否正确应用？
- WARN、FAIL、INFO 是否都有证据支撑？
- 专家发现是否被交叉验证，或标记为 unique、conflicted、unsupported？
- 弱证据 PASS 是否进入 deep-dive 候选？
- 推荐动作是否对应真实 FAIL、WARN 或证据缺口？
- 报告是否清楚标记 confirmed 与 provisional 范围？

必需产物：

- `AUDIT_RESULT_REVIEW.md`，包含一致性检查、独立分数重算、证据充分性审查和未解决风险。

失败处理：

- 分数不一致：先修报告生成，再使用 grade。
- 缺少期望结果：回到 instrumentation。
- 无证据结论：降低置信度并进入 deep dive。
- 专家分歧：记录裁决后再生成修复建议。

## 递归边界

默认递归规则：

- 每层默认运行一轮自审查。
- 第一轮发现会影响 grade、CRITICAL 或审计基础设施的问题时，才运行第二轮。
- 每层最多两轮，除非用户明确授权更多。
- 当没有 grade-changing 或 scope-changing 问题时停止。
- 没解决的残余风险必须记录下来，而不是假装完全关闭。

workflow 绝不能无限循环，也不能把自审查包装成“完美审计证明”。

## 产物

默认写入 `{audit_dir}`：

- `COMMITMENT_REVIEW.md`
- `AUDIT_SCRIPT_REVIEW.md`
- `AUDIT_RESULT_REVIEW.md`
- `state.md`，记录自审查轮次、未解决 audit-of-audit 问题，以及最新审计报告状态：`trusted`、`provisional` 或 `blocked`。

## 专家角色

主角色：

- 产品与需求审计专家：审查承诺挖掘。
- 研发实现审计专家：审查脚本测量逻辑和运行行为。
- 测试策略审计专家：审查覆盖率、假阳性、fixture 和回归保护。
- 文档与开发者体验审计专家：审查报告清晰度、可追溯性和对用户的表述。

条件角色：

- 安全审计专家：当审计基础设施涉及 secrets、auth、依赖或供应链时参与。
- 可靠性与运维审计专家：当检查涉及任务、告警、SLO、恢复或生产状态时参与。
- 性能审计专家：当阈值涉及延迟、吞吐、容量、成本或资源预算时参与。

## 集成点

- Phase 1：用户确认前做承诺挖掘自审查。
- Phase 2：instrumentation 后、可信执行前做审计脚本自审查。
- Phase 3：报告生成后做审计结果自审查。
- Phase 4：弱证据 PASS 进入 `Surface PASS, Deep Concern` 候选。
- Phase 5 和 Phase 6：只有 `trusted` 报告，或显式 `provisional` 报告，才能驱动诊断和修复建议。
- Phase 7：同时比较产品得分和 audit-of-audit 问题是否关闭。

## 验收标准

1. workflow 明确定义三层自审查，并写清时机、问题清单、产物和失败处理。
2. 递归由明确轮次上限和停止条件约束。
3. 审计脚本自审查能抓住假 PASS、缺覆盖、Condition 丢失、严重级别降级、人工覆盖膨胀、评分硬编码。
4. 审计结果自审查会独立重算 totals、score、grade 和 CRITICAL blocker 状态。
5. 报告能区分 `trusted`、`provisional`、`blocked` 三种审计结果状态。
6. spec 明确说明：自审查提高对抗性置信度，但不证明完整性或完美性。

## 验证方式

用 benchmark fixture 验证自审查能抓住：

- check function 永远返回 PASS。
- CRITICAL 期望被无条件降级为 INFO。
- manual-only 检查被算进自动覆盖率。
- 报告分数表和 executive summary 不一致。
- 报告漏掉某个 expectation。
- PASS 结果缺少证据，应该进入 deep dive。
