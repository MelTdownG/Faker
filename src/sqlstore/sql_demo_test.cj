package cangjie_faker.sqlstore

import std.unittest.*
import std.unittest.testmacro.*
import cangjie_faker.faker.*

/// SQL 集成：参数绑定 -> 插入 -> 读回应闭环。
@Test
func testSqlInsertAndReadBack() {
    let result = runSqlIntegration(8, Locale.En)
    @Expect(result.inserted, 8)
    @Expect(result.conflicted, 1)
    @Expect(result.readBackMatches, 8)
    @Expect(result.totalRecords, 8)
}

/// SQL 集成在中文 Locale 下同样成立。
@Test
func testSqlZhCN() {
    let result = runSqlIntegration(5, Locale.ZhCN)
    @Expect(result.inserted, 5)
    @Expect(result.readBackMatches, 5)
    @Expect(result.totalRecords, 5)
}
