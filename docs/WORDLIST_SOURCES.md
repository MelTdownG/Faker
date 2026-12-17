# 词表来源与授权说明

## 来源类型

词表全部由常见、公开的姓名与地名样例组成，仅用于**合成测试数据**，不映射真实个人信息或真实住址。

## 分组说明

| 词表 | 内容 | 来源说明 |
| --- | --- | --- |
| `enFirstNames` / `enLastNames` | 常见英文 first name / last name，如 James、Mary、Smith | 公开常见英文名示例（同类 Faker 工具普遍使用的高频姓名样例）；按固定顺序手工整理 |
| `enCities` / `enStreets` | Springfield、Riverside、Main St 等 | 通用示例地名/街道名，采用测试领域常见的占位地名 |
| `enDomains` / `zhDomains` | `example.com`、`test.org`、`demo.net`、`example.cn` | RFC 2606 保留测试域名及各语言/地区保留示例域 |
| `zhLastNames` / `zhFirstNames` | 王、李、张、伟、芳、娜等 | 常见中文姓氏与名字用字示例 |
| `zhProvinces` / `zhCities` / `zhStreets` | 省/市辖区/街道名 | 公开行政区划通用名称示例，仅作字符串组合，不指向具体地址 |
| `zhEmailTokens` | zhangwei、lifang 等 | 常见姓名拼音组合，用于保证中文 Locale 邮箱本地部分为 ASCII |

## 授权与合规

- 词表条目均为通用字符串（姓名/地名/保留域名），不包含真实个人身份信息、联系方式或精确住址。
- RFC 2606 明确保留 `example.com` / `example.net` / `example.org` 等域名用于文档与示例；本项目使用测试域名，避免误用真实域。
- 电话为按格式合成的号码，不保证已分配或可拨通；地址仅作词表组合，明确声明"非真实住址"（见 `RULES.md`）。
- 项目代码与数据文件许可见 `LICENSE-NOTES.md`。

## 变更规则

词表顺序是"词表版本"的一部分（`WordList.version = "wordlist-v1"`）。任何新增、删除或重排都会改变 `Faker` 输出，导致黄金样例测试失败；变更时必须：
1. 更新 `WordList.version`；
2. 重新生成黄金样例并更新 `faker_test.cj`；
3. 更新本文件说明。
