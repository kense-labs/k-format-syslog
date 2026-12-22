# 有限域契约验证

- 实现提交 `3faefe8bc257affdaffdc1e71616dfb2da65a535`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 5424 Syslog 系统日志解析，校验 <PRI> (0..191) 解码 facility/severity、版本 1 与头部字段提取。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 4 个，为假的有 13 个。
- 输入边界为覆盖合法/超界 PRI (0..200)、版本 1/2、主机名与消息载荷共 32 组样本。
- 契约文件 SHA-256 为 `476dc980530f3d495a31076c76d50d57e78166a703b4fbf30f0b86dd055fbbb4`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !ok_p || pri < 0 || pri > 191 {` 改为 `if !ok_p || pri < 0 || pri > 999 {` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
