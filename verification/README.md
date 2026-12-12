# 有限域契约验证

- 实现提交 `600d636ee58ec30ca2c98e7fed3d90d850e0f46b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为已连接 UDP 的数字端点解析、数据报限长交付和错误隔离。调用方预开专用套接字并保证类型和对端。Linux 双栈回环实测超时、超长丢弃、精确接收、停写与关闭。模型不证明内核、网络可靠性、并发或任意输入。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 64 个，为假的有 128 个。
- 输入边界为8 种地址与 8 种端口组合检查有效性、首尾字节和失效后哨兵。两个地址族各 8 种长度与 8 种限制组合检查返回码、完整字节或保留旧输出。
- 契约文件 SHA-256 为 `f9a40bccc1514488b8c0d63f9e097aee3331b5cc90d7e66e75fd4f95d473f310`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if payload.len > limit { return 4; }` 改为 `if payload.len >= limit { return 4; }` 后，第 81 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
