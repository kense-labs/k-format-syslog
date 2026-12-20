# k-format-syslog

K0357 · 系统日志消息 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 5424 Syslog 系统日志解析，校验 <PRI> (0..191) 解码 facility/severity、版本 1 与头部字段提取。

## 架构与安装

根门面 [`format_syslog.k`](format_syslog.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_syslog;`：

```sh
k add kense-labs/k-format-syslog --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_syslog.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法/超界 PRI (0..200)、版本 1/2、主机名与消息载荷共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
