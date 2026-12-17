package cangjie_faker.faker

import std.unittest.*
import std.unittest.testmacro.*

/// Normal 场景：数据集全部记录满足字段契约。
@Test
func testScenarioNormalAllValid() {
    for (loc in [Locale.En, Locale.ZhCN]) {
        let data = generateDataset(loc, Normal, 10)
        @Expect(data.size, 10)
        @Expect(countInvalid(data, loc), 0)
    }
}

/// Boundary 场景：seed=0 / UInt64.max 交替，记录仍满足契约。
@Test
func testScenarioBoundaryAllValid() {
    for (loc in [Locale.En, Locale.ZhCN]) {
        let data = generateDataset(loc, Boundary, 10)
        @Expect(data.size, 10)
        @Expect(countInvalid(data, loc), 0)
    }
}

/// Invalid 场景：每条记录注入非法 email，契约校验必须全部检出。
@Test
func testScenarioInvalidDetected() {
    for (loc in [Locale.En, Locale.ZhCN]) {
        let data = generateDataset(loc, Invalid, 6)
        @Expect(countInvalid(data, loc), 6)
        let violations = validateRecord(data[0], loc)
        var hasEmail = false
        for (v in violations) {
            if (v.field == "email") { hasEmail = true }
        }
        @Expect(hasEmail, true)
    }
}

/// 场景标签稳定。
@Test
func testScenarioTags() {
    @Expect(scenarioTag(Normal), "Normal")
    @Expect(scenarioTag(Boundary), "Boundary")
    @Expect(scenarioTag(Invalid), "Invalid")
}
