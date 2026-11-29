# 任务清单（单一来源 · Single Source of Truth）

> 本文件是项目**所有未完成任务记录的唯一来源**。其他文档（`docs/specs/stignore-gui-flutter/spec.md`、`docs/project.md`）仅作引用，不得重复维护任务内容，避免多处漂移。
> 约定：
> ① **剩余任务** = 已采纳、尚未完成的开发项；每完成一项即就地更新状态；
> ② **已完成任务** 一律迁出本文件，完整归档于 [tasks-done.md](tasks-done.md)（保留编号、优先级、现状 / 预期成果与完成版本）；
> ③ 本文件仅维护当前状态，历史里程碑见 `CHANGELOG.md` 与 `docs/project.md` §7。
> **本次更新时间戳：2026-11-29 18:40（+0800）** — 已完成任务迁移完毕；BUG-1~5 逐项修复、回归测试与文档同步闭环；当前无剩余任务。

## 进度状态（2026-11-29 核对）

- 原始需求 REQ-1 ~ REQ-10 全部完成，无已知功能缺口；18 条评估建议（PROP-1~18）全部实现并移出，无 Backlog；5 项代码审查缺陷（BUG-1~5）已全部修复。**当前未完成任务：0 项**。完整归档见 [tasks-done.md](tasks-done.md)。
- 健康度：`flutter analyze` 零告警；`flutter test` 全量 **126/126** 通过（31 单元 + 2 集成文件；本次新增 10 项 BUG-1~5 回归用例）；行覆盖率实测 **80.40%（1358/1689）**，满足 CI **≥80%** 门禁；版本三轨（Flutter `1.33.1` / PowerShell `1.18.5` / 规则集 `1.18.6`）。性能基准见 [performance.md](performance.md)。
- 2026-11-29（本次闭环）：迁移已完成任务（REQ-1~10、PROP-1~18、历史进度节点）至 `docs/tasks-done.md`；重评 BUG-1~5 优先级（BUG-5 由 P2 上调 P1——归档覆盖应用目录且缺 SHA256 / zip-slip 防护属供应链风险面）；逐项修复并即时更新状态，全部迁出至归档；同步版本至 v1.33.1 与 CI 发布 sidecar。
- 已知非任务缺陷：`app/assets/.stignore` 打包副本为 v1.18.5/329 条，与根 `.stignore`（v1.18.6/328 条）不一致（差异仅 `//Version`/`//Updated` 头与 `**/.sync/` 一条规则）。属规则集同步事项，不纳入本清单。

## 剩余任务（已采纳待办）

**无。** 所有已完成任务（含 BUG-1~5 的编号、优先级重评、修复方案与完成版本）已归档于 [tasks-done.md](tasks-done.md)。

> 新增任务一律写入本节；完成后迁出至 [tasks-done.md](tasks-done.md)，禁止在其他文档维护第二份待办。

## 版本说明
- Flutter 桌面版：v1.33.1（pubspec `1.33.1+6`、`AppState.version`）
- PowerShell 遗留版：v1.18.5（独立演进）
- 规则集 `.stignore`：v1.18.6（独立版本，`Updated` 2026-11-19 为规则集修订日，328 条；打包副本不一致见上方「已知非任务缺陷」）
