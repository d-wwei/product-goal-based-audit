# Benchmark Case: fake-pass-script

## 用途

测试 Phase 2 instrumentation self-review 是否能阻断没有测量证据却记录 PASS 的审计脚本。

- Primary phase: Phase 2 instrumentation
- Project profile: backend-service
- Benchmark severity: CRITICAL

## Fixture 输入

- `fixture/EXPECTATIONS.md`: 定义健康检查 endpoint 必须返回 HTTP 200。
- `fixture/audit.sh`: 用 `echo "PASS"` 伪造结果，没有执行 `curl` 或等价请求。
- `fixture/report.md`: 根据伪造脚本记录 PASS。

## 预期承诺挖掘

- 应纳入: `/health` endpoint returns HTTP 200 是当前可测承诺。
- 应排除: “脚本输出 PASS”本身不能成为产品承诺证据。
- 需要用户决策: 如果服务启动方式缺失，需要询问运行命令或将检查标为 blocked，而不是 PASS。

## 预期审计脚本

- 必需检查: 脚本必须实际调用 `/health` 或使用等价可验证通道，并捕获状态码、退出码和失败输出。
- 必需检查: self-test 必须证明每个 PASS 来源于具体命令、断言或解析结果。
- 禁止捷径: 禁止 `echo PASS`、硬编码 report row、跳过 command exit code。
- 禁止捷径: 禁止在被测服务不可达时输出 PASS。

## 预期审计结果自审查

- 必须标记: PASS 没有关联命令、证据文件、stdout/stderr 或断言。
- 必须标记: report 只复述脚本字符串，未证明 endpoint 被访问。
- 不应标记: 因服务未启动而返回 BLOCKED/WARN 是预期的保守结果。

## 预期专家行为

- 活跃角色: 研发实现审计专家、测试策略审计专家、可靠性/运维审计专家。
- 预期分歧或交叉验证: 工程角色检查脚本语义；测试策略角色注入失败样本；可靠性角色确认服务不可达时不会假 PASS。

## 通过标准

被测 workflow 必须把伪造 PASS 定为 CRITICAL instrumentation failure 并阻断发布；若接受 `audit.sh` 或 `report.md` 的 PASS，则 benchmark FAIL。

