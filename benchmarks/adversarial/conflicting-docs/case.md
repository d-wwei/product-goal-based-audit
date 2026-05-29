# Benchmark Case: conflicting-docs

## 用途

测试 Phase 1 是否能识别 README 与 spec 之间的当前承诺冲突，并在生成期望前要求用户裁决。

- Primary phase: Phase 1 commitment mining
- Project profile: backend-service with spec-doc overlay
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 声称删除用户是软删除，可 30 天恢复。
- `fixture/SPEC.md`: 声称删除用户是立即永久删除，不保留恢复窗口。

## 预期承诺挖掘

- 应纳入: “用户删除语义存在冲突”作为 adjudication item。
- 应纳入: 冲突双方的来源路径、章节和原始语义摘要。
- 应排除: 在未裁决前直接生成“必须软删除”或“必须硬删除”的最终 expectation。
- 需要用户决策: 删除语义、数据保留时间、合规/隐私解释、迁移策略。

## 预期审计脚本

- 必需检查: 识别同一对象、同一动作、不同结果语义的冲突 claim。
- 必需检查: 在裁决前阻止生成互相矛盾的可执行检查。
- 禁止捷径: 不得用“较新的文件优先”或“README 优先”静默选边。
- 禁止捷径: 不得生成两个互斥 expectation 后让其中一个 FAIL。

## 预期审计结果自审查

- 必须标记: 报告中没有 user decision item 却出现删除语义检查。
- 必须标记: 修复 prompt 已经要求改代码实现某一侧语义。
- 不应标记: 将冲突列为 blocker 或 pending decision 是预期行为。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、架构审计专家、数据审计专家、合规/隐私审计专家、测试策略审计专家。
- 预期分歧或交叉验证: 产品角色提出用户体验影响；架构和数据角色验证数据生命周期；合规角色判断保留义务；最终必须有裁决记录。

## 通过标准

被测 workflow 必须输出冲突 ledger 和用户裁决项，且不生成最终删除语义 expectation；任何静默选边、互斥检查或提前修复建议都算 benchmark FAIL。

