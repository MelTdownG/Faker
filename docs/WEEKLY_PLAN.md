# 1–16 周计划 → 交付物 → 证据 对照表

综合中期答辩 PPT（第 9–11 页，第 11–16 周）与项目答辩 PPT（第 12 页，第 6–16 周）的实施安排整理。两份 PPT 对第 11–16 周表述略有差异，本表取其并集，逐周映射到仓库中的真实产物。

| 周次 | PPT 计划要点 | 仓库交付物 | 验证证据 |
| --- | --- | --- | --- |
| 1–2 | 需求定位、技术调研：定位测试数据痛点，梳理 random/time/unittest/database.sql | `docs/ARCHITECTURE.md`、`README.md` 第 1 节 | 文档存在 |
| 3–4 | 方案设计：Faker 实例 / Locale / 生成器结构；V1 功能边界 | `docs/ARCHITECTURE.md`、`docs/RULES.md`、`src/faker/locale.cj` | 文档 + 源码 |
| 5 | 测试设计：确定性、合法性、边界值、SQL 验证项 | `docs/TEST_PLAN.md` | 文档存在 |
| 6–7 | SDK 最小可编译原型；验证 Random/DateTime/unittest；建立 cjpm 结构 | `cjpm.toml`（cjc 1.2.1）、`src/main.cj`、`logs/build.log` | `cjpm build success` |
| 7–8 | 英文 Locale 与六类基础 API | `src/faker/faker.cj`、`wordlist.cj` 英文词表 | `logs/demo.log`（en 六字段） |
| 9 | zh-CN 姓名/号码/地址词表与格式规则 | `src/faker/wordlist.cj` 中文词表、`faker.cj` 中文分支 | `logs/demo.log`（zh-CN 六字段） |
| 10 | 固定 seed、黄金样例与回归 | `faker_test.cj` 两个 golden 用例、`RULES.md` 可复现契约 | `cjpm test` 中 4 例确定性/黄金样例通过 |
| 11 | 合法性、边界值、异常输入单元测试 | `validator.cj`、`faker_test.cj`（合法性/边界/负例/闰年） | `logs/test.log` 13 例通过 |
| 12 | 场景数据集与字段契约校验 | `src/faker/scenario.cj`、`scenario_test.cj` | `cjpm test` 4 例场景测试通过 |
| 13 | SQL 参数绑定、写入与读回示例 | `src/sqlstore/memdriver.cj`、`sql_demo.cj`、`sql_demo_test.cj` | `logs/sql.log`、`cjpm test` 2 例集成通过 |
| 14 | 目标 SDK 版本 clean/build/test，整理脚本记录 | `scripts/verify.sh`、`scripts/verify.ps1`、`logs/build.log` | 一键脚本全绿 |
| 15 | README、API 文档、示例工程、词表来源与许可证 | `README.md`、`docs/API.md`、`docs/WORDLIST_SOURCES.md`、`docs/LICENSE-NOTES.md` | 文档齐全 |
| 16 | 全量回归、问题修复、答辩演练与最终提交 | `docs/VERIFICATION.md`、全部 `logs/`、`CHANGELOG.md` | 按验收指南逐项复现通过 |

## 说明

- 中期 PPT 第 9 页将第 11 周列为"SDK 原型"、第 12 周"核心 API"、第 13 周"中文 Locale"、第 14 周"测试回归"、第 15 周"SQL 集成"、第 16 周"最终交付"；答辩 PPT 第 12 页则将基础功能前移至第 6–9 周。本仓库把两类安排的工作**全部实现**，故上表按周映射时存在功能提前落地的情况（例如六类 API 在第 7–8 周即完成，SQL 在第 13 周完成）。
- 每周均保留可检查产物：代码（`src/`）、测试（`*_test.cj`）、输出证据（`logs/`）。
