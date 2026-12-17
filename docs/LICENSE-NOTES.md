# 许可证说明

本项目为《仓颉语言程序设计》课程第 32 组的开源基础工具实践作品。

## 代码

项目源代码（`src/` 下的 `.cj` 文件）由第 32 组编写，随仓库一同交付用于课程评审与演示。仓颉编译器与标准库（`std.random`、`std.time`、`std.convert`、`std.collection`、`std.database.sql`、`std.unittest`）归华为 / 仓颉开源社区所有，使用受其各自许可证约束；本项目仅调用其公开 API。

## 词表与数据

- 姓名、地名、拼音 token 等词表为通用字符串样例，来源与合规说明见 `WORDLIST_SOURCES.md`。
- 邮箱域名使用 RFC 2606 保留测试域名（`example.com`、`example.net` 等）与通用示例域（`test.org`、`demo.net`、`example.cn`），不指向真实用户邮箱。
- 电话与地址均为按格式合成的数据，明确声明为 synthetic，不承诺真实存在或可联系。

## 第三方资料

竞品对比参考 Faker（faker.readthedocs.io）与 Datafaker（datafaker.net）公开文档（见项目答辩 PPT 第 6 页）；仓颉 API 参考官方文档 1.0–1.1 系列（见答辩 PPT 第 16 页）。本项目未复制其源代码。

## 声明

生成的数据仅供测试用途。使用者不得将合成数据当作真实个人信息使用，不得用于欺诈、骚扰或任何违反法律法规的场景。
