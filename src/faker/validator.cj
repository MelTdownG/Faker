package cangjie_faker.faker

import std.convert.*

// ============================================================================
// 字段契约校验（字段合法性规则）
// ----------------------------------------------------------------------------
// 每个生成接口都配套一个 isXxxValid 函数，"合法"在代码中被明确定义，
// 单元测试直接调用这些函数，而不是只靠正则或肉眼检查。
// 使用手写解析而非正则，避免跨 SDK 版本的正则 API 差异。
// ============================================================================

/// 判断字符串是否只含 ASCII 字母、数字以及邮箱允许的点/连字符/下划线。
private func isAsciiLocalChar(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'0' && c <= r'9')
        || c == r'.' || c == r'-' || c == r'_'
}

/// 邮箱合法性：单个 @、本地部分非空且为 ASCII、域名为已声明的测试域名。
/// 注意：格式合法不代表邮箱真实存在（见 PPT 生成规则页）。
public func isEmailValid(value: String, locale: Locale): Bool {
    let runes = value.toRuneArray()
    var atPos: Int64 = -1
    for (i in 0..runes.size) {
        if (runes[i] == r'@') {
            if (atPos != -1) { return false } // 多个 @
            atPos = Int64(i)
        }
    }
    if (atPos <= 0 || atPos >= runes.size - 1) { return false }

    // 本地部分
    for (i in 0..Int64(atPos)) {
        let c = runes[Int64(i)]
        if (!(isAsciiLocalChar(c) || (c >= r'A' && c <= r'Z'))) { return false }
    }

    // 域名部分：逐字符校验，并匹配已知测试域名集合
    var domain = ""
    for (i in Int64(atPos + 1)..runes.size) {
        let c = runes[Int64(i)]
        if (!((c >= r'a' && c <= r'z') || (c >= r'0' && c <= r'9') || c == r'.' || c == r'-')) {
            return false
        }
        domain += "${c}"
    }
    let allowed = match (locale) {
        case En => WordList.enDomains
        case ZhCN => WordList.zhDomains
    }
    for (d in allowed) {
        if (domain == d) { return true }
    }
    return false
}

/// 判断字符串是否全部为 ASCII 数字，且长度等于指定值。
private func isDigitsOfLength(value: String, length: Int64): Bool {
    let runes = value.toRuneArray()
    if (runes.size != length) { return false }
    for (c in runes) {
        if (c < r'0' || c > r'9') { return false }
    }
    return true
}

/// 校验英文电话格式：+1-NNN-NNN-NNNN。
private func isEnPhone(value: String): Bool {
    let parts = value.split("-")
    if (parts.size != 4) { return false }
    if (parts[0] != "+1") { return false }
    return isDigitsOfLength(parts[1], 3)
        && isDigitsOfLength(parts[2], 3)
        && isDigitsOfLength(parts[3], 4)
}

/// 校验中文电话格式：+86-1NN-NNNN-NNNN。
private func isZhPhone(value: String): Bool {
    let parts = value.split("-")
    if (parts.size != 4) { return false }
    if (parts[0] != "+86") { return false }
    if (!isDigitsOfLength(parts[1], 3)) { return false }
    let p = parts[1].toRuneArray()
    if (p[0] != r'1') { return false }
    return isDigitsOfLength(parts[2], 4) && isDigitsOfLength(parts[3], 4)
}

/// 电话合法性：按 Locale 校验合成号码的声明格式。
/// en: +1-NNN-NNN-NNNN；zh-CN: +86-1NN-NNNN-NNNN。
public func isPhoneValid(value: String, locale: Locale): Bool {
    match (locale) {
        case En => isEnPhone(value)
        case ZhCN => isZhPhone(value)
    }
}

/// UUID v4 合法性：8-4-4-4-12 形式、全小写十六进制、第 3 组以 4 开头、
/// 第 4 组首字符属于 8/9/a/b（变体位）。
public func isUuidV4Valid(value: String): Bool {
    let parts = value.split("-")
    if (parts.size != 5) { return false }
    let lens: Array<Int64> = [8, 4, 4, 4, 12]
    for (i in 0..5) {
        let runes = parts[Int64(i)].toRuneArray()
        if (runes.size != lens[i]) { return false }
        for (c in runes) {
            if (!((c >= r'0' && c <= r'9') || (c >= r'a' && c <= r'f'))) { return false }
        }
    }
    if (parts[2].toRuneArray()[0] != r'4') { return false }
    let variant = parts[3].toRuneArray()[0]
    return "89ab".toRuneArray().contains(variant)
}

/// 判断年份是否为闰年（公历规则）。
private func isLeapYear(year: Int64): Bool {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
}

/// 某年某月的天数（1-based 月份）。
public func daysInMonth(year: Int64, month: Int64): Int64 {
    match (month) {
        case 1 => 31
        case 2 => if (isLeapYear(year)) { 29 } else { 28 }
        case 3 => 31
        case 4 => 30
        case 5 => 31
        case 6 => 30
        case 7 => 31
        case 8 => 31
        case 9 => 30
        case 10 => 31
        case 11 => 30
        case 12 => 31
        case _ => 0
    }
}

/// 日期时间合法性：严格校验 yyyy-MM-ddTHH:mm:ssZ，
/// 年份落在 [2000, 2029]，月份 1-12，日期随年月真实范围，时分秒在自然范围内。
public func isDateTimeValid(value: String): Bool {
    // 明确标注 UTC：以 Z 结尾
    if (!value.endsWith("Z")) { return false }
    let body = value[0..value.size - 1]
    let parts = body.split("-")
    if (parts.size != 3) { return false }
    if (!isDigitsOfLength(parts[0], 4)) { return false }
    if (!isDigitsOfLength(parts[1], 2)) { return false }

    let year = Int64.parse(parts[0])
    let month = Int64.parse(parts[1])
    if (year < 2000 || year > 2029 || month < 1 || month > 12) { return false }

    // 第二段日期：ddTHH:mm:ss
    let rest = parts[2].split("T")
    if (rest.size != 2) { return false }
    if (!isDigitsOfLength(rest[0], 2)) { return false }
    let day = Int64.parse(rest[0])
    if (day < 1 || day > daysInMonth(year, month)) { return false }

    let timeParts = rest[1].split(":")
    if (timeParts.size != 3) { return false }
    if (!isDigitsOfLength(timeParts[0], 2) || !isDigitsOfLength(timeParts[1], 2)
        || !isDigitsOfLength(timeParts[2], 2)) { return false }
    let hour = Int64.parse(timeParts[0])
    let minute = Int64.parse(timeParts[1])
    let second = Int64.parse(timeParts[2])
    return hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59 && second >= 0 && second <= 59
}

/// 通用正整数解析（数字+补零），供生成器拼装 ISO 字符串使用。
public func pad2(value: Int64): String {
    if (value < 10) { return "0${value}" }
    return "${value}"
}

public func pad4(value: Int64): String {
    if (value < 1000) { return "0${pad2(value)}" }
    return "${value}"
}
