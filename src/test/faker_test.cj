package cangjie_faker.test

import cangjie_faker.Faker
import cangjie_faker.Locale

import std.unittest.*
import std.unittest.testmacro.*

@Test
func testSeedReproducible() {
    let f1 = Faker(42u64, Locale.En)
    let f2 = Faker(42u64, Locale.En)
    @Expect(f1.name(), f2.name())
    @Expect(f1.email(), f2.email())
    @Expect(f1.uuid(), f2.uuid())
}

@Test
func testEmailFormat() {
    let faker = Faker(42u64, Locale.En)
    let email = faker.email()
    @Expect(email.contains("@"), true)
    @Expect(email.contains("."), true)
}

@Test
func testUuidVersionAndVariant() {
    let faker = Faker(42u64, Locale.En)
    let uuid = faker.uuid()
    let parts = uuid.split("-")
    @Expect(parts.size, 5)
    @Expect(parts[2].startsWith("4"), true)
    let variantChar = parts[3].toRuneArray()[0]
    @Expect("89ab".toRuneArray().contains(variantChar), true)
}

@Test
func testDifferentSeedsProduceDifferentOutput() {
    let f1 = Faker(42u64, Locale.En)
    let f2 = Faker(43u64, Locale.En)
    @Expect(f1.name() != f2.name(), true)
}