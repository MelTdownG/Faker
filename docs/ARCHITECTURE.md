# 架构设计

## 总体分层

```
业务调用
   │
   ▼
Faker 实例  ── seed + Locale + 随机源（统一消费随机序列）
   │
   ▼
生成器模块  ── name / email / phone / address / dateTime / uuid
   │
   ▼
Locale 资源 ── 固定顺序词表 + 格式策略（en / zh-CN）
   │
   ▼
标准库适配 ── std.random.Random / std.time / std.convert
```

数据库驱动只出现在 `src/sqlstore/`（示例 / 集成测试层）。核心库 `src/faker/` 不 import 任何 `std.database.*`，因此可独立用于单元测试、HTTP 请求构造与序列化等场景。

## 关键设计决策

1. **统一随机源**：早期方案若让各接口各自持有 Random，调用序列会不稳定。现在由 Faker 实例统一持有并消费随机序列，配合黄金样例锁定行为。
2. **库与测试同包**：cjpm 不允许测试子包导入可执行根包。工程拆为：
   - `src/main.cj`：可执行入口（package `cangjie_faker`）；
   - `src/faker/`、`src/sqlstore/`：库子包；测试文件与被测代码放在同一包内，`cjpm test` 可正常发现与执行。
3. **手写校验而非正则**：`validator.cj` 用逐字符解析实现合法性判断，规避跨 SDK 版本正则 API 差异，规则透明可审计。
4. **Cangjie 字符串 Rune 陷阱**：`String` 下标返回 `Rune`，`StringBuilder.append(Rune)` 输出十进制码点；UUID 十六进制输出改用 `Array<String>` 规避。
5. **内存 SQL 驱动**：为满足"驱动 spike → SQL 样例"且不强依赖第三方驱动，实现符合 `std.database.sql` 接口的最小内存驱动，完整演示参数绑定、写入、唯一约束冲突与读回。

## 包结构

| 包 | 职责 | 依赖 |
| --- | --- | --- |
| `cangjie_faker` | CLI 演示入口 | faker, sqlstore |
| `cangjie_faker.faker` | 核心生成库 + 校验 + 场景数据集 | std.random / std.time / std.convert / std.collection |
| `cangjie_faker.sqlstore` | 内存驱动 + SQL 集成示例 | std.database.sql, std.collection, faker |

## 版本说明

- 锁定编译器：`1.2.1 (cjnative)`。
- 官方调研资料覆盖 1.0.0–1.1.0（见答辩 PPT 第 16 页）；本项目以课程环境 1.2.1 实际编译与运行为准（见 `cjpm.toml` 与 `logs/build.log`）。
