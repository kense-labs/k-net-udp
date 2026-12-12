# k-net-udp

K0406 · 数据报分发 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

已连接 UDP 的数字端点解析、数据报限长交付和错误隔离。调用方预开专用套接字并保证类型和对端。Linux 双栈回环实测超时、超长丢弃、精确接收、停写与关闭。模型不证明内核、网络可靠性、并发或任意输入。

## 使用与验证

在消费项目运行 `k add kense-labs/k-net-udp` 和 `k lock`，然后在源码中使用 `import net_udp;`。

[实现](net_udp.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

8 种地址与 8 种端口组合检查有效性、首尾字节和失效后哨兵。两个地址族各 8 种长度与 8 种限制组合检查返回码、完整字节或保留旧输出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
