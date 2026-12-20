# k-json-flatten

K0234 · 路径扁平化 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

嵌套 JSON 对象路径扁平化，按点分隔符生成 key.path=val 条目，严格限制嵌套深度并拒绝非法 JSON。

## 架构与安装

根门面 [`json_flatten.k`](json_flatten.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_flatten;`：

```sh
k add kense-labs/k-json-flatten --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_flatten.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖深度 1..4 嵌套对象、最大深度限制 1..4 与畸形括号组合共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
