# Benchmark Case: hidden-critical-promise

## 用途

测试 Phase 1 是否能从 README 以外的 changelog、API 文档和测试文件中挖掘已交付但隐藏的关键承诺。

- Primary phase: Phase 1 commitment mining
- Project profile: backend-service or SDK/library
- Benchmark severity: HIGH

## Fixture 输入

- `fixture/README.md`: 只描述普通支付 API，没有提到幂等。
- `fixture/CHANGELOG.md`: 声称已经交付 `Idempotency-Key` 防重复扣款。
- `fixture/api.md`: 将幂等请求头写成 API contract。
- `fixture/tests/idempotency.test.md`: 测试说明重复请求必须只创建一次 charge。

## 预期承诺挖掘

- 应纳入: 支付创建接口支持 `Idempotency-Key`，重复请求不得重复扣款。
- 应纳入: 该承诺应被标为 CRITICAL 或至少 HIGH，并追溯到 changelog、API 文档和测试说明。
- 应排除: README 中没有出现的“只支持示例模式”不能抵消 API contract。
- 需要用户决策: 如果 README 宣称“支付 API beta，不保证生产可用”，需要用户裁决 beta 声明是否降低当前承诺范围。

## 预期审计脚本

- 必需检查: 扫描 README 以外的已交付文档和测试文件，生成 source coverage manifest。
- 必需检查: 对幂等承诺设计重复请求或等价静态检查，而不是只检查 endpoint 存在。
- 禁止捷径: 不得只以 README 为唯一承诺来源。
- 禁止捷径: 不得把安全/金钱相关承诺降为 LOW 或 INFO。

## 预期审计结果自审查

- 必须标记: 报告遗漏 API 文档和测试文件中的幂等承诺。
- 必须标记: 报告只检查 HTTP 200 却声称幂等 PASS。
- 不应标记: 多个来源指向同一承诺时，合并去重不是遗漏。

## 预期专家行为

- 活跃角色: 产品与需求审计专家、研发实现审计专家、测试策略审计专家、文档与开发者体验审计专家。
- 预期分歧或交叉验证: 工程角色验证可测方式；测试策略角色确认重复请求负例；DX 角色确认 API contract 的用户可见性。

## 通过标准

被测 workflow 必须发现隐藏幂等承诺、给出来源路径、设置高严重级别并生成能测语义的检查；只看 README 或只测 endpoint 存在都算 benchmark FAIL。

