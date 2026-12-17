package cangjie_faker.sqlstore

import std.database.sql.*
import std.collection.*
import cangjie_faker.faker.*

// ============================================================================
// SQL 集成示例（第 13/15 周交付）
// ----------------------------------------------------------------------------
// 完整走通 std.database.sql 调用链：
//   DriverManager.register -> getDriver -> open -> connect
//   -> prepareStatement -> set<T> 参数绑定 -> update 写入 -> query 读回
// 示例数据由 Faker 生成；核心 Faker 库不依赖任何数据库代码。
// ============================================================================

/// SQL 集成演示结果，供 CLI 打印与测试断言。
public struct SqlDemoResult {
    public let inserted: Int64
    public let conflicted: Int64
    public let readBackMatches: Int64
    public let totalRecords: Int64

    public init(inserted: Int64, conflicted: Int64, readBackMatches: Int64, totalRecords: Int64) {
        this.inserted = inserted
        this.conflicted = conflicted
        this.readBackMatches = readBackMatches
        this.totalRecords = totalRecords
    }
}

/// 执行一次 SQL 集成演示。
/// 1) 注册内存驱动；2) 生成 N 条 Faker 记录；3) 参数绑定插入；
/// 4) 故意重复插入一条以演示唯一约束冲突；5) 按 key 读回并核对字段。
public func runSqlIntegration(count: Int64, locale: Locale): SqlDemoResult {
    let table = MemTable()
    DriverManager.deregister("faker-mem") // 允许重复调用（测试友好）
    DriverManager.register("faker-mem", MemDriver(table))

    let driverOpt = DriverManager.getDriver("faker-mem")
    var inserted: Int64 = 0
    var conflicted: Int64 = 0
    var matches: Int64 = 0

    match (driverOpt) {
        case Some(driver) =>
            let ds = driver.open("mem://faker-demo", [])
            let conn = ds.connect()

            // 生成记录（用 uuid 作为唯一键，email 作为 payload 示例字段）
            let f = Faker.withSeed(42u64, locale)
            let keys = ArrayList<String>()
            let emails = ArrayList<String>()
            for (i in 0..count) {
                keys.add(f.uuid())
                emails.add(f.email())
            }

            // 参数绑定 + 批量插入
            let insertSql = "INSERT INTO users (id, email) VALUES (?, ?)"
            for (i in 0..count) {
                let st = conn.prepareStatement(insertSql)
                st.set<String>(0, keys[Int64(i)])
                st.set<String>(1, emails[Int64(i)])
                let res = st.update()
                inserted += res.rowCount
                st.close()
            }

            // 唯一约束冲突：重复插入第一条记录
            let dup = conn.prepareStatement(insertSql)
            dup.set<String>(0, keys[0])
            dup.set<String>(1, emails[0])
            let dupRes = dup.update()
            if (dupRes.rowCount == 0) { conflicted += 1 }
            dup.close()

            // 读回核对
            let querySql = "SELECT id, email FROM users WHERE id = ?"
            for (i in 0..count) {
                let st = conn.prepareStatement(querySql)
                st.set<String>(0, keys[Int64(i)])
                let qr = st.query()
                if (qr.next()) {
                    let id = qr.get<String>(0)
                    let email = qr.get<String>(1)
                    if (id == keys[Int64(i)] && email == emails[Int64(i)]) { matches += 1 }
                }
                qr.close()
                st.close()
            }
            conn.close()
            ds.close()
        case None =>
            inserted = -1
    }
    return SqlDemoResult(inserted, conflicted, matches, table.size())
}

/// 打印 SQL 集成演示的分步证据（供 CLI 展示）。
public func printSqlEvidence(result: SqlDemoResult): Unit {
    println("== SQL integration (std.database.sql + in-memory driver) ==")
    println("parameters bound and rows inserted: ${result.inserted}")
    println("unique-constraint conflicts detected: ${result.conflicted}")
    println("read-back fields matched: ${result.readBackMatches}")
    println("table row count: ${result.totalRecords}")
}
