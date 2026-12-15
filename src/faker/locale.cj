package cangjie_faker.faker

/// 语言 / 区域枚举。V1 仅支持英文与简体中文。
public enum Locale {
    | En
    | ZhCN
}

/// 返回稳定的 Locale 标识，用于黄金样例与测试报告。
public func localeTag(locale: Locale): String {
    match (locale) {
        case En => "en"
        case ZhCN => "zh-CN"
    }
}

/// Locale 的中文可读名称。
public func localeLabel(locale: Locale): String {
    match (locale) {
        case En => "英文"
        case ZhCN => "简体中文"
    }
}
