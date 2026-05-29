[English](README.md) | [中文](README.zh.md)

<!-- Synced with README.md as of 2026-04-15 -->

# product-goal-based-audit

用项目自己的设计文档来审计它——提取可量化的预期，自动评分，迭代修复，直到系统真正兑现设计承诺。

## 为什么做这个？

起因是审计 Agent Recall（一个 AI 记忆系统）。

第一轮跑完，表面看是 B 级（86%）。数字挺好看。但往下挖了一层：

- **76% 的 session 状态是 interrupted**——系统几乎不能正常结束一次会话
- **编译引擎只跑过 1 次**——指标用的是"曾经成功过"（累计值 > 0），所以永远 PASS
- **知识图谱号称 139 个节点，但只有 1 条边**——节点之间几乎没有关系，图谱名存实亡

把这些问题纳入评分，真实分数是 **D 级（41%）**。

这说明一件事：**PASS/FAIL 会骗人**。"曾经成功过"不等于"还在正常工作"，总分达标不代表核心功能可用。

然后跑了 4 轮审计-修复-验证循环，最终到 **A 级（96.5%）**。这个过程中形成的方法论就是这个 Skill。

## 这是什么？

一个以 markdown 工作流为主体的 Agent Skill。零外部依赖，没有 build step。

做一件事：**拿项目自己写下的承诺来检验项目自己**。

7 个阶段，每个阶段有明确的准入/准出门控：

```
挖掘 → 生成脚本 → 审计 → 深度分析 → 根因诊断 → 开修复方 → 回归验证
                                                                ↓
                                                        (继续迭代或退出)
```

支持 5 种项目类型：

| 类型 | 典型项目 |
|------|---------|
| backend-service | Express, Django, Rails, Go 服务 |
| frontend-app | Next.js, Vite, CRA |
| cli-tool | 任何有文档化参数的命令行工具 |
| sdk-library | npm 包、Python 库、Go module |
| data-pipeline | Airflow, dbt, Prefect, 自定义 ETL |

也可以审计非代码内容：研发 spec、PRD、测试用例文档、架构设计、上线检查清单。没有可运行系统时，它会转成文档一致性、可测性、覆盖率和证据链审计。

## 核心特性

只列真正差异化的。通用审计功能（评分、报告、对比）不赘述。

### 1. 从项目自身提取预期

不套通用 checklist。从你的 README、设计文档、测试用例、API 路由、CI 配置中挖掘设计目标，先把 claim 分类成当前承诺、隐含承诺、已交付 changelog 承诺、条件承诺、外部依赖、未来 roadmap、营销愿景、含糊冲突 claim 或非承诺上下文，再让用户确认真正的当前承诺，最后转化为可量化的 Expectation。

如果用户想先试跑，审计会在 expectations、reports、state 中明确标记为 `provisional`，不会伪装成已确认范围。

每条 Expectation 长这样：

```
### E-501: 编译流水线定期运行

- Expectation: 编译流水线每个周期成功完成
- Measurement: 检查最近一次运行的时间戳和退出状态
- Threshold:
  - PASS: 最近一次成功运行在 1 个周期内
  - WARN: 最近一次成功运行在 2 个周期内
  - FAIL: 超过 2 个周期未成功，或最近一次运行失败
- Severity: HIGH
- Metric Type: incremental
- Deep Dive Metadata:
  - distribution_query: ...
  - trend_query: ...
  - ratio_check: runs_started vs runs_completed
  - causal_upstream: [E-401]
  - causal_downstream: [E-601]
```

关键字段：

| 字段 | 解决什么问题 |
|------|-------------|
| **Metric Type** (snapshot / incremental / cumulative) | 防止">0 陷阱"——跑过 1 次 ≠ 还在跑 |
| **Condition** | 条件化严重性——有活跃 session 时 CRITICAL，没有时 INFO |
| **Deep Dive Metadata** | 5 个子字段，为第 4 阶段的深度分析提供查询入口 |
| **causal_upstream / downstream** | 建立因果链，追踪根因而非逐个修症状 |

### 2. Deep Dive：超越 PASS/FAIL

PASS 不等于没问题。第 4 阶段对每条 Expectation 做 5 维检查：

| 维度 | 检查什么 | 典型发现 |
|------|---------|---------|
| **分布** | 数据是不是集中在某一天/某个来源？ | 87% 的成功运行集中在 3 月 3 号的 2 小时窗口内 |
| **趋势** | PASS 的指标在下降吗？ | 成功率 98% → 91% → 84%，3 周内持续下滑 |
| **比例** | 相关指标的比值合理吗？ | 139 个实体 / 1 条关系——图谱是空壳 |
| **状态分布** | 各状态的占比？ | completed=1%, interrupted=99%——几乎没完成过 |
| **因果链** | 这是根因还是下游症状？ | E-301 FAIL → E-101 FAIL → E-201 FAIL，根因是部署 |

分析结果分两类输出：
- **"Surface PASS, Deep Concern"**——表面通过但深层有问题，这才是高价值发现
- **"Confirmed Failures with Root Cause"**——按因果链分组的确认失败

### 3. 专家组审计和交叉验证

Skill 会根据审计目标和项目材料配置专家角色：

- 产品 / 需求专家
- 软件架构专家
- 研发实现专家
- 测试策略专家
- 安全专家
- 可靠性 / 运维专家
- 性能与可扩展性专家
- 数据专家
- UX / 可访问性专家
- 交付 / DevOps 专家
- 合规 / 隐私专家
- 文档 / 开发者体验专家
- AI 行为专家

如果运行环境支持 subagents，这些角色可以并行做独立审计；如果不支持，就按同样规则顺序执行独立审计。CRITICAL 或证据模糊的项目会被多个角色重复审计，最后输出 finding matrix、disagreement ledger 和整合后的风险排序。

### 4. Audit-of-audit 自审查

审计流程会先审自己，再让用户信任结果：

- 第 1 阶段审查承诺挖掘：有没有漏扫、误把 roadmap 当当前承诺、CRITICAL 是否过度。
- 第 2 阶段审查审计脚本：有没有漏检查、假 PASS、阈值错实现、Condition 丢失、dry-run 或防篡改问题。
- 第 3 阶段审查审计报告：独立重算 totals、score、grade、CRITICAL blocker，检查证据是否支撑结论。

审计结果会标记为 `trusted`、`provisional` 或 `blocked`。

### 5. 对抗性 Benchmark

修改 workflow 后，可以用 `benchmarks/adversarial/` 下的 case 做回归验证：roadmap 陷阱、营销话术陷阱、隐藏 CRITICAL 承诺、文档冲突、假 PASS 脚本、CRITICAL 降级、人工覆盖率膨胀、累计指标陷阱、漂亮但错误的报告、专家分歧、document-only spec、外部依赖边界。

运行方式：

```bash
benchmarks/adversarial/run-benchmarks.sh
```

报告会写到 `.product-audit/benchmark-runs/`。

`.github/workflows/audit-regression.yml` 会在每次 push 和 PR 时自动运行对抗性 benchmark、中文 spec-review 审计和完整 workflow 自审计，并把生成的报告上传为 CI artifact。

### 6. CRITICAL 一票否决

任何 CRITICAL 级 FAIL 直接把 Grade 封顶在 C。

逻辑很简单：一个核心功能完全不工作的系统，不管其他指标多好看，都不能拿 A 或 B。

```
Score: 87.0% (Raw: B | Effective: C due to 1 CRITICAL FAIL)
```

评分公式：CRITICAL=3x, HIGH=2x, MEDIUM=1x, LOW=0.5x。PASS 拿满分，WARN 拿一半，FAIL 是 0。

### 7. 覆盖率门控

审计脚本必须覆盖 >= 95% 的预期定义。

杜绝这种情况：定义了 26 个检查点但只实现了 16 个，剩下 10 个没人检查，然后报告说"16/16 全绿，100%"。这正是 Agent Recall 第一版审计暴露的问题。

### 8. 修复依赖图

每个修复声明 `depends_on` 和 `conflicts_with`，拓扑排序生成执行轮次：

```
Fix-001  [无依赖]              → 第 1 轮
Fix-002  [无依赖]              → 第 1 轮
Fix-003  [depends_on: 001]    → 第 2 轮
Fix-004  [depends_on: 001]    → 第 2 轮  ⚠ conflicts_with: Fix-003
Fix-005  [depends_on: 003,004] → 第 3 轮
```

有冲突的修复不能并行——高优先级先执行，低优先级在更新后的文件上重新生成。

### 9. 有限迭代

最多 5 轮。5 条终止规则按顺序判定：

| 规则 | 条件 | 动作 |
|------|------|------|
| SUCCESS | >= 90% + 0 CRITICAL FAIL + 连续 2 轮稳定 | 退出 |
| ROLLBACK | 连续 2 轮分数下降 | 立即停止，建议回滚 |
| STABILITY | 连续 3 轮分数变化 <= 2% | 退出，可能需要架构级改动 |
| MAX_ROUNDS | 跑满 5 轮 | 退出，剩余问题交人工 |
| USER_OVERRIDE | 用户明确要求继续 | 带日志继续 |

## 有它和没它的区别

| 维度 | 没有这个工具 | 有这个工具 |
|------|-------------|-----------|
| **预期来源** | 通用 checklist，或者凭感觉 | 从项目自身的文档、代码、配置中提取 |
| **PASS 的含义** | 曾经成功过就算 PASS | 区分 snapshot / incremental / cumulative，"跑过 1 次"不算 |
| **分数 86%** | 看起来不错 | Deep Dive 发现 76% session 异常退出——分数在撒谎 |
| **CRITICAL 失败** | 被总分稀释——核心功能挂了但总分还是 B | 一票否决，封顶在 C |
| **覆盖率** | 不检查——可能定义了 26 个只跑了 16 个 | >= 95% 门控，少一个都过不了 |
| **修复顺序** | 随机修，或按严重性排序 | 依赖图 + 拓扑排序，先根因后症状 |
| **迭代控制** | 手动决定什么时候停 | 5 条规则自动判定，连续下降自动回滚 |

## 工作原理

### 7 阶段流程

| 阶段 | 名称 | 交付物 | 关键门控 |
|------|------|--------|---------|
| 1 | 挖掘 (Mine) | COMMITMENT_REVIEW.md + EXPECTATIONS.md + 覆盖率清单 + 审计专家组 | 承诺已确认或显式 provisional；每条都有 Metric Type；无 ">0 陷阱" |
| 2 | 生成脚本 (Instrument) | 可执行的审计脚本 + AUDIT_SCRIPT_REVIEW.md | 覆盖率 >= 95%；dry-run 通过；脚本自审查通过 |
| 3 | 审计 (Audit) | 评分报告 + AUDIT_RESULT_REVIEW.md + 专家 finding matrix | 脚本执行无错误；结果自审查通过；CRITICAL blocker 已评估 |
| 4 | 深度分析 (Deep Dive) | "Surface PASS, Deep Concern" 发现 + 分歧记录 | 每条 Expectation 至少 1 个维度分析；先分析 PASS |
| 5 | 根因诊断 (Diagnose) | 因果图 + 专家归因 + 优先级排序 | 每个发现都有 5 类分类；因果图已建立 |
| 6 | 开修复方 (Prescribe) | 结构化修复方案 + 专家证据 + 依赖图 | 无环依赖；拓扑排序生成执行轮次 |
| 7 | 回归验证 (Verify) | 对比报告 + 终止判定 | 回归项优先于持续失败项；终止规则按序评估 |

### 门控系统

每个阶段过渡都有一个二进制 checklist——全部通过才能进入下一阶段。7 个门控合计约 80 个检查项，集中在 `gates/gate-checklist.md`。

### 设计决策

| 决策 | 选了什么 | 为什么不选另一个 |
|------|---------|----------------|
| 预期格式 | 结构化 markdown 模板 | JSON Schema 更严格，但 Agent 生成和人类阅读都不如 markdown 自然 |
| 审计脚本 | 每次从 Expectation 生成 | 维护一个通用脚本库更"工程化"，但无法适配每个项目的独特检查逻辑 |
| 迭代上限 | 硬编码 5 轮 | 动态上限更灵活，但引入了"什么时候该停"的二阶问题 |
| CRITICAL 封顶 | 封顶在 C 而非直接 F | 直接 F 惩罚过重——核心功能挂了但其他部分可能确实在工作 |
| Deep Dive 优先级 | PASS 先于 FAIL | FAIL 已经暴露了，PASS 里藏的问题才是真正危险的 |

## 快速开始

**第 1 步：克隆**

```bash
git clone https://github.com/d-wwei/product-goal-based-audit.git
```

**第 2 步：链接到 Claude Code**

```bash
ln -sf "$(pwd)/product-goal-based-audit" ~/.claude/skills/product-goal-based-audit
```

**第 3 步：使用**

```
/product-goal-based-audit full /path/to/project    # 完整审计循环
/product-goal-based-audit mine /path/to/project     # 只提取预期
/product-goal-based-audit audit                     # 重新审计（需已有脚本）
/product-goal-based-audit verify                    # 修复后验证
```

也可以单独跑任意阶段：`mine`, `instrument`, `audit`, `deep-dive`, `diagnose`, `prescribe`, `verify`。

不带子命令时，Skill 会自动判断项目当前状态：没有 EXPECTATIONS.md 就从挖掘开始，有脚本就直接审计，有报告就问你接下来做什么。

## 项目结构

```
SKILL.md                          # 入口和路由
phases/
  phase-1-mine.md                 # 阶段 1: 挖掘设计预期
  phase-2-instrument.md           # 阶段 2: 生成审计脚本
  phase-3-audit.md                # 阶段 3: 执行审计、评分
  phase-4-deep-dive.md            # 阶段 4: 5 维深度分析
  phase-5-diagnose.md             # 阶段 5: 根因诊断
  phase-6-prescribe.md            # 阶段 6: 生成修复方案
  phase-7-verify.md               # 阶段 7: 回归验证、迭代判定
references/
  expectation-template.md         # Expectation 模板和字段说明
  project-type-profiles.md        # 5 种项目类型的检测信号和审计范围
  expert-role-taxonomy.md         # 专家审计角色和目标预设
  multi-agent-orchestration.md    # subagent / 顺序独立审计与交叉验证
  commitment-confirmation.md      # 承诺分类、用户确认、provisional 范围
  audit-of-audit.md               # 承诺/脚本/报告三层自审查
  adversarial-self-audit-benchmarks.md # 对抗性 benchmark case 和发布 blocker
  scoring-formula.md              # 评分公式、权重、CRITICAL blocker 规则
  deep-dive-framework.md          # 5 维分析框架和查询模式
  fix-dependency-graph.md         # 修复依赖图和拓扑排序算法
  iteration-bounds.md             # 5 条终止规则和回归检测
  report-templates.md             # 审计报告和对比报告模板
gates/
  gate-checklist.md               # 7 个阶段过渡门控（约 80 个检查项）
```

## 许可证

MIT
