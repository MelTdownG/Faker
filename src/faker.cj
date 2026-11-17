package cangjie_faker

import std.random.*
import std.time.*

public enum Locale {
    | En
    | ZhCN
}

public class Faker {
    private let random: Random
    private let locale: Locale

    // ---------- 英文词表 ----------
    private let enFirstNames = ["James", "Mary", "Robert", "Patricia", "John", "Jennifer", "Michael", "Linda"]
    private let enLastNames  = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"]
    private let enCities     = ["Springfield", "Riverside", "Franklin", "Greenville"]
    private let enStreets    = ["Main St", "Oak Ave", "Pine Rd", "Maple Dr"]

    // ---------- 中文词表 ----------
    private let zhLastNames  = ["王", "李", "张", "刘", "陈", "杨", "黄", "赵"]
    private let zhFirstNames = ["伟", "芳", "娜", "秀英", "敏", "静", "丽", "强"]
    private let zhProvinces  = ["北京市", "上海市", "广东省", "浙江省"]
    private let zhCities     = ["海淀区", "浦东新区", "天河区", "西湖区"]
    private let zhStreets    = ["中山路", "人民路", "解放路", "建设路"]

    public init(seed: UInt64, locale: Locale) {
        this.random = Random(seed)
        this.locale = locale
    }

    // 从列表中随机取一个元素
    private func pick(list: Array<String>): String {
        let idx = random.nextInt32(Int32(list.size))
        return list[Int64(idx)]
    }

    //姓名
    public func name(): String {
        match (locale) {
            case En =>
                let first = pick(enFirstNames)
                let last  = pick(enLastNames)
                return "${first} ${last}"
            case ZhCN =>
                let last  = pick(zhLastNames)
                let first = pick(zhFirstNames)
                return "${last}${first}"
        }
    }

    // 邮箱
    public func email(): String {
        let namePart = name().toAsciiLower().replace(" ", ".")
        let domains = ["example.com", "test.org", "demo.net"]
        let domain = pick(domains)
        return "${namePart}@${domain}"
    }

    // 电话
    public func phone(): String {
        match (locale) {
            case En =>
                let a = random.nextInt32(900) + 100
                let b = random.nextInt32(900) + 100
                let c = random.nextInt32(9000) + 1000
                return "+1-${a}-${b}-${c}"
            case ZhCN =>
                let prefix = random.nextInt32(90) + 10
                let a = random.nextInt32(9000) + 1000
                let b = random.nextInt32(9000) + 1000
                return "+86-1${prefix}-${a}-${b}"
        }
    }

    // 地址
    public func address(): String {
        match (locale) {
            case En =>
                let city   = pick(enCities)
                let street = pick(enStreets)
                let number = random.nextInt32(9999) + 1
                return "${number} ${street}, ${city}"
            case ZhCN =>
                let prov   = pick(zhProvinces)
                let city   = pick(zhCities)
                let street = pick(zhStreets)
                let number = random.nextInt32(999) + 1
                return "${prov}${city}${street}${number}号"
        }
    }

    // 日期时间 
    public func dateTime(): String {
        let year   = 2000 + Int64(random.nextInt32(30))
        let month  = 1 + Int64(random.nextInt32(12))
        let day    = 1 + Int64(random.nextInt32(28))
        let hour   = Int64(random.nextInt32(24))
        let minute = Int64(random.nextInt32(60))
        let second = Int64(random.nextInt32(60))

        let dt = DateTime.of(
            year: year,
            month: Month.of(month),
            dayOfMonth: day,
            hour: hour,
            minute: minute,
            second: second
        )
        return dt.format("yyyy-MM-dd'T'HH:mm:ss")
    }

    // ---------- 6. UUID v4 ----------
    public func uuid(): String {
        var bytes = random.nextBytes(16)  

        
        bytes[6] = UInt8(((Int64(bytes[6]) & 0x0F) | 0x40))

        bytes[8] = UInt8(((Int64(bytes[8]) & 0x3F) | 0x80))

        let hex = "0123456789abcdef"
        let sb = StringBuilder()
        for (i in 0..16) {
            if (i == 4 || i == 6 || i == 8 || i == 10) {
                sb.append('-')
            }
            let b = Int64(bytes[i])
            sb.append(hex[(b >> 4) & 0xF])
            sb.append(hex[b & 0xF])
        }
        return sb.toString()
    }
}