package cangjie_faker

import cangjie_faker.faker.*
import cangjie_faker.sqlstore.*

/// Faker 命令行演示入口。
/// 无参数：打印双 Locale 六类字段 + 可复现性核对。
/// 参数 verify：执行现场自检（确定性与合法性）。
main(args: Array<String>) {
    if (args.size > 0 && args[0] == "verify") {
        runVerify()
        return
    }
    if (args.size > 0 && args[0] == "sql") {
        let r = runSqlIntegration(8, Locale.En)
        printSqlEvidence(r)
        return
    }
    runDemo()
}

/// 演示：双 Locale 下调用六类接口，打印实际运行输出。
func runDemo(): Unit {
    println("============================================================")
    println(" Cangjie Faker - 测试数据生成器 demo (seed=42)")
    println("============================================================")
    for (loc in [Locale.En, Locale.ZhCN]) {
        let f = Faker.withSeed(42u64, loc)
        println("\n--- Locale: ${localeTag(loc)} (${localeLabel(loc)}) ---")
        println("name:     ${f.name()}")
        println("email:    ${f.email()}")
        println("phone:    ${f.phone()}")
        println("address:  ${f.address()}")
        println("dateTime: ${f.dateTime()}")
        println("uuid:     ${f.uuid()}")
    }
}

/// 现场自检：无需 cjpm test 即可核对确定性与合法性（作为验收辅助）。
func runVerify(): Unit {
    println("== determinism check ==")
    let a = Faker.withSeed(42u64, Locale.En)
    let b = Faker.withSeed(42u64, Locale.En)
    let same = a.name() == b.name()
        && a.email() == b.email()
        && a.phone() == b.phone()
        && a.address() == b.address()
        && a.dateTime() == b.dateTime()
        && a.uuid() == b.uuid()
    println("same seed + locale + call order => identical: ${same}")

    println("== legality check (200 records) ==")
    var ok = 0
    for (loc in [Locale.En, Locale.ZhCN]) {
        let f = Faker.withSeed(2026u64, loc)
        for (i in 0..100) {
            if (isEmailValid(f.email(), loc)
                && isPhoneValid(f.phone(), loc)
                && isDateTimeValid(f.dateTime())
                && isUuidV4Valid(f.uuid())) {
                ok += 1
            }
        }
    }
    println("valid records: ${ok}/200")
}
