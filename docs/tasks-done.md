# 已完成任务归档（Completed Tasks Archive）

> 本文件是 `docs/tasks.md`（任务单一来源）的**已完成条目归档**。
> 约定：
> ① 仅收录已完成并复核的任务，保留原始编号、优先级、现状 / 预期成果与完成版本；
> ② 本归档不维护待办状态，不得在此新增未完成项（新增任务一律写入 `docs/tasks.md`）；
> ③ 完整里程碑与变更记录另见 `CHANGELOG.md` 与 `docs/project.md` §7。
> 最近迁移：2026-11-29（REQ-1~10、PROP-1~18 及历史进度节点自 `docs/tasks.md` 迁入；BUG-1~5 修复完成后迁入）。

## 代码审查缺陷（BUG-1 ~ BUG-5 · 2026-11-29 全部修复 v1.33.1）

> 2026-11-19 代码审查发现，均为实现与既有规格 / 契约的偏差。2026-11-29 重新评估优先级（BUG-5 由 P2 上调 P1：归档解压覆盖应用目录且缺 SHA256 / zip-slip 防护，属供应链投毒风险面），逐项修复并补充回归测试后迁入本归档。

- **BUG-1（P1 · Apply 异常时界面锁死 · ✅ 已修复 v1.33.1）**
  - 现状：`state/apply_flow.dart` 的 `apply()` 缺整体 `try/finally`；清单重写（约 :142）与合规重算（约 :160）抛异常时 `finish()` 不执行，`isBusy` 永久为 `true`。
  - 建议：主体包 `try/catch/finally`，保底 `finish()`。
  - 修复：拆出 `_applyBody()`，由 `apply()` 以 `try/finally` 包裹并统一 `finish()`；未预期异常写失败状态行 + `error` 日志。回归用例：`apply releases the busy flag when compliance refresh throws`。
- **BUG-2（P1 · 清单重写违背 force 契约 · ✅ 已修复 v1.33.1）**
  - 现状：`state/apply_flow.dart:129-144` 只要非预览且发生替换/错误就重写清单剔除不存在路径，**不检查 `force`**，且发生在 `result.cancelled` 判定之前（`applier.dart:126-133` 的 force 分支仅记 `cleanedStale` 计数）。与规格「仅 force 清理失效路径」及「停止后不再写入」冲突。
  - 建议：依 `result.cleaned`/force 判定，并将取消判定上移。
  - 修复：`result.cancelled` 判定上移至任何写盘之前；清单重写条件收紧为 `!preview && force && result.cleaned > 0`。回归用例：`apply never rewrites the manifest without force`。
- **BUG-3（P1 · 坏文件中断整批 Apply · ✅ 已修复 v1.33.1）**
  - 现状：`services/applier.dart:135` 的目标文件 `readAsString()` 在 `try` 外，单个编码非法/被占用文件会冒泡终止整批。
  - 建议：纳入逐文件 try/catch，失败记 `errors++` 并继续。
  - 修复：读取 / 解码纳入逐文件 `try ... on Object catch`，坏文件记 `errors++` 并继续下一路径（覆盖 `FormatException` 与 `FileSystemException`）。回归用例：`applyRules counts a bad file and continues the batch`。
- **BUG-4（P1 · 备份恢复可能删错文件 · ✅ 已修复 v1.33.1）**
  - 现状：`services/backup_manager.dart:57-68` 先轮转备份再复制待恢复文件，若目标备份恰在轮转范围内会被先删。
  - 建议：先校验并恢复、最后轮转，且轮转排除该备份。
  - 修复：`restore()` 先校验源备份存在并读入内存，再备份当前目标、写回恢复内容，最后调用 `limitBackups(..., excludePath:)` 轮转并永久保留源备份；`limitBackups` 新增 `excludePath` 可选参数。回归用例：`restore preserves the source backup when rotation would evict it`、`restore rejects a missing source backup`。
- **BUG-5（P1 · 更新归档无完整性校验 · ✅ 已修复 v1.33.1；2026-11-29 由 P2 上调）**
  - 现状：`services/updater_script.dart:67` 的 `Expand-Archive -Force` 覆盖应用目录，下载仅校验 zip 魔数与大小上限，无 SHA256/签名与 zip-slip 显式防护。
  - 建议：校验发布方 SHA256 并检查条目路径。
  - 修复：① CI 发布 `<archive>.zip.sha256` sidecar（`ci.yml` release 作业）；② 客户端 `fetchReleaseChecksum` 拉取并用 `sha256OfFile` 流式比对，不符即删除归档并中止安装，PowerShell 助手脚本再次 `Get-FileHash` 复核；③ `zipSlipGuard` 用 .NET `ZipFile.OpenRead` 枚举条目，拒绝绝对路径 / 盘符 / `..` / 越界解析路径后再解压。回归用例：`checksum helpers parse only valid SHA256 digests`、`buildUpdaterScript verifies SHA256 and guards against zip-slip`、`verifyArchive accepts a matching digest and rejects a mismatch`、`UpdateInstaller aborts on a publisher SHA256 mismatch`、`UpdateInstaller installs when publisher SHA256 matches`。

## 原始需求（REQ-1 ~ REQ-10 · 全部完成）

- 原始需求 REQ-1 ~ REQ-10 全部完成，无已知功能缺口：扫描（含映射网络盘 / UNC 路径，v1.26.0）、应用（SHA-256 比对 + 写前备份 + ≤3 轮转 + 应用阶段可停止）、中英双语 / 明暗主题、窗口几何记忆、忽略清单在线更新、应用前确认 + 扫描实时状态行、应用更新检查（含一键下载安装）、窗口拖拽填入。
- 功能清单（逐项已实现）：扫描 / 应用 / 备份轮转 / 中英双语 / 明暗主题 / 扫描清单 manifest / 窗口记忆 / 忽略规则集在线更新 / 应用确认与停止 / 扫描实时状态行 / 应用更新检查 / 窗口拖拽填入 / 一键下载并安装更新。
- 完整规格见 `docs/specs/stignore-gui-flutter/spec.md`；实现细节与版本沿革见 `docs/project.md` §7 与 `CHANGELOG.md`。

## 评估中建议 / Backlog（PROP-1 ~ PROP-18 · 全部完成）

> 本清单自 `docs/specs/stignore-gui-flutter/spec.md`「改进建议（评估中）」迁移并集中维护（v1.28.5）。
> 18 条建议现已全部实现并移出任务清单，无剩余 Backlog：
> PROP-9/6/12/10（v1.29.0）+ PROP-8/11/13（v1.30.0）+ PROP-4/5/7（v1.31.0）
> + PROP-1/2/3（v1.32.0）+ PROP-14/15/16/17/18（v1.33.0）。

（PROP-1 ~ PROP-13 已实现并移出，历史见 `CHANGELOG.md` 与 `docs/project.md` §7。）

### 新增评估建议（2026-10-01 代码审查补充，PROP-14~18 · 已实现 v1.33.0）

- **PROP-14（优先级 P1 · 应用后状态一致性 · ✅ 已实现 v1.33.0）**
  - 现状：`apply()` 完成后未重算 `_compliance`、也未刷新 `results`；仅 `scan()` 后调用 `_computeCompliance()`，故应用后「待应用/已符合」计数与结果行首 ✓/✗ 停留于应用前。
  - 预期成果：Apply 成功（非预览、非取消）后自动重算合规并刷新结果列表，UI 即时显示「全部已符合」，`needsApplyCount`/`compliantCount` 准确。
- **PROP-15（优先级 P2 · 跨平台窗口几何记忆 · ✅ 已实现 v1.33.0）**
  - 现状：`window_bounds_service` 仅 Windows（ffi `user32`），macOS/Linux 启动时不恢复窗口位置/尺寸。
  - 预期成果：抽象窗口边界存取；非 Windows 平台以 `window_manager` 等方案记忆几何，或于 UI/文档明确标注「仅 Windows 记忆窗口」，避免误用。
- **PROP-16（优先级 P1 · 失败状态行透出 · ✅ 已实现 v1.33.0）**
  - 现状：`scan()`/`apply()` 异常仅写日志；`finish()`（`progress_state.dart:65`）不清 `status`，状态行仍显示上一步文案（如「准备中…」），无日志场景难定位失败；`apply()` 中 `applyRules` 未 try-catch，异常直接冒泡至全局 onError。
  - 预期成果：根目录不存在、清单损坏、规则读取失败、`applyRules` 异常等关键路径捕获后于状态行显示失败文案（`loc.t('failed')` + 摘要）并记 `error` 级日志，与成功路径状态一致；`apply()` 对 `applyRules` 就地 try-catch。
- **PROP-17（优先级 P2 · 日志持久化/导出 · ✅ 已实现 v1.33.0）**
  - 现状：`log_state` 仅内存环缓冲（maxLogEntries 1000），应用关闭即丢失，无文件导出（仅「复制全部」）。
  - 预期成果：提供「导出日志为文件」入口（落盘到应用数据目录或用户选定路径）便于离线排障；可选持久化最近一次运行日志。
- **PROP-18（优先级 P2 · PowerShell 遗留版功能对账 · ✅ 已实现 v1.33.0）**
  - 现状：遗留 `SyncthingIgnoreGUI.ps1`（v1.18.5）与 Flutter 主实现功能边界未成文，用户易误用旧版缺失能力。
  - 预期成果：产出功能对账清单（逐项标注 Flutter 具备 / ps1 具备 / 差异），并在 README 与 ps1 头部明确废弃状态与使用边界。

## 历史进度节点（原 `docs/tasks.md`「进度状态」逐条迁移）

- 2026-10-01：首批 PROP-9/6/12/10（v1.29.0）+ 第二批 PROP-8/11/13（v1.30.0）+ 第三批 PROP-4/5/7（v1.31.0）+ 第四批 PROP-1/2/3（v1.32.0）已实现；所有 Backlog 项完成，任务清单为单一来源。
- 2026-10-01：功能正常化——清理 PROP-2 新增文件 4 个 lint info（`flutter analyze` 零问题），修复设置对话框 `RenderFlex` 溢出（`widget_test` 语言切换用例恢复 90/90）；版本展示位同步至 v1.32.1。
- 2026-10-01：质量门禁修复——补齐 `backup_manager` / `backup_state` / `results_view_state` / `pickers_state` / `preferences_state` 单测与 results 组件 widget 测试，行覆盖率 72.77% → **81.69%** 越过 ≥80% 门禁；修复 `ResultsListSliver` 在 `SliverList.builder` `itemBuilder` 中误用 `context.select` 的潜在崩溃（结果有数据时触发 provider 断言）；版本展示位同步至 v1.32.2。
- 2026-10-01：代码审查补充 Backlog——新增 PROP-14（应用后刷新合规/结果）、PROP-15（跨平台窗口几何记忆）、PROP-16（失败状态行透出）、PROP-17（日志持久化/导出）、PROP-18（PowerShell 遗留版功能对账），均含优先级与预期成果；版本展示位同步至 v1.32.3。
- 2026-10-01：采纳并实现 PROP-14~18 全部 5 项（v1.33.0），`flutter analyze` 零告警、`flutter test` 116/116 通过；版本展示位同步至 v1.33.0。
- 2026-10-01（核对完成）：复核 `flutter analyze` 零告警、`flutter test` 116/116 通过、行覆盖率维持 ≥80% 门禁；PROP-14~18 实现经代码与 `docs/feature-comparison.md` 对账确认有效；`project.md`/`spec.md` 状态段同步修正（版本 v1.33.0、PROP 全部已实现）。

## 质量基线（历史实测值）

- `flutter analyze` 零告警；`flutter test` 全量 **116/116** 通过（`lib/` 29 个单元测试文件）。
- 行覆盖率实测 **80.56%（1314/1631）**，满足 CI **≥80%** 门禁；性能基准与实测数据见 [performance.md](performance.md)。
- 版本三轨一致（历史快照）：Flutter `1.33.0` / PowerShell `1.18.5` / 规则集 `1.18.6`；当前版本以 `docs/tasks.md`「进度状态」为准。

## 版本说明（历史快照）

- Flutter 桌面版：v1.33.0（发布版本，pubspec `1.33.0+5`、`AppState.version`）。
- PowerShell 遗留版：v1.18.5（独立演进）。
- 规则集 `.stignore`：v1.18.6（独立版本，`Updated` 2026-11-19 为规则集修订日，328 条；注：`app/assets/.stignore` 打包副本仍为 v1.18.5/329 条，与根不一致，为待同步的已知缺陷——两处内容差异仅 `//Version`/`//Updated` 头与 `**/.sync/` 一条规则）。
