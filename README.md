# TPC-H Database Course Lab — SQL Solutions

Complete SQL code for the database systems lab course (TPC-H dataset, MySQL 8.0).

## Contents

Each weekly file contains two parts:
1. **Complete code provided in the handout** — organized in the original step order
2. **Solutions to the free-exploration tasks** — reference answers written by me (the handouts do not include answers)

All SQL has been executed and verified on MySQL 8.0.46.

| File | Description |
|---|---|
| `第2周_数据库定义实验.sql` | Week 2 — Database definition: CREATE DATABASE + 8 tables DDL; 3 free-exploration solutions |
| `第3周_数据基本查询实验.sql` | Week 3 — Basic queries: data import for 8 tables + 7 example queries; 7 free-exploration solutions |
| `第4周_数据高级查询实验.sql` | Week 4 — Advanced queries: IN / EXISTS / nested / set queries; 5 free-exploration solutions |
| `第5周_数据更新_视图_索引实验.sql` | Week 5 — Data update, views, indexes: 3 sub-experiments; 9 free-exploration solutions |
| `第7周_自主存取控制实验.sql` | Week 7 — Discretionary access control: users / roles / GRANT / REVOKE; 3 free-exploration solutions |
| `第8周_实体完整性实验.sql` | Week 8 — Entity integrity: 7 definition tasks; 2 free-exploration solutions |
| `TPCH综合实验_任务1-7完整代码.sql` | Comprehensive experiment — Tasks 1-7: schema, data, constraint validation, cascade delete, aggregation, subqueries, stock-alert trigger |
| `README_代码索引.md` | Chinese index with execution order and notes |

> Note: There is no Week 6 PDF in the course materials, so no Week 6 file is included.

## Execution order

The weekly labs have data dependencies. To reproduce the full classroom dataset, execute in order:

```
Week 2 (create tables) → Week 3 (import data) → Week 4 (supplement data) → Week 5 (update/views/indexes) → Week 7 (permissions) → Week 8 (separate TPCH_Test database)
```

The comprehensive experiment file is standalone (it starts with `DROP DATABASE IF EXISTS TPCH`) and can be run independently.

## Notes

- Statements that intentionally trigger constraint violations produce errors such as `ERROR 1062 / 1452 / 1451 / 3819` by design — these are the phenomena the labs ask you to observe. Use `--force` to continue past them in batch execution.
- Use the `utf8mb4` character set for Chinese text; add `--default-character-set=utf8mb4` for the MySQL CLI.
- Trigger scripts contain `DELIMITER` directives and should be executed as a whole in the CLI or Navicat.
