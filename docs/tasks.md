# 任务清单（单一来源 · Single Source of Truth）

> 本文件是项目**所有未完成任务记录的唯一来源**。其他文档（`docs/specs/stignore-gui-flutter/spec.md`、`docs/project.md`）仅作引用，不得重复维护任务内容，避免多处漂移。
> 约定：
> ① **剩余任务** = 已采纳、尚未完成的开发项；每完成一项即就地更新状态；
> ② **已完成任务** 一律迁出本文件，完整归档于 [tasks-done.md](tasks-done.md)（保留编号、优先级、现状 / 预期成果与完成版本）；
> ③ 本文件仅维护当前状态，历史里程碑见 `CHANGELOG.md` 与 `docs/project.md` §7。
> **本次更新时间戳：2026-11-29 16:51（+0800）** — 迁移已完成任务、重新评估剩余项优先级与状态、启动 BUG-1~5 修复。

## 进度状态（2026-11-29 核对）

- 原始需求 REQ-1 ~ REQ-10 全部完成，无已知功能缺口；18 条评估建议（PROP-1~18）全部实现并移出，无 Backlog。完整归档见 [tasks-done.md](tasks-done.md)。
- 健康度：`flutter analyze` 零告警；`flutter test` 全量 **116/116** 通过（`lib/` 29 个单元测试文件）；行覆盖率实测 **80.56%（1314/1631）**，满足 CI **≥80%** 门禁；版本三轨（Flutter `1.33.0` / PowerShell `1.18.5` / 规则集 `1.18.6`）。性能基准见 [performance.md](performance.md)。
- 2026-11-29（本次更新）：完成已完成任务迁移（`docs/tasks-done.md`）；对 2026-11-19 代码审查发现的 5 项缺陷重新评估优先级与状态（BUG-5 由 P2 上调 **P1**——归档解压覆盖应用目录，缺 SHA256 与 zip-slip 防护属供应链投毒风险面；其余 BUG-1~4 维持 P1）；逐项修复并即时更新状态。
- 已知非任务缺陷：`app/assets/.stignore` 打包副本为 v1.18.5/329 条，与根 `.stignore`（v1.18.6/328 条）不一致（差异仅 `//Version`/`//Updated` 头与 `**/.sync/` 一条规则）。属规则集同步事项，不纳入本清单。

## 剩余任务（已采纳待办）

> 2026-11-19 代码审查发现的 5 项缺陷，均为实现与既有规格 / 契约的偏差。状态随修复进度即时更新；完成后迁出至 [tasks-done.md](tasks-done.md)。

### 代码审查缺陷（2026-11-19 发现，2026-11-29 重评并推进）

- **BUG-1（P1 · 待修复）Apply 异常时界面锁死**：`state/apply_flow.dart` 的 `apply()` 缺整体 `try/finally`；清单重写（约 :142）与合规重算（约 :160）抛异常时 `finish()` 不执行，`isBusy` 永久为 `true`。建议主体包 `try/catch/finally`，保底 `finish()`。
- **BUG-2（P1 · 待修复）清单重写违背 force 契约**：`state/apply_flow.dart:129-144` 只要非预览且发生替换/错误就重写清单剔除不存在路径，**不检查 `force`**，且发生在 `result.cancelled` 判定之前（`applier.dart:126-133` 的 force 分支仅记 `cleanedStale` 计数）。与规格「仅 force 清理失效路径」及「停止后不再写入」冲突。建议依 `result.cleaned`/force 判定，并将取消判定上移。
- **BUG-3（P1 · 待修复）坏文件中断整批 Apply**：`services/applier.dart:135` 的目标文件 `readAsString()` 在 `try` 外，单个编码非法/被占用文件会冒泡终止整批。建议纳入逐文件 try/catch，失败记 `errors++` 并继续。
- **BUG-4（P1 · 待修复）备份恢复可能删错文件**：`services/backup_manager.dart:57-68` 先轮转备份再复制待恢复文件，若目标备份恰在轮转范围内会被先删。建议先校验并恢复、最后轮转，且轮转排除该备份。
- **BUG-5（P1 · 待修复 · 2026-11-29 由 P2 上调）更新归档无完整性校验**：`services/updater_script.dart:67` 的 `Expand-Archive -Force` 覆盖应用目录，下载仅校验 zip 魔数与大小上限，无 SHA256/签名与 zip-slip 显式防护。建议校验发布方 SHA256 并检查条目路径。

> 历史：所有已采纳功能任务（REQ-1~10、PROP-1~18）均已完成并归档于 [tasks-done.md](tasks-done.md)。完整规格与历史见 `CHANGELOG.md`、`docs/project.md` §7。

## 版本说明
- Flutter 桌面版：v1.33.0（pubspec `1.33.0+5`、`AppState.version`）
- PowerShell 遗留版：v1.18.5（独立演进）
- 规则集 `.stignore`：v1.18.6（独立版本，`Updated` 2026-11-19 为规则集修订日，328 条；打包副本不一致见上方「已知非任务缺陷」）
