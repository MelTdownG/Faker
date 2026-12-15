# 如何验证成果（现场验收指南）

本文给出**从干净环境到全部证据**的验证步骤。两条路线：① 命令逐条执行；② 一键脚本。二者等价。

---

## 0. 前置条件

在项目根目录 `Faker/` 下执行。确认工具链版本：

```bash
cjc --version     # Cangjie Compiler: 1.2.1 (cjnative)
cjpm --version    # Cangjie Project Manager: 1.2.1
```

---

## 路线 A：逐条命令验证（推荐，证据最清晰）

### 步骤 1 — 工程构建（验收维度：工程构建）

```bash
cjpm clean
cjpm build
```

✅ 期望：`cjpm build success`，无 `error`。
📄 证据文件：`logs/build.log`（已保存一次干净构建的完整输出）。

### 步骤 2 — 单元测试与回归（验收维度：测试与稳定性）

```bash
cjpm test
```

✅ 期望输出（摘要）：

```
Summary: TOTAL: 19
    PASSED: 19, SKIPPED: 0, ERROR: 0
    FAILED: 0
cjpm test success
```

覆盖内容（详见 `TEST_PLAN.md`）：
- 确定性：`testDeterminismEn` / `testDeterminismZhCN`
- 黄金样例：`testGoldenSampleEnSeed42` / `testGoldenSampleZhSeed42`
- 合法性：英文/中文各 100 条循环校验
- 边界：seed=0 与 `0xFFFFFFFFFFFFFFFF`、连续调用、闰年
- 负例：非法邮箱/电话/UUID/日期必须被拒绝
- 场景数据集：Normal / Boundary / Invalid
- SQL 集成：插入 + 唯一约束冲突 + 读回闭环

📄 证据文件：`logs/test.log`。

### 步骤 3 — 功能演示（验收维度：功能完成度）

```bash
cjpm run
# 或 ./target/release/bin/main.exe
```

✅ 期望：打印 en 与 zh-CN 两组六类字段的实际输出，例如：

```
--- Locale: en (英文) ---
name:     Robert Hernandez
email:    mary.smith@example.com
phone:    +1-390-745-5883
address:  9095 Main St, Georgetown
dateTime: 2024-06-21T17:57:53Z
uuid:     9429ec96-5427-470a-bcec-47105e1843d7
```

📄 证据文件：`logs/demo.log`。

### 步骤 4 — 复现与合法性自检（验收维度：复现 + 测试）

```bash
./target/release/bin/main.exe verify
```

✅ 期望：

```
== determinism check ==
same seed + locale + call order => identical: true
== legality check (200 records) ==
valid records: 200/200
```

说明：再次运行应得到完全相同的六类输出（相同 seed=42、Locale、调用顺序）。
📄 证据文件：`logs/verify.log`。

### 步骤 5 — 数据库集成（验收维度：技术实现）

```bash
./target/release/bin/main.exe sql
```

✅ 期望：

```
== SQL integration (std.database.sql + in-memory driver) ==
parameters bound and rows inserted: 8
unique-constraint conflicts detected: 1
read-back fields matched: 8
table row count: 8
```

该命令真实走通 `std.database.sql` 的 `DriverManager → Driver → Datasource → Connection → Statement.set<T>(参数绑定) → update(写入) → query(读回)` 调用链，并演示唯一约束冲突（重复插入第 1 条返回 0 行）。SQL 驱动为仓库内最小内存实现，Faker 核心库不依赖数据库。
📄 证据文件：`logs/sql.log`。

### 步骤 6 — 文档与工程规范（验收维度：文档）

核对以下文件存在且内容完整：

```bash
ls README.md CHANGELOG.md
ls docs/    # API.md ARCHITECTURE.md RULES.md TEST_PLAN.md WEEKLY_PLAN.md WORDLIST_SOURCES.md VERIFICATION.md LICENSE-NOTES.md
ls logs/    # build.log test.log demo.log verify.log sql.log
```

---

## 路线 B：一键脚本验证

Windows PowerShell（推荐）：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/verify.ps1
```

Git Bash / Linux / macOS：

```bash
bash scripts/verify.sh
```

脚本依次执行 `clean → build → test → demo → verify → sql`，任一环节失败即以非零码退出并打印失败阶段。全部通过时输出 `ALL CHECKS PASSED`。

---

## 常见问题（FAQ）

- **`cjpm test` 报 "imports root package ... not compiled as a lib"**：说明测试文件放在了导入可执行根包的子包里。本项目已把核心库拆成 `src/faker/` 子包、测试与被测代码同包，此问题已解决。
- **UUID 输出是一串十进制数字**：Cangjie 中 `String` 下标返回 `Rune`，`StringBuilder.append(Rune)` 输出十进制码点。本项目用 `Array<String>` 十六进制表规避（`faker.cj` 有注释）。
- **`isDateTimeValid` 对 `...-21T17:...` 判断为 false**：早期实现误把含 `T` 的第三段当两位日期检查，已修复并加入闰年用例。
- **警告噪声**：`cjpm.toml` 已设置 `-Woff unused -Woff deprecated -Woff parser`，用于屏蔽 std.database.sql 接口要求的过时签名与格式提示，不影响功能。

---

## 验收证据对照（PPT 评分维度 → 本报告位置）

| 评分维度 | 验证步骤 | 证据 |
| --- | --- | --- |
| 功能完成度（30%） | 步骤 3 | `logs/demo.log` |
| 测试与稳定性（25%） | 步骤 2、4 | `logs/test.log`、`logs/verify.log` |
| 技术实现（20%） | 步骤 5 | `logs/sql.log` |
| 文档与工程规范（15%） | 步骤 6 | `README.md`、`docs/` |
| 创新与答辩（10%） | 步骤 2 + `scenario.cj` | `TEST_PLAN.md`、`docs/API.md` |
