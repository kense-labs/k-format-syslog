# 系统日志消息接口草案

建议导入名为 `format_syslog`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_event(line, out) -> i64
encode_pri(facility, severity) -> i64
severity_name(severity) -> const u8[:]
format_event(ev, ts, app, out) -> i64
syslog_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 交换记录与编码设置，首个夹具使用「为系统日志消息构造最小有效交换记录与编码设置，调用 parse_event。对照组覆盖空列、特殊字符及混合换行」 |
| 成功 | 返回规范字段或编码文本，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。畸形字段返回行列信息 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
