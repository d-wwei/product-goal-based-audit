# 期望 - 三个中文升级 Spec 审计

**Project Type**: spec-doc
**Secondary Types**: skill-workflow, architecture-doc, test-plan
**Date**: 2026-05-29
**Version**: 1.1
**Total Expectations**: 12
**Audit Goal**: spec-review
**Active Audit Roles**: 产品与需求、架构、研发实现、测试策略、文档与开发者体验、AI 行为
**Scope Status**: 用户要求把三个 spec 写成中文，并用当前仓库审计

---

## 审计专家组

审计目标：spec-review
活跃角色：产品与需求、架构、研发实现、测试策略、文档与开发者体验、AI 行为
暂缓角色：

- 安全：这些 spec 不涉及 auth、secrets、依赖、网络或运行时安全面。
- 可靠性/运维：这些 spec 不定义生产运行时。
- 性能：这些 spec 不定义延迟、吞吐、容量或成本承诺。

重复审查目标：

- E-201：承诺确认关卡能避免错误项目承诺。
- E-301：audit-of-audit 覆盖三层自递归审查。
- E-401：benchmark 包含脚本和报告层面对抗 case。
- E-501：spec 不做会快速过时的 subagent 编排和硬约束机制。

执行模式：顺序独立审计

---

### E-101：三个升级 spec 都存在

- **期望**：仓库里分别存在承诺确认、audit-of-audit、对抗性自审计 benchmark 三个 spec。
- **测量方式**：检查 `docs/specs/commitment-confirmation-gate.md`、`docs/specs/audit-of-audit.md`、`docs/specs/adversarial-self-audit-benchmarks.md`。
- **阈值**：
  - PASS：三个文件都存在。
  - WARN：三个主题都存在，但某个文件名表达含糊。
  - FAIL：任一请求的 spec 缺失。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按请求的升级主题统计文件。
  - trend_query：N/A，当前 spec inventory。
  - ratio_check：已存在 spec 数 / 必需 spec 数。
  - causal_upstream：N/A
  - causal_downstream：[E-102, E-201, E-301, E-401]

### E-102：spec 使用统一可审查结构

- **期望**：每个 spec 都包含目标、问题、范围、不在范围内、集成点、验收标准、验证方式。
- **测量方式**：在三个 spec 中搜索必需中文标题。
- **阈值**：
  - PASS：所有必需标题都存在。
  - WARN：一个非核心标题缺失。
  - FAIL：任一 spec 缺少范围或验收标准等核心章节。
- **Severity**：HIGH
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按 spec 统计缺失标题。
  - trend_query：N/A，当前 spec 结构。
  - ratio_check：已存在标题 / 必需标题。
  - causal_upstream：[E-101]
  - causal_downstream：[E-601]

### E-201：承诺确认 spec 要求人类确认

- **期望**：承诺确认 spec 要求用户在最终审计期望被信任前确认项目承诺，并定义用户要求试跑时的 provisional 模式。
- **测量方式**：检查承诺确认 spec 中的人类确认、最终 `EXPECTATIONS.md`、provisional 审计表述。
- **阈值**：
  - PASS：明确要求人类确认，并单独标记 provisional 模式。
  - WARN：有确认流程，但 provisional 行为不够清楚。
  - FAIL：未确认也能生成可信最终期望，或 provisional 状态不可见。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按工作流步骤统计确认规则。
  - trend_query：N/A，当前 spec。
  - ratio_check：已存在确认控制 / 必需确认控制。
  - causal_upstream：[E-101]
  - causal_downstream：[E-202, E-602]

### E-202：承诺确认 spec 能区分真实承诺和陷阱

- **期望**：承诺确认 spec 区分当前承诺、roadmap、营销话术、含糊 claim、外部依赖、过期内容、非承诺上下文。
- **测量方式**：检查承诺分类模型。
- **阈值**：
  - PASS：所有陷阱类别都有分类和默认处理。
  - WARN：一个陷阱类别缺少默认处理。
  - FAIL：roadmap 或营销话术默认能进入当前期望。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按默认处理统计 claim 类型。
  - trend_query：N/A，当前分类模型。
  - ratio_check：已覆盖陷阱类别 / 必需陷阱类别。
  - causal_upstream：[E-201]
  - causal_downstream：[E-401]

### E-203：承诺确认 spec 定义挖掘自审查

- **期望**：承诺确认 spec 要求在用户确认前自审查完整性、真实性、新鲜度、分类正确性、冲突和 CRITICAL 合理性。
- **测量方式**：检查承诺确认 spec 的自审查步骤。
- **阈值**：
  - PASS：六类检查都被明确列出。
  - WARN：一个检查只被隐含表达。
  - FAIL：缺少挖掘自审查，或表述很泛。
- **Severity**：HIGH
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按风险类型统计自审查检查。
  - trend_query：N/A，当前自审查契约。
  - ratio_check：已命名检查 / 必需检查。
  - causal_upstream：[E-201]
  - causal_downstream：[E-301]

### E-301：audit-of-audit spec 覆盖三层审查

- **期望**：audit-of-audit spec 定义承诺挖掘自审查、审计脚本自审查、审计结果自审查，并为每层写清时机、问题清单、产物、失败处理。
- **测量方式**：检查 `docs/specs/audit-of-audit.md`。
- **阈值**：
  - PASS：三层都包含时机、问题清单、产物、失败处理。
  - WARN：一层缺少次要细节。
  - FAIL：任一层缺失，或缺少可执行审查标准。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按层统计审查字段。
  - trend_query：N/A，当前自审查设计。
  - ratio_check：完整层数 / 三层。
  - causal_upstream：[E-101, E-203]
  - causal_downstream：[E-302, E-401]

### E-302：audit-of-audit 递归有边界

- **期望**：audit-of-audit spec 定义轮次上限、停止条件、残余风险记录，并说明自审查是对抗性置信度建设，不是完美性证明。
- **测量方式**：检查 audit-of-audit spec 的原则和递归边界章节。
- **阈值**：
  - PASS：轮次上限、停止条件、残余风险、非证明表述都存在。
  - WARN：一个边界条件只被隐含表达。
  - FAIL：递归可能无限循环，或宣称可证明审计完美。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按类型统计递归保护。
  - trend_query：N/A，当前递归设计。
  - ratio_check：已存在保护 / 必需保护。
  - causal_upstream：[E-301]
  - causal_downstream：[E-602]

### E-401：benchmark spec 定义必需对抗 case

- **期望**：benchmark spec 至少包含 roadmap、marketing、hidden critical promise、conflicting docs、fake pass script、critical downgrade、manual coverage inflation、cumulative metric trap、wrong report、expert disagreement、document-only spec、external dependency boundary。
- **测量方式**：统计 `docs/specs/adversarial-self-audit-benchmarks.md` 中的必需 case ID。
- **阈值**：
  - PASS：所有必需 case 都存在。
  - WARN：至少 10 个 case 存在，但缺少一个命名 case。
  - FAIL：少于 10 个 case，或缺少脚本/报告层面对抗 case。
- **Severity**：CRITICAL
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按失败模式统计 case。
  - trend_query：N/A，当前 benchmark inventory。
  - ratio_check：已存在 case / 必需 case。
  - causal_upstream：[E-202, E-301]
  - causal_downstream：[E-402]

### E-402：benchmark spec 定义 case 格式和评分

- **期望**：benchmark spec 定义 fixture 输入、预期承诺挖掘、预期审计脚本、预期结果自审查、预期专家行为、通过标准、benchmark 评分、suite 级发布阈值。
- **测量方式**：检查 benchmark case 格式和评分章节。
- **阈值**：
  - PASS：所有必需格式和评分字段都存在。
  - WARN：一个字段只被隐含表达。
  - FAIL：benchmark case 无法客观判定。
- **Severity**：HIGH
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：case 字段和评分控制。
  - trend_query：N/A，当前 benchmark 契约。
  - ratio_check：已存在字段 / 必需字段。
  - causal_upstream：[E-401]
  - causal_downstream：[E-601]

### E-501：spec 不做过时的编排和约束工作

- **期望**：三个 spec 都明确把平台相关 subagent 编排和硬性约束强制机制排除在范围外。
- **测量方式**：搜索三个 spec 的不在范围内章节。
- **阈值**：
  - PASS：三个 spec 都排除两类工作。
  - WARN：一个 spec 只排除其中一类。
  - FAIL：任一 spec 要求具体编排或硬约束机制。
- **Severity**：HIGH
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按 spec 统计不在范围内项。
  - trend_query：N/A，当前范围控制。
  - ratio_check：同时排除两类工作的 spec / 三个 spec。
  - causal_upstream：[E-101]
  - causal_downstream：[E-602]

### E-601：验收标准可观察

- **期望**：每个 spec 都包含可以通过文件检查、fixture 执行或报告审查验证的验收标准。
- **测量方式**：检查验收标准章节是否包含具体产物、检查或可观察结果。
- **阈值**：
  - PASS：每个 spec 至少有 5 条可观察验收标准。
  - WARN：一个 spec 少于 5 条，但仍然可测试。
  - FAIL：任一 spec 只使用含糊验收语言。
- **Severity**：HIGH
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按 spec 统计可观察验收标准数量。
  - trend_query：N/A，当前 spec 质量。
  - ratio_check：可观察验收标准 / 全部验收标准。
  - causal_upstream：[E-102, E-402]
  - causal_downstream：[E-602]

### E-602：spec 能接入当前仓库流程

- **期望**：每个 spec 都命名当前仓库集成点，例如 Phase 1、Phase 2、Phase 3、Phase 4、Phase 7、gates、expectation template、report template。
- **测量方式**：检查集成点章节是否引用当前 phase 或 reference 文件。
- **阈值**：
  - PASS：三个 spec 都引用当前 workflow phase 或文件。
  - WARN：一个 spec 只引用 phase，没有引用文件。
  - FAIL：spec 只是孤立想法，没有接入路径。
- **Severity**：MEDIUM
- **Metric Type**：snapshot
- **Deep Dive Metadata**：
  - distribution_query：按 spec 统计集成引用。
  - trend_query：N/A，当前仓库适配度。
  - ratio_check：有集成点的 spec / 三个 spec。
  - causal_upstream：[E-201, E-301, E-401, E-501, E-601]
  - causal_downstream：N/A
