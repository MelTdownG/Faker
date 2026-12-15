package cangjie_faker.sqlstore

import std.database.sql.*
import std.collection.*

// ============================================================================
// 内存 SQL 驱动（driver spike 产物）
// ----------------------------------------------------------------------------
// 目标：在不引入第三方数据库依赖的前提下，真实走通 std.database.sql 的
//       Driver -> Datasource -> Connection -> Statement -> UpdateResult/QueryResult
//       调用链，演示参数绑定（? 占位符 + set<T>）、写入行数与读回字段。
// 说明：这是教学用最小驱动，仅支持本示例约定的 INSERT / SELECT 语义；
//       生产环境应替换为真实数据库驱动，核心 Faker 模块对此无依赖。
// ============================================================================

/// 结果集列信息。
public class MemColumnInfo <: ColumnInfo {
    private let columnName: String
    public init(name: String) { this.columnName = name }
    public prop name: String { get() { columnName } }
    public prop typeName: String { get() { "String" } }
    public prop length: Int64 { get() { 256 } }
    public prop scale: Int64 { get() { 0 } }
    public prop nullable: Bool { get() { false } }
    public prop displaySize: Int64 { get() { 256 } }
}

/// 写入结果：影响行数与最后插入 ID。
public class MemUpdateResult <: UpdateResult {
    private let affected: Int64
    private let lastId: Int64
    public init(rows: Int64, lastId: Int64) {
        this.affected = rows
        this.lastId = lastId
    }
    public prop rowCount: Int64 { get() { affected } }
    public prop lastInsertId: Int64 { get() { lastId } }
}

/// 查询结果集：以字符串矩阵保存行数据，支持 next() / get<T>()。
public class MemQueryResult <: QueryResult {
    private let columnNames: Array<String>
    private let rows: Array<Array<String>>
    private var cursor: Int64 = -1

    public init(columns: Array<String>, rows: Array<Array<String>>) {
        this.columnNames = columns
        this.rows = rows
    }

    public prop columnInfos: Array<ColumnInfo> {
        get() {
            let infos = ArrayList<ColumnInfo>()
            for (name in columnNames) { infos.add(MemColumnInfo(name)) }
            return infos.toArray()
        }
    }

    public func next(): Bool {
        cursor += 1
        return cursor < rows.size
    }

    @Deprecated
    public func next(values: Array<SqlDbType>): Bool {
        return next()
    }

    public func get<T>(index: Int64): T {
        let value: Any = rows[Int64(cursor)][Int64(index)]
        match (value as T) {
            case Some(v) => return v
            case None => throw SqlException("column type mismatch")
        }
    }

    public func getOrNull<T>(index: Int64): ?T {
        return Some(get<T>(index))
    }

    public func close(): Unit {}
    public func isClosed(): Bool { return false }
}

/// 内存表：最小化的 key-value 存储，带 email 唯一约束模拟。
public class MemTable {
    private let names = ArrayList<String>()
    private let values = ArrayList<String>()

    public func size(): Int64 { return values.size }

    public func containsKey(key: String): Bool {
        for (n in names) { if (n == key) { return true } }
        return false
    }

    /// 返回 true 表示插入成功；重复 key 视为违反唯一约束。
    public func insert(key: String, value: String): Bool {
        if (containsKey(key)) { return false }
        names.add(key)
        values.add(value)
        return true
    }

    public func get(key: String): ?String {
        for (i in 0..names.size) {
            if (names[Int64(i)] == key) { return Some(values[Int64(i)]) }
        }
        return None
    }

    public func allKeys(): Array<String> { return names.toArray() }
    public func allValues(): Array<String> { return values.toArray() }
}

/// PreparedStatement 实现：支持 set<T> 参数绑定与 update()/query()。
public class MemStatement <: Statement {
    private let table: MemTable
    private let sql: String
    private let params = ArrayList<String>()
    private var lastRowCount: Int64 = 0

    public init(table: MemTable, sql: String) {
        this.table = table
        this.sql = sql
    }

    public prop parameterColumnInfos: Array<ColumnInfo> {
        get() {
            let infos = ArrayList<ColumnInfo>()
            infos.add(MemColumnInfo("param"))
            return infos.toArray()
        }
    }

    public func setOption(key: String, value: String): Unit {}

    public func set<T>(index: Int64, value: T): Unit {
        let v: Any = value
        var text = ""
        match (v as String) {
            case Some(s) => text = s
            case None => text = "<non-string>"
        }
        while (params.size <= Int64(index)) { params.add("") }
        params[Int64(index)] = text
    }

    public func setNull(index: Int64): Unit {
        set<String>(index, "")
    }

    /// INSERT：params[0] 作为唯一键，params[1] 作为值。
    public func update(): UpdateResult {
        if (params.size < 2) { return MemUpdateResult(0, 0) }
        let ok = table.insert(params[0], params[1])
        lastRowCount = if (ok) { 1 } else { 0 }
        return MemUpdateResult(lastRowCount, Int64(table.size()))
    }

    /// 将单行 (key, value) 加入结果行集合（match 表达式需要用函数承载副作用）。
    private func appendIfFound(key: String, rows: ArrayList<Array<String>>): Unit {
        match (table.get(key)) {
            case Some(v) =>
                let row: Array<String> = [key, v]
                rows.add(row)
            case None => ()
        }
    }

    /// SELECT：按 key 精确读回；无 WHERE 参数时返回全部行。
    public func query(): QueryResult {
        let columns: Array<String> = ["id", "payload"]
        let rows = ArrayList<Array<String>>()
        if (params.size > 0 && params[0].size > 0) {
            appendIfFound(params[0], rows)
        } else {
            let keys = table.allKeys()
            let vals = table.allValues()
            for (i in 0..keys.size) {
                let row: Array<String> = [keys[Int64(i)], vals[Int64(i)]]
                rows.add(row)
            }
        }
        return MemQueryResult(columns, rows.toArray())
    }

    @Deprecated
    public func update(params: Array<SqlDbType>): UpdateResult { return update() }

    @Deprecated
    public func query(params: Array<SqlDbType>): QueryResult { return query() }

    public func close(): Unit {}
    public func isClosed(): Bool { return false }
}

/// Connection 实现。
public class MemConnection <: Connection {
    private let table: MemTable
    public init(table: MemTable) { this.table = table }

    public prop state: ConnectionState { get() { ConnectionState.Connected } }

    public func getMetaData(): Map<String, String> {
        let meta = HashMap<String, String>()
        meta.add("driver", "cangjie-faker-memdriver")
        meta.add("version", "1.0")
        return meta
    }

    public func prepareStatement(sql: String): Statement {
        return MemStatement(table, sql)
    }

    public func createTransaction(): Transaction {
        throw SqlException("transactions not supported by memdriver")
    }

    public func close(): Unit {}
    public func isClosed(): Bool { return false }
}

/// Datasource 实现。
public class MemDatasource <: Datasource {
    private let table: MemTable
    public init(table: MemTable) { this.table = table }

    public func setOption(key: String, value: String): Unit {}
    public func connect(): Connection { return MemConnection(table) }
    public func close(): Unit {}
    public func isClosed(): Bool { return false }
}

/// Driver 实现，可通过 DriverManager 注册。
public class MemDriver <: Driver {
    private let table: MemTable
    public init(table: MemTable) { this.table = table }

    public prop name: String { get() { "faker-mem" } }
    public prop version: String { get() { "1.0" } }
    public prop preferredPooling: Bool { get() { false } }

    public func open(connectionString: String, opts: Array<(String, String)>): Datasource {
        return MemDatasource(table)
    }
}
