# 测试方案与用例清单

测试设计：单元测试验证规则，集成测试验证真实边界（PPT 第 11 页）。运行：`cjpm test`（当前 **19 例全部通过**）。

## 测试覆盖矩阵（PPT 第 11 页六项）

| 维度 | 说明 | 对应用例 |
| --- | --- | --- |
| 确定性 | 相同 seed + locale + 调用序列输出相等 | `testDeterminismEn`、`testDeterminismZhCN`、`testGoldenSampleEnSeed42`、`testGoldenSampleZhSeed42` |
| 合法性 | 格式、范围、UUID 位、日期边界 | `testLegalityEn`、`testLegalityZhCN`、`testValidatorRejectsInvalid`、`testLeapYearRule` |
| 边界 | seed=0 / UInt64.max、小词表、连续调用 | `testBoundarySeeds`、`testConsecutiveCalls` |
| 黄金样例 | 固定回归样本，变更需审阅 | 两个 golden 用例；词表版本由 `testWordListVersion` 锁定 |
| 统计检查 | 固定 seed 多样性回归，降低偶发误报 | `testDifferentSeedsDiffer`、`testConsecutiveCalls`（uuid 不重复） |
| 数据库 | 参数绑定、插入行数、读回字段、约束冲突 | `testSqlInsertAndReadBack`、`testSqlZhCN` |

## 用例清单（19 例）

### `src/faker/faker_test.cj`（13 例）
1. `testDeterminismEn` — 英文同 seed 六字段逐项相等
2. `testDeterminismZhCN` — 中文同 seed 六字段逐项相等
3. `testGoldenSampleEnSeed42` — 英文黄金样例逐字段断言
4. `testGoldenSampleZhSeed42` — 中文黄金样例逐字段断言
5. `testLegalityEn` — 100 条英文 email/phone/dateTime/uuid 合法
6. `testLegalityZhCN` — 100 条中文 email/phone/dateTime/uuid 合法
7. `testBoundarySeeds` — seed=0 与 max × 双 Locale 合法
8. `testConsecutiveCalls` — 连续 uuid 合法且互异；连续日期合法
9. `testDifferentSeedsDiffer` — 不同 seed 输出不同
10. `testLocaleFormatDifference` — 英文含空格、中文不含；localeTag 稳定
11. `testValidatorRejectsInvalid` — 非法邮箱（无 @/多个 @/空格/非测试域名）、非法电话、非法 UUID、非法日期（2-30/13 月/25 时）被拒
12. `testLeapYearRule` — 2024-02-29 合法，2023-02-29 非法
13. `testWordListVersion` — 词表版本与非空性

### `src/faker/scenario_test.cj`（4 例）
14. `testScenarioNormalAllValid` — Normal 数据集 10 条全合法
15. `testScenarioBoundaryAllValid` — Boundary 数据集 10 条全合法
16. `testScenarioInvalidDetected` — Invalid 数据集 6 条全被契约校验检出（email 字段）
17. `testScenarioTags` — 场景标签稳定

### `src/sqlstore/sql_demo_test.cj`（2 例）
18. `testSqlInsertAndReadBack` — 8 条插入、1 次唯一冲突、8 条读回一致
19. `testSqlZhCN` — 中文 Locale 下 5 条插入与读回闭环

## 现场自检（无需 cjpm test）

`./target/release/bin/main.exe verify` 打印：
- 确定性：同 seed+Locale+调用顺序结果一致（true）
- 合法性：200/200 条记录合法

`./target/release/bin/main.exe sql` 打印 SQL 集成的四项计数（插入/冲突/读回/表行数）。
