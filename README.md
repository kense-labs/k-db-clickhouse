# k-db-clickhouse

K0644 · 分析数据库 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

ClickHouse MergeTree 分区块幂等写入器，校验请求号与块哈希去重，拒绝空块或超出分区容量上限。

## 架构与安装

根门面 [`db_clickhouse.k`](db_clickhouse.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import db_clickhouse;`：

```sh
k add kense-labs/k-db-clickhouse --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](db_clickhouse.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：分区容量 1..3、行数 0..3 与重复/新块哈希组合共 36 组写入。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
