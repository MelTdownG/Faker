package cangjie_faker.faker

import std.collection.*

// ============================================================================
// 场景化数据集（创新点 2）与字段契约校验（创新点 3）
// ----------------------------------------------------------------------------
// 不只返回单个随机字段，而是一次生成一组适合测试流程的数据记录：
//   - Normal   : 全部字段合法，用于正常流程测试
//   - Boundary : 使用边界 seed 生成，用于覆盖极端随机状态
//   - Invalid  : 故意注入一个非法字段，用于验证校验器能否发现问题
// 字段契约校验根据 必填 / 长度 / 格式 / 日期范围 规则输出校验结果。
// ============================================================================

public enum Scenario {
    | Normal
    | Boundary
    | Invalid
}

public func scenarioTag(s: Scenario): String {
    match (s) {
        case Normal => "Normal"
        case Boundary => "Boundary"
        case Invalid => "Invalid"
    }
}

/// 一条合成测试记录（六类字段）。
public struct PersonRecord {
    public let name: String
    public let email: String
    public let phone: String
    public let address: String
    public let dateTime: String
    public let uuid: String

    public init(name: String, email: String, phone: String, address: String, dateTime: String, uuid: String) {
        this.name = name
        this.email = email
        this.phone = phone
        this.address = address
        this.dateTime = dateTime
        this.uuid = uuid
    }
}

/// 生成一个场景下的单条记录。
/// Boundary 场景使用 seed=0 与 UInt64.max 交替；Invalid 场景把 email 改为非法格式。
public func generateRecord(locale: Locale, scenario: Scenario, serial: Int64): PersonRecord {
    let seed: UInt64 = match (scenario) {
        case Normal => UInt64(serial + 1000)
        case Boundary =>
            if (serial % 2 == 0) { 0u64 } else { 0xFFFFFFFFFFFFFFFFu64 }
        case Invalid => UInt64(serial + 1000)
    }
    let f = Faker.withSeed(seed, locale)
    let record = PersonRecord(
        f.name(), f.email(), f.phone(), f.address(), f.dateTime(), f.uuid()
    )
    match (scenario) {
        case Normal => record
        case Boundary => record
        case Invalid => PersonRecord(
            record.name, "not-an-email", record.phone,
            record.address, record.dateTime, record.uuid
        )
    }
}

/// 批量生成场景数据集。
public func generateDataset(locale: Locale, scenario: Scenario, count: Int64): Array<PersonRecord> {
    let records = ArrayList<PersonRecord>()
    for (i in 0..count) {
        records.add(generateRecord(locale, scenario, i))
    }
    return records.toArray()
}

/// 单条字段契约违规。
public struct FieldViolation {
    public let field: String
    public let reason: String
    public init(field: String, reason: String) {
        this.field = field
        this.reason = reason
    }
}

/// 字段契约校验：必填、长度上限、格式合法性、日期范围。
/// 返回违规列表；空列表表示记录满足全部契约。
public func validateRecord(record: PersonRecord, locale: Locale): Array<FieldViolation> {
    let issues = ArrayList<FieldViolation>()

    // 必填
    if (record.name.size == 0) { issues.add(FieldViolation("name", "required")) }
    if (record.email.size == 0) { issues.add(FieldViolation("email", "required")) }
    if (record.phone.size == 0) { issues.add(FieldViolation("phone", "required")) }
    if (record.address.size == 0) { issues.add(FieldViolation("address", "required")) }
    if (record.dateTime.size == 0) { issues.add(FieldViolation("dateTime", "required")) }
    if (record.uuid.size == 0) { issues.add(FieldViolation("uuid", "required")) }

    // 长度上限（防止触发数据库字段越界）
    if (record.name.size > 80) { issues.add(FieldViolation("name", "maxLength=80")) }
    if (record.email.size > 120) { issues.add(FieldViolation("email", "maxLength=120")) }
    if (record.phone.size > 24) { issues.add(FieldViolation("phone", "maxLength=24")) }
    if (record.address.size > 200) { issues.add(FieldViolation("address", "maxLength=200")) }

    // 格式与规则
    if (record.email.size > 0 && !isEmailValid(record.email, locale)) {
        issues.add(FieldViolation("email", "format"))
    }
    if (record.phone.size > 0 && !isPhoneValid(record.phone, locale)) {
        issues.add(FieldViolation("phone", "format"))
    }
    if (record.dateTime.size > 0 && !isDateTimeValid(record.dateTime)) {
        issues.add(FieldViolation("dateTime", "range"))
    }
    if (record.uuid.size > 0 && !isUuidV4Valid(record.uuid)) {
        issues.add(FieldViolation("uuid", "v4"))
    }
    return issues.toArray()
}

/// 数据集校验汇总：返回存在违规的记录数量。
public func countInvalid(records: Array<PersonRecord>, locale: Locale): Int64 {
    var bad = 0
    for (r in records) {
        if (validateRecord(r, locale).size > 0) { bad += 1 }
    }
    return bad
}
