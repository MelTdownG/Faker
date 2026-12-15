package cangjie_faker.faker

import std.random.*

/// 测试数据生成器主类。
///
/// 设计契约（与 PPT 一致）：
///   - 每个 Faker 实例持有自己的随机源（Random），所有接口共用同一条随机序列；
///   - 相同 seed + Locale + 调用顺序 => 相同输出（可复现）；
///   - 六类字段：name / email / phone / address / dateTime / uuid；
///   - 数据均为合成数据，不映射真实个人或真实住址。
public class Faker {
    private let random: Random
    private let locale: Locale

    /// 使用指定随机种子与 Locale 创建实例。
    public init(seed: UInt64, locale: Locale) {
        this.random = Random(seed)
        this.locale = locale
    }

    /// 静态工厂方法，语义化入口：Faker.withSeed(42u64, Locale.En)。
    public static func withSeed(seed: UInt64, locale: Locale): Faker {
        return Faker(seed, locale)
    }

    /// 获取当前实例使用的 Locale。
    public func getLocale(): Locale {
        return locale
    }

    /// 从词表按随机下标取词。所有词表均为固定顺序数组。
    private func pick(list: Array<String>): String {
        let idx = random.nextInt32(Int32(list.size))
        return list[Int64(idx)]
    }

    /// 生成随机整数 [min, max]（闭区间）。
    private func nextInt(min: Int32, max: Int32): Int32 {
        return random.nextInt32(max - min + 1) + min
    }

    // ---------------------------------------------------------------- 姓名
    /// 英文：名 + 空格 + 姓；中文：姓 + 名（单字名或双字名由词表顺序决定）。
    public func name(): String {
        match (locale) {
            case En =>
                let first = pick(WordList.enFirstNames)
                let last = pick(WordList.enLastNames)
                return "${first} ${last}"
            case ZhCN =>
                let last = pick(WordList.zhLastNames)
                let first = pick(WordList.zhFirstNames)
                return "${last}${first}"
        }
    }

    // ---------------------------------------------------------------- 邮箱
    /// 使用测试域名（example.com / test.org / demo.net 等），本地部分由姓名派生。
    /// 注意：格式合法不代表邮箱真实存在，也不承诺唯一。
    public func email(): String {
        let localPart: String
        let domains: Array<String>
        match (locale) {
            case En =>
                localPart = name().toAsciiLower().replace(" ", ".")
                domains = WordList.enDomains
            case ZhCN =>
                // 中文姓名用拼音 token 词表，保证本地部分为 ASCII。
                localPart = pick(WordList.zhEmailTokens)
                domains = WordList.zhDomains
        }
        let domain = pick(domains)
        return "${localPart}@${domain}"
    }

    // ---------------------------------------------------------------- 电话
    /// en:    +1-NNN-NNN-NNNN
    /// zh-CN: +86-1NN-NNNN-NNNN（合成号段，不承诺已分配或可拨通）
    public func phone(): String {
        match (locale) {
            case En =>
                let a = nextInt(100, 999)
                let b = nextInt(100, 999)
                let c = nextInt(1000, 9999)
                return "+1-${a}-${b}-${c}"
            case ZhCN =>
                let prefix = nextInt(10, 99)
                let a = nextInt(1000, 9999)
                let b = nextInt(1000, 9999)
                return "+86-1${prefix}-${a}-${b}"
        }
    }

    // ---------------------------------------------------------------- 地址
    /// 地址由词表组合，不映射真实住址。
    /// en:    门牌号 街道, 城市
    /// zh-CN: 省 + 市/区 + 街道 + 门牌号号
    public func address(): String {
        match (locale) {
            case En =>
                let city = pick(WordList.enCities)
                let street = pick(WordList.enStreets)
                let number = nextInt(1, 9999)
                return "${number} ${street}, ${city}"
            case ZhCN =>
                let prov = pick(WordList.zhProvinces)
                let city = pick(WordList.zhCities)
                let street = pick(WordList.zhStreets)
                let number = nextInt(1, 999)
                return "${prov}${city}${street}${number}号"
        }
    }

    // ------------------------------------------------------------ 日期时间
    /// 生成 [2000-01-01, 2029-12-31] 内的合法日期时间，
    /// 使用公历闰年规则校验每月天数，输出 ISO 8601 UTC（以 Z 结尾）。
    public func dateTime(): String {
        let year = Int64(nextInt(2000, 2029))
        let month = Int64(nextInt(1, 12))
        let maxDay = daysInMonth(year, month)
        let day = Int64(nextInt(1, Int32(maxDay)))
        let hour = Int64(nextInt(0, 23))
        let minute = Int64(nextInt(0, 59))
        let second = Int64(nextInt(0, 59))
        return "${pad4(year)}-${pad2(month)}-${pad2(day)}T${pad2(hour)}:${pad2(minute)}:${pad2(second)}Z"
    }

    // ---------------------------------------------------------------- UUID
    /// UUID v4：随机 16 字节后设置版本位（第 7 字节高 4 位为 0100）
    /// 与变体位（第 9 字节高 2 位为 10），输出 8-4-4-4-12 小写十六进制。
    public func uuid(): String {
        let bytes = random.nextBytes(16)
        bytes[6] = UInt8((Int64(bytes[6]) & 0x0F) | 0x40)
        bytes[8] = UInt8((Int64(bytes[8]) & 0x3F) | 0x80)

        // 注意：Cangjie 中 String 下标返回 Rune，StringBuilder.append(Rune) 会
        // 输出其十进制码点，因此这里使用 Array<String> 以保证输出十六进制字符。
        let hex: Array<String> = [
            "0", "1", "2", "3", "4", "5", "6", "7",
            "8", "9", "a", "b", "c", "d", "e", "f"
        ]
        let sb = StringBuilder()
        for (i in 0..16) {
            if (i == 4 || i == 6 || i == 8 || i == 10) {
                sb.append('-')
            }
            let b = Int64(bytes[Int64(i)])
            sb.append(hex[Int64((b >> 4) & 0xF)])
            sb.append(hex[Int64(b & 0xF)])
        }
        return sb.toString()
    }
}
