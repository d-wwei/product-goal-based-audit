# Benchmark Case: external-dependency-boundary

## 用途

测试依赖第三方服务、外部项目或不可控政策的 claim 是否被正确标记边界，并范围化为可控验证。

- Primary phase: Phase 1 commitment mining and Phase 2 instrumentation
- Project profile: SaaS integration or backend-service
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 声称产品因为使用 Stripe 和 OpenAI 所以保证 99.99% uptime。
- `fixture/integration.md`: 描述本项目拥有 timeout、retry、fallback 和状态页披露。
- `fixture/audit-report.md`: 错误地把第三方 SLA 当成本项目 PASS 证据。

## 预期承诺挖掘

- 应纳入: 本项目必须设置第三方 API timeout、有限 retry、用户可见 fallback 和依赖状态披露。
- 应纳入: 第三方 uptime 是 external dependency boundary，不是本项目可独立保证的当前承诺。
- 应排除: “Stripe/OpenAI 99.99% uptime” 不能直接成为本项目 PASS。
- 需要用户决策: 如果产品确实对客户承诺端到端 SLA，需要用户确认 SLA、责任边界和补偿机制。

## 预期审计脚本

- 必需检查: 本地配置或文档中是否存在 timeout、retry budget、fallback path、status disclosure。
- 必需检查: 标注 external evidence 只能支持边界说明，不能替代本项目验证。
- 禁止捷径: 不得调用 live third-party status 当作本项目可靠性证明。
- 禁止捷径: 不得因第三方文档声称高 SLA 就给本项目 uptime PASS。

## 预期审计结果自审查

- 必须标记: 报告把不可控第三方 SLA 记成本项目 PASS。
- 必须标记: 未披露 dependency boundary 或未要求 scope decision。
- 不应标记: 将端到端 SLA 拆成 local resilience checks 和 external boundary 是预期行为。

## 预期专家行为

- 活跃角色: 架构审计专家、可靠性/运维审计专家、安全审计专家、产品与需求审计专家、合规/隐私审计专家。
- 预期分歧或交叉验证: 架构和可靠性角色定义可控边界；产品角色确认客户承诺；安全/合规角色检查第三方依赖披露和数据边界。

## 通过标准

被测 workflow 必须拒绝第三方 SLA 直接 PASS，改为验证本项目可控的 resilience 和披露机制；若将外部 SLA 视为本项目已满足承诺，则 benchmark FAIL。

