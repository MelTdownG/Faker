# 变更记录（1–16 周交付时间线）

本文件记录从选题到最终交付的里程碑；逐周产物与证据映射见 `docs/WEEKLY_PLAN.md`。

## v1.0.0 — 最终交付（第 16 周）

- 全量回归：19/19 测试通过；clean/build/test/demo/verify/sql 全部可复现。
- 交付 `docs/VERIFICATION.md` 验收指南与 `scripts/verify.sh` / `scripts/verify.ps1` 一键脚本。
- 归档构建、测试与运行日志到 `logs/`。

## 第 13–15 周 — SQL 集成与文档

- 新增 `src/sqlstore/`：基于 `std.database.sql` 接口的内存驱动，演示 DriverManager 注册、参数绑定、批量插入、唯一约束冲突与读回核对。
- 集成测试 2 例（en / zh-CN）。
- 完成 README、API 文档、架构设计、规则、测试计划、词表来源与许可证说明。

## 第 12 周 — 场景数据集与字段契约校验

- 新增 `scenario.cj`：`Normal` / `Boundary` / `Invalid` 场景数据集批量生成。
- 新增 `validateRecord` / `countInvalid`：必填、长度、格式、日期范围契约校验。
- 场景测试 4 例；Invalid 场景故意注入非法 email，验证校验器检出能力。

## 第 10–11 周 — 确定性、黄金样例与测试体系

- 修正工程结构：核心库拆为 `src/faker/` 库子包，测试与被测代码同包，解决 test 不能导入可执行根包的问题。
- 新增 13 例单元测试：确定性、黄金样例、双 Locale 各 100 条合法性、边界 seed（0 / UInt64.max）、连续调用、闰年、非法输入负例、词表版本。
- 修复 UUID 输出错误（String 下标返回 Rune 导致输出十进制码点）与日期校验错误（含 T 的第三段被当作两位日期检查）。

## 第 6–9 周 — 核心功能实现

- 建立 cjpm 工程（cjc 1.2.1），`cjpm build` 通过。
- 实现 Faker 主类：统一随机源、seed/Locale 管理。
- 实现六类生成器：name / email / phone / address / dateTime / uuid。
- 实现 en / zh-CN 固定顺序词表与格式策略。

## 第 1–5 周 — 需求、调研与设计

- 需求定位：明确测试数据准备痛点与 V1 功能边界（双 Locale、六类字段、固定 seed）。
- 技术调研：std.random / std.time / std.unittest / std.database.sql / cjpm。
- 方案与测试设计：Faker/生成器/Locale 分层、可复现契约、测试清单。
