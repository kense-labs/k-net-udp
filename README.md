# k-net-udp

K0406 · 数据报分发 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

已连接 UDP 的数字端点解析、数据报限长交付和错误隔离。调用方预开专用套接字并保证类型和对端。Linux 双栈回环实测超时、超长丢弃、精确接收、停写与关闭。模型不证明内核、网络可靠性、并发或任意输入。

## 架构与安装

根门面 [`net_udp.k`](net_udp.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_udp;`：

```sh
k add kense-labs/k-net-udp --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_udp.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：8 种地址与 8 种端口组合检查有效性、首尾字节和失效后哨兵。两个地址族各 8 种长度与 8 种限制组合检查返回码、完整字节或保留旧输出。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
