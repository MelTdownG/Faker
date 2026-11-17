package cangjie_faker

main() {
    let fakerEn = Faker(42u64, Locale.En)
    println("=== EN, seed=42 ===")
    println("name:     ${fakerEn.name()}")
    println("email:    ${fakerEn.email()}")
    println("phone:    ${fakerEn.phone()}")
    println("address:  ${fakerEn.address()}")
    println("dateTime: ${fakerEn.dateTime()}")
    println("uuid:     ${fakerEn.uuid()}")

    let fakerZh = Faker(42u64, Locale.ZhCN)
    println("\n=== zh-CN, seed=42 ===")
    println("name:     ${fakerZh.name()}")
    println("email:    ${fakerZh.email()}")
    println("phone:    ${fakerZh.phone()}")
    println("address:  ${fakerZh.address()}")
    println("dateTime: ${fakerZh.dateTime()}")
    println("uuid:     ${fakerZh.uuid()}")
}