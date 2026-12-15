# API 文档

包：`cangjie_faker.faker`（核心库，无数据库依赖）
包：`cangjie_faker.sqlstore`（SQL 集成示例，依赖 std.database.sql）

## 1. Faker 主类

```cangjie
public class Faker {
    public init(seed: UInt64, locale: Locale)
    public static func withSeed(seed: UInt64, locale: Locale): Faker
    public func getLocale(): Locale
    public func name(): String
    public func email(): String
    public func phone(): String
    public func address(): String
    public func dateTime(): String
    public func uuid(): String
}
```

- `init(seed, locale)` / `withSeed(seed, locale)`：创建实例，内部持有一条 `std.random.Random(seed)` 随机序列。
- 六类生成接口见 `RULES.md`。**调用顺序会影响随机序列**，因此复现必须保证 seed + Locale + 调用顺序一致。
- 所有返回值为 `String`；中文 Locale 的邮箱本地部分使用拼音词表，保证 ASCII 合法。

示例：

```cangjie
import cangjie_faker.faker.*

let f = Faker.withSeed(42u64, Locale.En)
let name = f.name()      // Robert Hernandez
let mail = f.email()     // mary.smith@example.com
```

## 2. Locale 与工具函数

```cangjie
public enum Locale { | En | ZhCN }
public func localeTag(locale: Locale): String    // "en" / "zh-CN"
public func localeLabel(locale: Locale): String  // "英文" / "简体中文"
```

## 3. 校验器（字段契约）

```cangjie
public func isEmailValid(value: String, locale: Locale): Bool
public func isPhoneValid(value: String, locale: Locale): Bool
public func isUuidV4Valid(value: String): Bool
public func isDateTimeValid(value: String): Bool
public func daysInMonth(year: Int64, month: Int64): Int64
public func pad2(value: Int64): String
public func pad4(value: Int64): String
```

## 4. 场景数据集与字段契约校验（创新点）

```cangjie
public enum Scenario { | Normal | Boundary | Invalid }
public func scenarioTag(s: Scenario): String

public struct PersonRecord {
    public let name: String
    public let email: String
    public let phone: String
    public let address: String
    public let dateTime: String
    public let uuid: String
    public init(name: String, email: String, phone: String,
                address: String, dateTime: String, uuid: String)
}

public func generateRecord(locale: Locale, scenario: Scenario, serial: Int64): PersonRecord
public func generateDataset(locale: Locale, scenario: Scenario, count: Int64): Array<PersonRecord>

public struct FieldViolation {
    public let field: String
    public let reason: String    // required / maxLength=.. / format / range / v4
    public init(field: String, reason: String)
}

public func validateRecord(record: PersonRecord, locale: Locale): Array<FieldViolation>
public func countInvalid(records: Array<PersonRecord>, locale: Locale): Int64
```

- `Normal`：合法数据；`Boundary`：seed=0 / UInt64.max 交替；`Invalid`：故意注入非法 email。
- `validateRecord` 按 必填 / 长度上限 / 格式 / 日期范围 输出违规列表；空列表表示全部合规。

## 5. 词表

```cangjie
public class WordList {
    public static let enFirstNames: Array<String>
    public static let enLastNames: Array<String>
    public static let enCities: Array<String>
    public static let enStreets: Array<String>
    public static let enDomains: Array<String>
    public static let zhLastNames: Array<String>
    public static let zhFirstNames: Array<String>
    public static let zhProvinces: Array<String>
    public static let zhCities: Array<String>
    public static let zhStreets: Array<String>
    public static let zhDomains: Array<String>
    public static let zhEmailTokens: Array<String>
    public static let version: String   // "wordlist-v1"
}
```

词表顺序固定；任何重排都会改变黄金样例并使测试失败。

## 6. SQL 集成示例

```cangjie
public struct SqlDemoResult {
    public let inserted: Int64
    public let conflicted: Int64
    public let readBackMatches: Int64
    public let totalRecords: Int64
}

public func runSqlIntegration(count: Int64, locale: Locale): SqlDemoResult
public func printSqlEvidence(result: SqlDemoResult): Unit
```

`memdriver.cj` 提供实现 `std.database.sql` 接口（`Driver` / `Datasource` / `Connection` / `Statement` / `QueryResult` / `UpdateResult` / `ColumnInfo`）的最小内存驱动，仅用于演示。生产环境应替换为真实数据库驱动；核心 Faker 库无需改动。
