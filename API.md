# 路径扁平化接口草案

建议导入名为 `json_flatten`。以下为讨论用伪签名，未承诺 K ABI。

```text
flatten_paths(src, max_depth, out) -> i64
find_path(tbl, path) -> i64
has_path(tbl, path) -> bool
get_value(tbl, path, out) -> bool
count_prefix(tbl, prefix) -> i64
flatten_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为路径扁平化构造最小有效文档节点与选项，调用 flatten_paths。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
