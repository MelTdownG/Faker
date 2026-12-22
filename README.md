# 仓颉 Faker — 测试数据生成器

第32组《仓颉语言程序设计》课程项目。该项目旨在帮助程序员进行单元测试、接口测试以及与数据库集成测试，不仅可以提供生成测试数据所需的所有信息，同时还可以根据已生成的测试数据来重建原始数据或检验原始数据是否符合测试数据的特性。

> 项目状态：1–16 周计划已全部落地。核心库、双 Locale、六类 API、黄金样例、单元/边界/回归测试、场景数据集、字段契约校验、SQL 集成示例与文档均已在仓库中，并提供可现场复现的运行证据（见 `logs/`）。

---

## 1. 项目目标

测试代码要尽可能接近真实场景，测试数据则必须便于控制。本项目基于仓颉标准库，额外提供了语义化的生成接口，专门用来解决这些问题：

- 手写示例冗余，管理成本高；
- 由于一些无法重现输入失败的问题，在测试中出现了无法重现输入失败的问题；
- 仅仅依靠正则表达式，是不能解决包含时间合理性、编码规范等的概念内容的；
- 邮箱重复、字段超出限制，这些都可能触发数据库唯一索引（UNIQUE INDEX）和/或 NOT NULL 约束。

在 V1 的覆盖面上，有 en 和 zh-CN 两个 Locale、每个 Locale 有六种字段类型（type）、还有固定的种子。

## 2. 功能清单（六类 API）

| API | 说明 | 合法性契约 |
| --- | --- | --- |
| `name()` | 英文名 = 名 + 姓；中文名 = 姓 + 名 | 词表固定顺序，中文避免异常组合 |
| `email()` | 测试域名：en 为 `example.com` / `test.org` / `demo.net` / `example.net`；zh-CN 为 `example.com` / `test.org` / `demo.net` / `example.cn` | 单个 `@`、ASCII 本地部分、域名在白名单；不承诺唯一 |
| `phone()` | en `+1-NNN-NNN-NNNN`；zh-CN `+86-1NN-NNNN-NNNN` | 分段长度与号段规则；合成号码，不承诺可拨通 |
| `address()` | 街道 / 城市 / 门牌号组合 | 词表组合，不映射真实住址 |
| `dateTime()` | ISO 8601 UTC，如 `2024-06-21T17:57:53Z` | 年份 [2000,2029]，闰年规则，月/日/时分秒合法 |
| `uuid()` | UUID v4 | `8-4-4-4-12` 小写十六进制，版本位=4，变体位 ∈ {8,9,a,b} |

## 3. 目录结构

```
Faker/
├── cjpm.toml                  # 工程配置（cjc 1.2.1，compile-option 关闭告警噪声）
├── README.md                  # 本文件
├── CHANGELOG.md               # 1-16 周交付时间线
├── docs/
│   ├── API.md                 # API 文档与调用示例
│   ├── ARCHITECTURE.md        # 设计：随机源/Locale/生成器/数据库解耦
│   ├── RULES.md               # 生成规则与字段契约
│   ├── TEST_PLAN.md           # 测试方案与用例清单
│   ├── WEEKLY_PLAN.md         # 1-16 周计划 → 交付物 → 证据 对照表
│   ├── WORDLIST_SOURCES.md    # 词表来源与授权说明
│   ├── VERIFICATION.md        # 如何验收 / 如何验证成果（重点）
│   └── LICENSE-NOTES.md       # 许可证说明
├── src/
│   ├── main.cj                # CLI：demo / verify / sql
│   ├── faker/                 # 核心库（package cangjie_faker.faker）
│   │   ├── locale.cj          # Locale 枚举与标识
│   │   ├── wordlist.cj        # 固定顺序词表（en / zh-CN）
│   │   ├── validator.cj       # 字段合法性校验器
│   │   ├── faker.cj           # Faker 主类与六类生成器
│   │   ├── scenario.cj        # 场景数据集 + 字段契约校验（创新点 2/3）
│   │   ├── *_test.cj          # 同包单元测试（17 例）
│   ├── sqlstore/              # SQL 集成示例（package cangjie_faker.sqlstore）
│   │   ├── memdriver.cj       # 基于 std.database.sql 接口的内存驱动
│   │   ├── sql_demo.cj        # 参数绑定 / 插入 / 读回示例
│   │   └── sql_demo_test.cj   # 集成测试（2 例）
├── scripts/
│   ├── verify.sh              # 一键验证脚本（clean+build+test+run）
│   └── verify.ps1             # Windows PowerShell 版一键验证
└── logs/                      # 运行证据（构建/测试/demo/verify/sql）
    ├── build.log
    ├── test.log
    ├── demo.log
    ├── verify.log
    └── sql.log
```

## 4. 快速开始

### 4.1 环境

- 仓颉编译器 / cjpm：`1.2.1 (cjnative)`（本项目锁定版本）
- 校验：`cjc --version`、`cjpm --version`

### 4.2 构建与运行

```bash
cd Faker
cjpm clean
cjpm build
cjpm run                      # 或 ./target/release/bin/main.exe
cjpm test
```

以下列出 CLI 的各个子命令：

```bash
./target/release/bin/main.exe            # demo：双 Locale 六类字段实际输出
./target/release/bin/main.exe verify     # 自检：确定性 + 200 条合法性
./target/release/bin/main.exe sql        # SQL 集成：参数绑定/插入/冲突/读回
```

### 4.3 作为库调用

```cangjie
import cangjie_faker.faker.*

main() {
    let faker = Faker.withSeed(42u64, Locale.En)
    println(faker.name())      // Robert Hernandez
    println(faker.email())     // mary.smith@example.com
    println(faker.dateTime())  // 2024-06-21T17:57:53Z

    let zh = Faker.withSeed(42u64, Locale.ZhCN)
    println(zh.name())         // 陈丽
}
```

## 5. 可复现性契约

同一个 Seed、同一个 Locale、相同的调用顺序，都会产生一样的输出。每个 Faker 实例独享一条随机序列（`std.random.Random`），所有接口共用该随机源，避免各接口各自管理随机源导致序列不稳定。黄金样例固化在单元测试中（`testGoldenSampleEnSeed42` / `testGoldenSampleZhSeed42`），词表或算法变更会使测试失败并触发审阅。

## 6. 测试与证据

- `cjpm test`：19 例全部通过（17 单元 + 2 集成），覆盖确定性、合法性、边界（seed=0 与 UInt64 最大值）、黄金样例、闰年、非法输入负例、场景数据集、SQL 闭环。
- `main.exe verify`：200/200 条记录合法。
- `main.exe sql`：8 条插入、1 次唯一约束冲突检出、8 条读回一致。
- 完整日志见 `logs/`，验收步骤见 [`docs/VERIFICATION.md`](docs/VERIFICATION.md)。

## 7. 许可与数据来源

词表为公开常见姓名 / 地名样例，仅用于合成测试数据，不映射真实个人；项目代码与词表说明见 `docs/LICENSE-NOTES.md` 与 `docs/WORDLIST_SOURCES.md`。竞品数据来源于项目答辩 PPT 第 6 页。
