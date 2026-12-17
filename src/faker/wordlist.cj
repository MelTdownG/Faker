package cangjie_faker.faker

// ============================================================================
// Locale 词表（固定顺序）
// ----------------------------------------------------------------------------
// 设计要点：
//   1. 数组顺序即"词表版本"的一部分，禁止随意重排；任何改动都必须更新黄金样例。
//   2. 词表来源于公开、可自由使用的常见姓名 / 地名样例，仅用于合成测试数据，
//      不对应真实个人信息或真实住址（详见 docs/WORDLIST_SOURCES.md）。
//   3. 每组词表都是普通字符串数组，便于审阅、替换与本地化扩展。
// ============================================================================

public class WordList {
    // ---------- 英文 ----------
    public static let enFirstNames: Array<String> = [
        "James", "Mary", "Robert", "Patricia", "John", "Jennifer",
        "Michael", "Linda", "William", "Elizabeth", "David", "Barbara"
    ]
    public static let enLastNames: Array<String> = [
        "Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia",
        "Miller", "Davis", "Rodriguez", "Martinez", "Hernandez", "Lopez"
    ]
    public static let enCities: Array<String> = [
        "Springfield", "Riverside", "Franklin", "Greenville",
        "Bristol", "Clinton", "Georgetown", "Salem"
    ]
    public static let enStreets: Array<String> = [
        "Main St", "Oak Ave", "Pine Rd", "Maple Dr",
        "Cedar Ln", "Elm St", "Washington Ave", "Lakeview Dr"
    ]
    public static let enDomains: Array<String> = [
        "example.com", "test.org", "demo.net", "example.net"
    ]

    // ---------- 中文（zh-CN）----------
    public static let zhLastNames: Array<String> = [
        "王", "李", "张", "刘", "陈", "杨", "黄", "赵", "周", "吴"
    ]
    public static let zhFirstNames: Array<String> = [
        "伟", "芳", "娜", "秀英", "敏", "静", "丽", "强", "磊", "洋"
    ]
    public static let zhProvinces: Array<String> = [
        "北京市", "上海市", "广东省", "浙江省", "江苏省", "四川省"
    ]
    public static let zhCities: Array<String> = [
        "海淀区", "浦东新区", "天河区", "西湖区", "鼓楼区", "武侯区"
    ]
    public static let zhStreets: Array<String> = [
        "中山路", "人民路", "解放路", "建设路", "长江路", "文化街"
    ]
    public static let zhDomains: Array<String> = [
        "example.com", "test.org", "demo.net", "example.cn"
    ]

    // 中文邮箱本地部分使用拼音词表，避免中文字符出现在地址本地部分。
    public static let zhEmailTokens: Array<String> = [
        "zhangwei", "lifang", "wangna", "liuxiuying", "chenmin",
        "yangjing", "huangli", "zhaoqiang", "zhoulei", "wuyang"
    ]

    /// 词表版本标识；用于测试与文档中追踪黄金样例对应的数据版本。
    public static let version: String = "wordlist-v1"
}
