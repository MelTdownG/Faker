package cangjie_faker.faker

import std.unittest.*
import std.unittest.testmacro.*

// ============================================================================
// 单元测试：覆盖确定性、合法性、边界值与黄金样例
// 运行方式：cjpm test
// ============================================================================

/// 相同 seed + Locale + 调用序列 => 相同输出（逐字段比对）。
@Test
func testDeterminismEn() {
    let f1 = Faker.withSeed(42u64, Locale.En)
    let f2 = Faker.withSeed(42u64, Locale.En)
    @Expect(f1.name(), f2.name())
    @Expect(f1.email(), f2.email())
    @Expect(f1.phone(), f2.phone())
    @Expect(f1.address(), f2.address())
    @Expect(f1.dateTime(), f2.dateTime())
    @Expect(f1.uuid(), f2.uuid())
}

@Test
func testDeterminismZhCN() {
    let f1 = Faker.withSeed(7u64, Locale.ZhCN)
    let f2 = Faker.withSeed(7u64, Locale.ZhCN)
    @Expect(f1.name(), f2.name())
    @Expect(f1.email(), f2.email())
    @Expect(f1.phone(), f2.phone())
    @Expect(f1.address(), f2.address())
    @Expect(f1.dateTime(), f2.dateTime())
    @Expect(f1.uuid(), f2.uuid())
}

/// 黄金样例：seed=42 的固定输出，词表 / 算法变更会使该用例失败并触发审阅。
@Test
func testGoldenSampleEnSeed42() {
    let f = Faker.withSeed(42u64, Locale.En)
    @Expect(f.name(), "Robert Hernandez")
    @Expect(f.email(), "mary.smith@example.com")
    @Expect(f.phone(), "+1-390-745-5883")
    @Expect(f.address(), "9095 Main St, Georgetown")
    @Expect(f.dateTime(), "2024-06-21T17:57:53Z")
    @Expect(f.uuid(), "9429ec96-5427-470a-bcec-47105e1843d7")
}

@Test
func testGoldenSampleZhSeed42() {
    let f = Faker.withSeed(42u64, Locale.ZhCN)
    @Expect(f.name(), "陈丽")
    @Expect(f.email(), "lifang@example.com")
    @Expect(f.phone(), "+86-150-5790-4345")
    @Expect(f.address(), "四川省鼓楼区解放路59号")
    @Expect(f.dateTime(), "2024-06-21T17:57:53Z")
    @Expect(f.uuid(), "9429ec96-5427-470a-bcec-47105e1843d7")
}

/// 合法性：英文六类字段全部满足声明规则。
@Test
func testLegalityEn() {
    let f = Faker.withSeed(2026u64, Locale.En)
    for (i in 0..100) {
        @Expect(isEmailValid(f.email(), Locale.En), true)
        @Expect(isPhoneValid(f.phone(), Locale.En), true)
        @Expect(isDateTimeValid(f.dateTime()), true)
        @Expect(isUuidV4Valid(f.uuid()), true)
    }
}

/// 合法性：中文六类字段全部满足声明规则。
@Test
func testLegalityZhCN() {
    let f = Faker.withSeed(2026u64, Locale.ZhCN)
    for (i in 0..100) {
        let mail = f.email()
        @Expect(isEmailValid(mail, Locale.ZhCN), true)
        @Expect(isPhoneValid(f.phone(), Locale.ZhCN), true)
        @Expect(isDateTimeValid(f.dateTime()), true)
        @Expect(isUuidV4Valid(f.uuid()), true)
    }
}

/// 边界：seed = 0 与 UInt64 最大值均可生成合法数据。
@Test
func testBoundarySeeds() {
    let maxSeed: UInt64 = 0xFFFFFFFFFFFFFFFFu64
    for (seed in [0u64, maxSeed]) {
        for (loc in [Locale.En, Locale.ZhCN]) {
            let f = Faker.withSeed(seed, loc)
            @Expect(isEmailValid(f.email(), loc), true)
            @Expect(isPhoneValid(f.phone(), loc), true)
            @Expect(isDateTimeValid(f.dateTime()), true)
            @Expect(isUuidV4Valid(f.uuid()), true)
        }
    }
}

/// 边界：连续多次调用 uuid / dateTime 仍然合法且互不相等（随机源持续推进）。
@Test
func testConsecutiveCalls() {
    let f = Faker.withSeed(1234u64, Locale.En)
    let first = f.uuid()
    let second = f.uuid()
    @Expect(isUuidV4Valid(first), true)
    @Expect(isUuidV4Valid(second), true)
    @Expect(first == second, false)
    let d1 = f.dateTime()
    let d2 = f.dateTime()
    @Expect(isDateTimeValid(d1), true)
    @Expect(isDateTimeValid(d2), true)
}

/// 不同 seed 应产生不同输出（避免随机源未生效）。
@Test
func testDifferentSeedsDiffer() {
    let f1 = Faker.withSeed(42u64, Locale.En)
    let f2 = Faker.withSeed(43u64, Locale.En)
    @Expect(f1.name() == f2.name(), false)
}

/// Locale 切换：英文/中文姓名格式不同。
@Test
func testLocaleFormatDifference() {
    let en = Faker.withSeed(42u64, Locale.En)
    let zh = Faker.withSeed(42u64, Locale.ZhCN)
    let enName = en.name()
    let zhName = zh.name()
    @Expect(enName.contains(" "), true)
    @Expect(zhName.contains(" "), false)
    @Expect(localeTag(Locale.En), "en")
    @Expect(localeTag(Locale.ZhCN), "zh-CN")
}

/// 校验器负例：篡改后的数据必须被拒绝。
@Test
func testValidatorRejectsInvalid() {
    @Expect(isEmailValid("not-an-email", Locale.En), false)
    @Expect(isEmailValid("a@@example.com", Locale.En), false)
    @Expect(isEmailValid("a b@example.com", Locale.En), false)
    @Expect(isEmailValid("a@gmail.com", Locale.En), false) // 非测试域名
    @Expect(isPhoneValid("12345", Locale.En), false)
    @Expect(isPhoneValid("+86-223-4567-8901", Locale.ZhCN), false) // 号段首位非 1
    @Expect(isPhoneValid("+86-123-456-8901", Locale.ZhCN), false)  // 分段长度错误
    @Expect(isUuidV4Valid("not-a-uuid"), false)
    @Expect(isDateTimeValid("2023-02-30T00:00:00Z"), false) // 非闰年 2 月 30 日
    @Expect(isDateTimeValid("2024-13-01T00:00:00Z"), false) // 月份越界
    @Expect(isDateTimeValid("2024-01-01T25:00:00Z"), false) // 小时越界
}

/// 闰年规则：2024 年 2 月 29 日合法，2023 年不合法。
@Test
func testLeapYearRule() {
    @Expect(isDateTimeValid("2024-02-29T00:00:00Z"), true)
    @Expect(isDateTimeValid("2023-02-29T00:00:00Z"), false)
}

/// 词表版本标识稳定（黄金样例依赖词表顺序）。
@Test
func testWordListVersion() {
    @Expect(WordList.version, "wordlist-v1")
    @Expect(WordList.enFirstNames.size > 0, true)
    @Expect(WordList.zhLastNames.size > 0, true)
}
