# k-messaging-redisstream

K 语言的消费者组流库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RESP2 XREADGROUP COUNT 1，读取单流单消息的 ID 和一对字段。仅回环模拟，没有自动重连、ACK 和多消息。

## 使用

```k
import messaging_redisstream from "kense-labs/k-messaging-redisstream@main";
```

[实际接口](messaging_redisstream.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为单流消息字段长度和预算 0 到 7。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
