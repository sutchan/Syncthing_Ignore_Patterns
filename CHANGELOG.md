# 变更日志 (Changelog)

> 本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/) `MAJOR.MINOR.PATCH`；文档/配置类变更默认升级 `PATCH`，新功能升级 `MINOR`。
> 版本号同步位置：主实现（Flutter）以 `app/pubspec.yaml` `version:` 与 `app/lib/state/app_state.dart` `AppState.version` 为单一来源，并同步 `README.md` / `README_EN.md` 徽章；遗留 PowerShell 版（`SyncthingIgnoreGUI.ps1` 头 `//Version` / `$ScriptVersion`）与规则集（`.stignore` 头 `//Version`）独立演进。

---

## [v1.33.1] - 2026-11-29

### 修复
- fix(BUG-1): `apply()` 改 `try/finally` 统一收尾，清单重写 / 合规重算异常不再令 `isBusy` 永久锁死；未预期异常写入失败状态行 + `error` 日志
- fix(BUG-2): 停止判定上移至任何写盘前；清单重写收紧为仅 force 且确有失效路径清理时执行，遵守「仅 force 清理失效路径」契约
- fix(BUG-3): 目标文件读取纳入逐文件 try/catch，单个编码非法 / 被占用文件记 `errors++` 并继续，不再中断整批 Apply
- fix(BUG-4): 备份恢复先校验并读取源备份、最后轮转，且 `limitBackups` 新增 `excludePath` 排除源备份，避免轮转误删待恢复文件
- fix(BUG-5, P2→P1): 一键更新增加发布方 SHA256 校验（CI 发布 `.zip.sha256` sidecar，客户端流式比对 + PowerShell 助手二次复核）与 zip-slip 条目路径防护，拒绝绝对路径 / 盘符 / `..` / 越界解压

### 杂项
- docs: 迁移已完成任务至 `docs/tasks-done.md`；`docs/tasks.md` 仅维护未完成项，标注 2026-11-29 更新时间戳；BUG-1~5 修复条目完整归档
- chore: 同步版本至 v1.33.1（VERSION / pubspec `1.33.1+6` / `AppState.version` / `manifest.dart` 示例 / README 中英徽章 / project.md / tasks.md / spec.md）
- test: 新增 10 项回归用例；`flutter analyze` 零告警、`flutter test` 126/126 通过、行覆盖率 80.40%（1358/1689）满足 ≥80% 门禁
- docs（不升版本）: 新增 `docs/project.md` §11「配置与接口参考」——集中列出安装/构建命令、`settings.json`/`stignore-paths.json` 字段、规则集来源优先级、MethodChannel `syncthing_ignore_gui/drop` 与 5 个 HTTP 端点、快捷键与发布资产（含 `.zip.sha256` sidecar）；README 中英增「深入阅读」索引指向该节与任务/归档/规格文档；校准测试文件数为 31 单元 + 2 集成（BUG-1~5 回归新增 `applier_badfile_test`/`release_checksum_test`）。同步安全策略中 BUG-5 修复后的 SHA256/zip-slip 防护说明，替换原"无完整性校验短板"表述

---

## [v1.33.0] - 2026-10-01

### 新功能
- feat(PROP-14): 应用成功后自动重算合规并刷新结果列表，UI 即时显示「全部已符合」
- feat(PROP-16): 扫描 / 应用关键路径异常时于状态行透出失败文案 + `error` 日志；`applyRules` 就地 try-catch
- feat(PROP-15): 设置对话框标注窗口几何记忆仅支持 Windows（跨平台限制透明化）
- feat(PROP-17): 新增日志导出为文件入口（临时目录时间戳文件，便于离线排障）
- feat(PROP-18): 新增 Flutter 版与 PowerShell 遗留版功能对账文档，README 与 ps1 头部明确废弃状态与使用边界

### 杂项
- chore: 同步版本至 v1.33.0（VERSION / pubspec `1.33.0+5` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）
- docs（2026-11-19 口径校准，不升版本）: 规则集版本/条数/修订日统一至 HEAD 根 `.stignore` 权威值 `v1.18.6` / 328 条 / `Updated 2026-11-19`（README 中英徽章与正文、project.md、tasks.md、feature-comparison.md、CONTRIBUTING.md）；测试口径统一为 `flutter test` 116/116、29 单元 + 2 集成文件、行覆盖率实测 80.56%（1314/1631）（project.md §3/§9.3、tasks.md）；修正 `.github/` 文档失效的 `openspec/` 路径为 `docs/`、补齐 Flutter 主实现版本同步位与双轨版本查询命令。注：`app/assets/.stignore` 打包副本仍为 v1.18.5/329 条，与根不同步，作为已知缺陷标注，未改动任何 `.stignore` 文件。
- docs（2026-11-19 文档-代码事实复核，不升版本）: 修正 `SECURITY.md`（三轨版本支持、三项用户主动联网行为、移除"纯本地不联网"错误表述、更新归档无 SHA256 校验的已知短板）；修正 `feature-comparison.md`（PowerShell 版明暗主题与窗口拖拽实际均支持）；修正文档失效路径（`spec.md`/`project.md` 的 `window_bounds.dart`→`window_bounds_service.dart`、`performance.md` 布局基准测试路径补 `ui/`）；`perf_layout_bench_test` 新增版本标注 v1.28.3→v1.28.1；`project.md` 术语表规则集"一致"改为指向已知缺陷；`tasks.md` 登记代码审查发现的 5 项待修缺陷（BUG-1~5，4×P1 + 1×P2）。

---

## [v1.32.4] - 2026-10-01

### 文档
- docs: 重构 `docs/project.md`——新增「术语与优先级约定」、标注各节适用范围（PowerShell 遗留版 / Flutter 主实现）、统一「忽略规则集 / 扫描清单」术语、校准测试文件数（30 个：28 单元 + 2 集成）、§7 补 v1.32.2/v1.32.3 条目、§9.4 更新至 PROP-14~18
- docs: 精简 `.codebuddy/memory/MEMORY.md`——按主题归类、去冗余、标时效
- docs: 修正 README 中文第 21 类漏列 `.kilocode/`（与英文及 `.stignore` 一致）；`spec.md` 状态段更新至当前版本
- chore: 同步版本至 v1.32.4（VERSION / pubspec `1.32.4+4` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.32.3] - 2026-10-01

### 杂项
- chore: 任务清单补充 Backlog——代码审查新增 PROP-14（应用后刷新合规/结果）、PROP-15（跨平台窗口几何记忆）、PROP-16（失败状态行透出）、PROP-17（日志持久化/导出）、PROP-18（PowerShell 遗留版功能对账），均含优先级与预期成果
- chore: 同步版本至 v1.32.3（VERSION / pubspec `1.32.3+3` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.32.2] - 2026-10-01

### 修复
- fix: 修复 `ResultsListSliver` 在 `SliverList.builder` 的 `itemBuilder` 中误用 `context.select` 导致的潜在崩溃——结果列表有数据时触发 provider 断言（`widget is! SliverWithKeepAliveWidget`）；将选中态读取移入 `_ResultsRow.build` 自身上下文

### 测试
- test: 补齐 `backup_manager` / `backup_state` / `results_view_state` / `pickers_state` / `preferences_state` 单测与 results 组件（`results_filter` / `results_list`）widget 测试；行覆盖率 72.77% → 81.69%，满足 CI ≥80% 门禁

### 杂项
- chore: 同步版本至 v1.32.2（VERSION / pubspec `1.32.2+2` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）；校正 project.md §9.3 文档漂移（语言切换用例 90/90、覆盖率实测值）

## [v1.32.1] - 2026-10-01

### CI
- ci: 完善 CI/CD 工作流——拆出 `lint`/`test-unit`/`e2e`/`build`/`commitlint` 作业（PR 提交信息 Conventional Commits 校验、单元测试 + 行覆盖率 ≥80% 门禁、集成/端到端测试 `integration_test`、构建产物目录暂存）；`release` 作业为归档附 SHA256 + commit SHA + SLSA 构建来源证明（`actions/attest-build-provenance`），说明取自 CHANGELOG 对应小节；GitHub Release 仅上传 `SyncthingIgnoreGUI-vX.Y.Z-windows-x64.zip` 与 `.stignore` 规则集，可重复且可追溯

### 测试
- test: 新增 `app/integration_test/`——`services_integration_test`（服务级端到端：扫描临时工程 → 应用内置标准规则，验证磁盘文件被改写）与 `app_smoke_test`（应用冒烟：启动真实 app 验证首帧渲染 MaterialApp，无显示环境自动跳过）；`pubspec` 增 `integration_test` 依赖

### 杂项
- chore: 同步版本至 v1.32.1（VERSION / pubspec `1.32.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

### 修复
- fix: 修复设置对话框内容溢出——`content` 包裹 `SingleChildScrollView`，受限于小视口时不再 `RenderFlex overflowed`，`widget_test` 语言切换用例恢复通过
- style: 清理 PROP-2 新增文件 4 个 lint info（`results_view_state` for 循环缺花括号、`home_page` 多余 `const`、`results_filter` 跨 `await` 使用 `context` 改用提前捕获的 `ScaffoldMessenger`），`flutter analyze` 零问题

## [v1.32.0] - 2026-10-01

### 功能
- feat: 收官增强（评估中建议第四批）——PROP-1 扫描真正可取消（`scanner.scanRoots` 增 `isCancelled`，`scan_flow` 派发前判定并即时反馈「已取消」）；PROP-2 结果列表增强（搜索框 + 计数 + ±合规筛选 + 类型筛选 + 行右键复制路径 + 多选后「打开所在文件夹」「导出选中路径」，新增 `ResultsViewState` 拆分 `results_list`/`results_filter`）；PROP-3 多扫描根（`pickers_state` 维护 `rootPaths`/`addRoot`，逗号/换行/「+」/拖拽追加，`scan_flow._resolveRoots` 展开多根）。

### 杂项
- chore: 同步版本至 v1.32.0（VERSION / pubspec `1.32.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.31.0] - 2026-10-01

### 功能
- feat: 增量增强（评估中建议第三批）——PROP-4 备份管理 UI（新增 `backup_manager`/`backup_state`/`backup_dialog`，列出/恢复/删除 `.stignore.bak.*` 并自身再备份以保证可逆）；PROP-5 应用前预检（扫描后按 SHA 比对生效清单，结果列表 ✓✗ 标记 + 待应用/已符合计数）；PROP-7 启动自动检查更新（设置项默认关，复用 `checkAppUpdate`/`checkRulesetUpdate`）。

### 杂项
- chore: 同步版本至 v1.31.0（VERSION / pubspec `1.31.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.30.0] - 2026-10-01

### 功能
- feat: 增量增强（评估中建议第二批）——PROP-8 扫描默认值持久化（深度 / 跳大目录 / 每目录文件数 / 备份默认，写入 `SettingsStore` 并启动时载入）；PROP-11 规则更新变更摘要（`ruleset_card` 展示新增 / 移除规则数）；PROP-13 扫描进度 ETA（多根时按已用时间估算剩余）

### 杂项
- chore: 同步版本至 v1.30.0（VERSION / pubspec `1.30.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.29.1] - 2026-10-01

### 修复
- ci: 修复 `validate` 作业「文档与变更日志引用当前版本」步骤的 PowerShell 语法错误（误用反斜杠+反引号转义致字符串未闭合引发 ParserError），并将 `-like` 改为 `.Contains()` 避免 `## [vX]` 被当作通配符字符集而误判版本引用缺失

## [v1.29.0] - 2026-10-01

### 功能
- feat: 增量增强（评估中建议首批）——PROP-9 主容器语义化 id（`home_page` body 加 `Key('main-content')`）；PROP-6 清单「打开」按钮（复用 i18n `open`）；PROP-12 日志「复制全部」按钮（新增 i18n `copyAll`/`copied`）；PROP-10 全局快捷键 `Ctrl/Cmd+S` 扫描、`Ctrl/Cmd+A` 应用、`Delete` 清空日志（`Focus.onKeyEvent`，文本输入不受影响）

### 杂项
- chore: 同步版本至 v1.29.0（VERSION / pubspec `1.29.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.28.7] - 2026-10-01

### 重构
- refactor: 优化目录结构——`services/window_bounds.dart` 重命名为 `window_bounds_service.dart`（与测试名对齐，消除跨层同名）；测试目录镜像 `lib/` 分层（models/services/state/ui）

### 文档
- docs: 归档遗留规范至 `docs/specs/legacy/stignore-gui/spec.md`；README 新增双轨说明；`project.md` 补工具目录约定

### 杂项
- chore: 同步版本至 v1.28.7（VERSION / pubspec `1.28.7+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.28.6] - 2026-09-30

### 修复
- fix: 加固 JSON 解析与启动错误边界——损坏清单不再引发 `TypeError` 致窗口不显示（`manifest.dart` 防御性 `fromJson`、`scan_flow`/`apply_flow` 解析兜底、`main` 启动期捕获 `Object` 而非仅 `Exception`）
- fix: 闭环发布版本路径穿越风险——新增 `version_util.isValidVersion`（`^[0-9]+(\.[0-9]+)*$`），发布标签/安装版本经校验后再注入下载 URL 与归档路径（`app_update`/`update_installer`）

### 性能
- perf: 根组件精准订阅（`app.dart` 由 `watch` 改 `select`），应用重写清单时改用异步 `exists` 避免 UI 线程同步 I/O

### 重构
- refactor: 拆分超 200 行模块——`i18n_strings`→`i18n_en`/`i18n_zh`、`update_installer`→`updater_script`、`applier_test`→`applier_backup_test`；新增 `version_util`
- test: 新增版本消毒与备份隔离单测；全量 **90/90** 通过（`flutter analyze` 零告警）

### 文档
- chore: 同步版本至 v1.28.6（VERSION / pubspec `1.28.6+1` / `AppState.version` / `manifest.dart 示例` / README 徽章 / project.md / tasks.md）

## [v1.28.5] - 2026-09-30

### CI
- ci: 完善 CI/CD 工作流——validate 作业新增文档与 CHANGELOG 当前版本引用检查（防版本漂移，覆盖 `tasks.md`/`project.md` 全部当前版本展示位）；release 作业为归档附 SHA256 校验和并同时发布 `.stignore` 规则集资产

### 文档
- docs: 将 `docs/development-tasks.md` 重命名为 `docs/tasks.md`（用途不变：记录剩余 / 未完成任务），并更新 `docs/specs/stignore-gui-flutter/spec.md` 与 `docs/project.md` 中指向该清单的链接
- docs: 任务记录集中化——将 `spec.md`「改进建议（评估中）」PROP-1~13 整体迁移至 `tasks.md`「评估中建议（Backlog）」，`spec.md` 改为仅保留指针；确立 `tasks.md` 为项目所有任务记录的唯一来源（Single Source of Truth）
- chore: 同步版本至 v1.28.5（VERSION / pubspec `1.28.5+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.28.3] - 2026-09-30

### 文档
- docs: 校正 `docs/project.md` §9.3 与 `development-tasks.md` 当前行覆盖率至真实测量值——`flutter test --coverage` 实算 956/1122 = 85.20%（v1.28.2 新增错误边界代码约 4 行未覆盖，分母 1118→1122；用例数仍为 88/88）；20 个测试文件不变
- docs: 补全 `spec.md` 里程碑至 v1.28.2，并补 `CHANGELOG.md` 与 `project.md` §7 自 v1.27.0 起缺失的发布日期（均为 2026-09-30）
- chore: 同步版本至 v1.28.3（VERSION / pubspec `1.28.3+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- 无代码/行为改动，仅文档与版本号同步

## [v1.28.2] - 2026-09-30

### 修复
- fix(app): 修复构建后启动"有进程但无窗口"——全局错误边界 `PlatformDispatcher.instance.onError` 返回 `true` 会压制 Flutter 错误界面，任何构建/首帧/初始化异常（如内置 `.stignore` 规则集经 `rootBundle` 加载失败）被静默吞掉后 `runApp` 不执行或首帧错误无界面，只剩原生空窗口；改为返回 `false` 让 Flutter 始终显示可见错误界面，并对内置规则加载失败兜底（不再冒泡中断）、初始化即便失败也保证 `runApp` 执行

### 说明
- 无生产行为/功能变更；仅修复启动可见性与健壮性
- chore: 同步版本至 v1.28.2（VERSION / pubspec `1.28.2+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.28.1] - 2026-09-30

### 文档
- docs(app): 新增 `docs/performance.md` 性能基准报告——以可复现脚本实测 v1.28.0 三项优化的前后对比：日志追加 50,000 次由 52.0s 降至 0.75s（约 69×，保留量 50× 更少）、20 万条结果内存保留降 40×、loopback 顺序请求 1.95× 且新建 TCP 连接 100→2、首帧离屏行构建 42→14；含环境、复现命令与测量口径说明

### 测试
- test(app): 新增 `test/perf_layout_bench_test.dart`（2 用例）——以固定行高夹具计数首帧构建行数，量化嵌套定高 `ListView` 与 Sliver 布局差异，并作为"离屏行不构建"的性能回归守卫
- chore(app): 新增 `tool/perf_benchmark.dart` 纯 Dart 基准脚本（缓冲策略 + HTTP 连接复用，`dart run tool/perf_benchmark.dart`）
- test(app): `flutter test` 88/88 通过，`flutter analyze` 零告警；`lib/` 行覆盖率 85.51%（956/1118），CI 门禁 ≥80% 不变

### 说明
- 无生产行为变更（REQ-1~REQ-10 保持稳定）；仅新增基准、文档与回归守卫
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- chore: 同步版本至 v1.28.1（VERSION / pubspec `1.28.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.28.0] - 2026-09-30

### 性能
- perf(app): 进程级共享 `HttpClient`——新增 `services/http_client.dart` 提供带连接池的单一客户端（15s 连接超时 / 30s 空闲保活）；规则集更新检查、应用更新检查与安装包下载三处网络调用改用该共享实例，移除每请求新建并立即关闭客户端的重复 TCP/TLS 握手
- perf(app): 日志与扫描结果环形缓冲——`LogState` 日志上限 1000 条（`maxLogEntries`）、`ProgressState` 结果上限 5000 条（`maxResultEntries`），超限时自动逐出最旧条目，防止超大型同步目录扫描后内存无界增长
- perf(app): 主界面改 `CustomScrollView` + Sliver 单滚动结构——表单收为单个 `SliverToBoxAdapter` 急切构建，结果/日志列表改造为懒加载 `SliverList.builder`（`results_list.dart` / `log_list.dart`），替换原先"单滚动视图内嵌两个定高 `ListView`"导致全部行组件一次性构建的嵌套视口结构；长列表行仅在滚入视口时构建，并共享同一滚动位置

### 测试与质量
- test(app): 新增 2 个缓冲上限用例——日志保留最新 1000 条、结果保留最新 5000 条，断言最旧条目被逐出且最新条目保留；适配 Sliver 布局修正 Apply 部件测试的离屏按钮定位（以用户拖拽手势滚动替代 `ensureVisible`）
- test(app): `flutter test` 86/86 通过，`flutter analyze` 零告警；`lib/` 行覆盖率 85.51%（956/1118），CI 门禁 ≥80% 不变

### 说明
- 对外行为契约不变（REQ-1~REQ-10 保持稳定），仅网络连接复用、内存上限与滚动布局调度优化
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- chore: 同步版本至 v1.28.0（VERSION / pubspec `1.28.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.27.1] - 2026-09-30

### 修复
- fix(app): Apply 传给规则写入器的规则源路径修正为 `rulesetPath`（原误传 `manifestPath` 清单 JSON 路径）——该路径用于识别"目标是否就是规则源文件本身"并据此跳过自备份；误传导致身份判断恒为否，当清单记录了正在使用的规则源文件且内容需更新时，会产生多余的 `.stignore.bak.*` 自备份副本，破坏"永不备份规则源自身"契约（对齐 PowerShell 版 `Start-ApplyJob` 行为）

### 测试
- test(app): 新增 2 个回归用例——`applyRules` 服务层契约（目标即源文件时不创建 `.bak`）与 `apply()` flow 接线回归（经可注入 `RulesetStore` 构造"生效规则≠磁盘字节"场景，断言无自备份；旧代码下该用例如期失败）
- test(app): `flutter test` 84/84 通过，`flutter analyze` 零告警；`lib/` 行覆盖率 85.39%（947/1109）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- chore: 同步版本至 v1.27.1（VERSION / pubspec `1.27.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.27.0] - 2026-09-30

### 性能
- perf(app): UI 状态订阅粒度重构——各组件由统一 `context.watch<AppState>()`（任一字段变化都重建整棵页面子树）改为 `context.select` 精准订阅各自渲染的切片；`HomePage` 仅订阅语言，进度条/状态行抽为独立 `_ProgressSection`，扫描与应用期间只有相关叶子组件重建
- perf(app): 日志通知按帧合并——`LogState.log()` 不再每条日志同步触发 `notifyListeners()`，改为每帧至多一次；Apply 数百个文件时，监听组件重建次数由"每个文件数次"降至 ≤60 次/秒（无 binding 的纯单元测试环境自动回退为同步通知）
- perf(app): 启动 I/O 并行化——`main()` 中规则集元数据读取与既有清单加载互不依赖，由顺序 `await` 改为 `Future.wait`；语言偏好仍先恢复，保证清单回填日志的语言正确
- refactor(app): `results` / `logs` 由原地 `clear/add` 变更改为替换为新列表实例，使 `context.select` 的身份比较可可靠感知变化（新增 `ProgressState.replaceResults`）
- refactor(app): `RootField` 移除手动 `addListener` / `removeListener`，改用 `select` 订阅 `rootText` / `manifestPath`，消除监听器泄漏隐患与程序化赋值覆盖用户输入的竞态

### 测试与质量
- test: `flutter test` 82/82 通过，`flutter analyze` 零告警；`lib/` 行覆盖率 85.30%（946/1109），CI 门禁 ≥80% 不变

### 说明
- 对外行为契约不变（REQ-1~REQ-10 保持稳定），仅重建调度、通知时序与启动并行度优化
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- chore: 同步版本至 v1.27.0（VERSION / pubspec `1.27.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.26.2] - 2026-09-27

### 文档
- docs: 校正 `docs/project.md` §9.3 测试/覆盖率数字至真实测量值——用例数 79→82（`flutter test` 82/82 通过）、行覆盖率 85.60%（927/1083）→ 84.90%（933/1099）；19 个测试文件不变
- docs: 同步各文档实时版本引用（README 中英 / `project.md` §3·§9.4·§9.5 示例 / `development-tasks.md`）至 v1.26.2
- chore: 同步版本至 v1.26.2（VERSION / pubspec `1.26.2+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- 无代码/行为改动，仅文档与版本号同步

## [v1.26.1] - 2026-09-25

### 文档
- docs: 更新 `docs/development-tasks.md` 进度状态——核对 REQ-1~REQ-10 全部完成、`flutter test` 82/82 通过、`flutter analyze` 零告警、版本三轨一致；明确 13 条评估中增强建议未列入待办

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）
- chore: 同步版本至 v1.26.1（VERSION / pubspec `1.26.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.26.0] - 2026-09-24

### 功能
- feat(app): 扫描支持局域网路径与映射盘符——空根目录扫描范围从「固定驱动器」扩展为「固定 + 映射网络驱动器（DRIVE_REMOTE）」（`listFixedDrives` 更名 `listScanDrives`）；新增 `normalizeRootPath` 归一化裸盘符 `Z:`→`Z:\`、正斜杠→反斜杠，UNC 路径（如 `\\server\share`）可直接填入根目录；`_resolveRoots` 改用 `FileSystemEntity.isDirectorySync` 校验根目录是否存在（`state/scan_flow.dart`）；根目录标签与输入提示（i18n）同步更新为支持 UNC/映射盘

### 测试
- `platform_io_test`：覆盖 `listScanDrives` 与 `normalizeRootPath`；`scan_flow_test`：新增「文件作为根目录被拒绝」用例

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.25.3] - 2026-09-23

### 文档
- docs: 新增功能与 UI 完善改进建议（`docs/specs/stignore-gui-flutter/spec.md`「改进建议（评估中）」一节），按 P0/P1/P2 分级，覆盖扫描可取消、结果列表增强、多扫描根、备份恢复、预检一致状态、启动自动更新检查等
- chore: 同步版本至 v1.25.3（VERSION / pubspec `1.25.3+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）
- docs: 修正 development-tasks.md 版本说明与 project.md 示例版本引用至 v1.25.3

### 构建
- chore(ci): 发布归档内以产品命名目录 `SyncthingIgnoreGUI/` 为顶层（`.github/workflows/ci.yml` 的 Package release archive 步骤为条目路径加 `APP_NAME` 前缀），解压后文件归入该目录而非散落根目录

## [v1.25.2] - 2026-09-23

### 修复
- fix(app): 修复扫描崩溃——`services/scanner.dart` 的 `scanRoots` 把进度回调闭包与 `Isolate.run` 闭包置于同一作用域，导致不可发送的 `AppState`/`SettingsStore` 上下文被序列化，`scan()` 在真实运行中会抛 `Illegal argument in isolate message: object is unsendable` 并中断扫描。已将 `Isolate.run` 闭包抽到顶层函数 `_scanOneRoot`，使其仅捕获纯参数（v1.25.0 引入，影响 v1.25.0/v1.25.1 的扫描功能）

### 测试
- `flutter analyze` 无问题、`flutter test` **79/79**（此前 `scan_flow_test` 因上述崩溃失败，现已修复）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.25.1] - 2026-09-23

### 变更
- docs: 清理已完成任务并统一文档口径
  - `docs/development-tasks.md`：仅保留未完成任务（当前为空）与「验证边界」，移除状态图例与全部已完成项
  - `docs/project.md`：§8 更名「任务与已知限制」并声明当前无未完成任务；§9.3 测试清单补全为 19 个文件 / 79 用例、覆盖率更新为 85.60%（927/1083）；§3 目录树测试说明改为「19 个测试文件…CI 强制行覆盖率 ≥80%」；§9.4 措辞同步
  - `docs/specs/stignore-gui-flutter/spec.md`：「状态」段措辞与已完成能力清单同步（补拖拽填入、一键更新安装）
  - `README.md` / `README_EN.md`：新增「拖拽填入」「更新」两条特性说明
- chore: 同步版本至 v1.25.1（VERSION / pubspec `1.25.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 说明
- 本次仅文档与版本号变更，**无代码/行为改动**；规则集仍为 1.18.5、PowerShell 遗留版仍为 1.18.5

## [v1.25.0] - 2026-09-23

### 新增
- feat(app): 拖拽填入——Windows runner 通过 `DragAcceptFiles` + `WM_DROPFILES` 接收资源管理器拖放，经 MethodChannel `syncthing_ignore_gui/drop` 转发给 Dart（新增 `services/file_drop.dart` 的 `classifyDrop`，`state/pickers_state.dart` 的 `applyDrop`/`listenForFileDrops`）：文件夹 → 扫描根目录，`.stignore`/`.json` → 清单路径，其余忽略并记日志；runner 链接 `shell32.lib`
- feat(app): 一键下载并安装更新——新增 `services/update_installer.dart`：「关于」对话框发现新版本后提供「下载并安装」，下载 `SyncthingIgnoreGUI-vX-windows-x64.zip`（校验 zip 魔数、200 MiB 上限），生成 PowerShell 助手脚本（等本进程退出 → `Expand-Archive` 覆盖应用目录 → 重启 → 自删）后退出应用；应用目录不可写时明确报错、不改动任何文件

### 变更
- chore: 同步版本至 v1.25.0（VERSION / pubspec `1.25.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 测试
- 新增 `file_drop_test`（落点分类）、`update_installer_test`（资源 URL / zip 魔数 / PowerShell 引号 / 脚本内容 / 下载与非 zip 拒绝 / 安装与只读目录拒绝）及更新安装状态用例
- 本地 `flutter analyze` 无问题、`flutter test` **79/79**；`lib/` 行覆盖率 **85.60%**（927/1083）

### 说明
- 拖放的**原生接收**与自动更新的**替换/重启环节无法在本机验证**（无 MSVC、不实跑 GUI）：仅由 CI 编译 + 本地单测覆盖；替换失败时助手脚本会写入应用目录 `update.log`
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.24.0] - 2026-09-23

### 新增
- feat(app): 应用更新检查——「关于」对话框新增「检查应用更新」按钮，经 GitHub Releases API（`GET .../releases/latest`）读取最新 `tag_name` 与当前版本比较：有更新提示「发现新版本 vX（当前 vY）」并给出「打开下载页」；已最新 / 失败分别提示。新增 `services/app_update.dart`（JSON 解析 + `HttpClient` 下载，15 s 超时 / 1 MiB 上限，**无新增依赖**）、`state/app_update_state.dart`、`ui/about_dialog.dart`（自 `home_page.dart` 抽出）；下载器可注入，测试不触网。**仅检查与提示，不做静默自动安装**

### 变更
- chore(windows): 产物 exe 名与产品名统一——`windows/CMakeLists.txt` 的 `BINARY_NAME` 由 `syncthing_ignore_gui` 改为 `SyncthingIgnoreGUI`；`Runner.rc` 的 `FileDescription`/`InternalName`/`OriginalFilename`/`ProductName` 同步改名，`CompanyName`/`LegalCopyright` 由 `com.example` 占位更正为 `Sut`；`main.cpp` 初始窗口标题改为 `SyncthingIgnoreGUI`
- docs: 补「发布包说明」——README 中英双语新增「运行要求」与「发布包说明」（自带 Flutter AOT 与 VC++ 运行库、包内清单、剔除调试符号），`project.md` §9.2 同步
- chore: 同步版本至 v1.24.0（VERSION / pubspec `1.24.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 测试
- 新增 `app_update_test`（tag 解析 + 本地 `HttpServer` 覆盖 200 / 非 200 / 缺 `tag_name`）、`app_update_state_test`（有新版本 / 已最新 / 失败）与「关于对话框检查更新」部件测试
- 本地 `flutter analyze` 无问题、`flutter test` **64/64**；`lib/` 行覆盖率 **85.67%**（831/970）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.23.2] - 2026-09-23

### 新增
- test(app): 大幅补充测试，行覆盖率由 62.49% 提升至 **83.46%**（747/895），并落地覆盖率门禁
  - 新增 `manifest_test`（模型序列化与容错）、`rules_source_test`（SHA-256 / 自定义路径读取）、`state_mixins_test`（进度 / 选项钳制 / 日志 / 应用状态）、`scan_flow_test`（`scan()` 端到端 + 启动加载清单）、`apply_flow_test`（写入 / 预览 / 缺清单）、`platform_io_test`（驱动器枚举）、`window_bounds_service_test`（几何守卫）、`ruleset_fetch_test`（本地 `HttpServer` 验证下载与错误分支）、`app_paths_test`（用户数据目录）
  - 本地 `flutter test` **55/55** 通过；`lib/` 0% 模块从 7 个降为 1 个（仅 `pickers_state`，依赖 `file_picker` 平台通道）

### 变更
- chore(ci): `build-windows` 覆盖率步骤由「仅输出摘要」改为**门禁**——行覆盖率 `< 80%` 时 `exit 1`，措辞改为 `Coverage check (>= 80% lines)`

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.23.1] - 2026-09-23

### 变更
- chore(ci): 规则集副本一致性检查由「仅告警」改为**阻断**——`validate` 作业在根 `.stignore` 与 `app/assets/.stignore` 不一致时 `exit 1`（此前仅输出 `::warning` 不失败）。两文件当前完全一致（397 行、`//Version: 1.18.5`），规则更新漏同步副本将直接导致 CI 失败
- docs: 新增仓库根 `LICENSE`（MIT，版权 2019-2026 Sut），与 README / README_EN 的 MIT 声明对齐并互链
- chore: 同步版本至 v1.23.1（VERSION / pubspec `1.23.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.23.0] - 2026-09-23

### 新增
- feat(app): 功能对齐 PowerShell 版的四项交互
  - **应用阶段可停止**：`applyRules` 新增 `isCancelled` 回调，写入每个路径前检查，点「停止」即中止后续写入并以 `ApplyResult.cancelled` 标记，提示「用户已停止」
  - **应用前安全确认框**：非预览且非强制时，Apply 先弹确认框（显示将写入的路径数，读取自清单；点「取消」则不执行），对齐 PowerShell 版 v1.9.0 行为
  - **扫描实时状态行**：`scanRoots` 新增 `onProgress` 回调，扫描时按根目录刷新「正在扫描 x/y 个根目录 | 已找到 N | 当前：<目录> | 耗时 mm:ss」
  - **结果列表双击打开文件**：单击定位所在文件夹，双击用默认程序打开该 `.stignore` 文件
  - **启动加载现有清单**：启动时读取既有清单，结果列表回填路径并在日志提示「已加载现有清单：N 个文件」
- i18n: 新增 `cancel`（取消）键，供确认框「取消」按钮使用

### 测试
- `applier_test`：新增「`isCancelled` 提前停止」用例（仅处理到取消点之前的路径）
- `scanner_test`：新增「`scanRoots` 逐批上报进度」用例
- `widget_test`：新增「Apply 弹确认框、取消则中止」用例
- 本地 `flutter analyze` 无问题、`flutter test` **34/34** 通过

### 说明
- 规则集内容未改动（仍为 1.18.5）；PowerShell 遗留版版本不变（1.18.5）

## [v1.22.0] - 2026-09-23

### 新增
- feat(app): 忽略清单在线更新
  - **应用目录携带清单**：`windows/runner/CMakeLists.txt` 新增 `POST_BUILD` 步骤，把 `assets/.stignore` 复制为 exe 同目录的 `.stignore`（`flutter build windows` 与 CI 产物均生效）
  - **清单来源优先级**（新增 `services/ruleset_store.dart`）：exe 同目录 `.stignore` → `%APPDATA%\SyncthingIgnoreGUI\.stignore` → 内置资源 `assets/.stignore`；更新优先写回 exe 同目录，不可写时自动回退用户数据目录
  - **界面**（新增 `ui/ruleset_card.dart`）：显示当前清单版本（`//Version`）、来源（内置 / 已下载）、修订日（`//Updated`）与存放路径（悬停提示），并提供「检查清单更新」按钮
  - **在线更新**（新增 `services/ruleset_update.dart` + `state/ruleset_state.dart`，`models/ruleset_info.dart`）：点击按钮从 `https://raw.githubusercontent.com/sutchan/Syncthing_Ignore_Patterns/main/.stignore` 下载最新清单（`dart:io HttpClient`，15 s 超时 / 5 MiB 上限 / UTF-8，**无新增依赖**），按 `//Version` 比较：更新则写盘生效并提示「清单已更新到 vX（原 vY）」；否则提示「已是最新版本（vX）」；缺少版本头或网络失败时保留本地并说明原因（同时写入日志）
  - Apply 改用 `effectiveRules()`（下载副本优先于内置资源），并在日志记录在用清单的版本与修订日
  - 抽取 `services/app_paths.dart`（`settings_store` 与清单缓存共用用户数据目录），消除目录推导重复
- chore: 同步版本至 v1.22.0（VERSION / pubspec `1.22.0+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

### 修复
- fix(settings): `SettingsStore.save` 改为**串行化写入**（写队列 + `flush: true`）。此前语言/主题变更与窗口几何采样会在同一 tick 各自 `unawaited` 写盘，交错的 `writeAsString` 会让**较旧的快照最后落盘**（甚至写出半截 JSON 而回退默认值），用户的偏好会莫名其妙丢失。表现为 `flutter test --coverage` 下 `settings_store_test` 偶发 `Expected: 'zh' Actual: 'en'`（CI 使用 `--coverage`，故为间歇性红灯）；新增回归用例「overlapping saves keep the newest snapshot」

### 测试
- 新增 `ruleset_info_test.dart`：清单头解析（CRLF/BOM/空格容错、缺少版本头）与点分版本比较
- 新增 `ruleset_update_test.dart`：内置回退、采纳并落盘更新、远端不更新则保持本地、缺少版本头拒绝、网络失败可恢复、已存副本启动优先、`RulesetStore` 路径解析（全部注入假下载器，不触网）
- 本地 `flutter analyze` 无问题、`flutter test` **31/31** 通过（新增并发写入回归用例）

### 说明
- 清单版本（`.stignore` 头 `//Version`）与应用版本（`VERSION`）相互独立；本版未改动规则集内容（仍为 1.18.5）

## [v1.21.1] - 2026-09-23

### 新增
- feat(brand): 设计应用标志并建立品牌资产体系
  - 标志含义：teal 渐变圆角底板 + 白色同步环（两段圆弧）被粗斜杠截断——环=同步循环、斜杠=忽略、缺口=「同步被忽略规则截断」
  - 新增 `tools/generate-brand-assets.ps1`（纯 .NET `System.Drawing`，离线可跑）：生成 `docs/assets/logo-512.png`、`logo-128.png`，并把 16/24/32/48/64/128/256 七种尺寸打包为 `app/windows/runner/resources/app_icon.ico`（PNG 载荷，经 `runner.rc` 的 `IDI_APP_ICON` 编译进 exe）
  - 新增 `docs/assets/logo.svg`（矢量母版）与 `docs/assets/BRAND.md`（标志含义 / 色板 / 最小尺寸 / 留白 / 禁用项 / 资产清单 / 再生成方式）
  - README 与 README_EN 顶部加入居中 logo；`docs/project.md` 新增 §10「品牌资产」
- chore: 同步版本至 v1.21.1（VERSION / pubspec `1.21.1+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.21.0] - 2026-09-23

### 新增
- feat(app): 记住窗口大小与位置——新增 `lib/models/window_bounds.dart`（纯数据模型）与 `lib/services/window_bounds.dart`（win32：按窗口类名 `FLUTTER_RUNNER_WIN32_WINDOW` 定位宿主窗口，`GetWindowRect` 读取 / `SetWindowPos` 恢复）；窗口几何随偏好写入 `%APPDATA%\SyncthingIgnoreGUI\settings.json`，启动即恢复、运行中每 2 秒采样变更并落盘；越界（显示器已移除）或过小几何会被忽略

### 修复
- fix(app): 修复「选项点击后界面不更新」——预览 / 强制 / 备份原为裸字段（`preview`/`force`/`backup`），直接赋值不会触发 `notifyListeners`，界面因此不刷新；改为 `setPreview`/`setForce`/`setBackup`（统一 `notifyListeners`）
- fix(app): 根目录 / 清单路径输入改用 `TextEditingController`，「浏览」选择后能即时反映到输入框（原 `initialValue` 只在首次构建生效）

### 重构
- refactor(app): 拆分超过 200 行的源码文件——`state/app_state.dart`（326 行）拆出 `preferences_state` / `scan_options_state` / `log_state` / `progress_state` / `pickers_state` / `scan_flow` / `apply_flow` 七个 mixin（`AppState` 组合而成，公开 API 不变）；`ui/home_page.dart`（415 行）拆为 `settings_dialog` / `root_field` / `options_row` / `scan_options` / `action_row` / `results_list` / `log_list`，并为主要容器与交互控件补充语义化 `Key`（便于调试与测试定位）

### 测试
- `settings_store_test`：新增窗口几何往返、缺失/损坏几何回退、几何可用性校验
- `widget_test`：新增「选项复选框点击后状态与界面同步更新」回归测试
- 本地 `flutter analyze` 无问题、`flutter test` **19/19** 通过

## [v1.20.4] - 2026-09-23

### 修复 / CI
- fix(ci): 修复发布产物「二次压缩」——`upload-artifact` 会给上传内容再包一层 zip，此前上传已压缩的 `.zip` 导致产物内「zip 套 zip」。改为 `build-windows` 暂存运行文件为**目录**产物，归档仅在 `release` 作业压缩生成（唯一一次压缩）
- chore: 同步版本至 v1.20.4（VERSION / pubspec `1.20.4+1` / `AppState.version` / `manifest.dart 示例` / README 徽章）

## [v1.20.3] - 2026-09-23

### 修复
- fix(ci): 发布包打包改用 `ZipArchive.CreateEntry`（实例方法）+ 流拷贝，修复 `CreateEntryFromFile`（`ZipFileExtensions` 扩展方法）在 PowerShell 中不可调用导致 `build-windows` 打包步骤失败
- chore: 同步版本至 v1.20.3（VERSION / pubspec `1.20.3+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.20.2] - 2026-09-23

### 构建 / CI
- perf(ci): 减小发布包体积——`flutter build windows` 增加 `--tree-shake-icons`（仅保留用到的 Material 图标字形）；发布包改用 .NET `CompressionLevel.SmallestSize` 高压缩（替代 `Compress-Archive` 默认 Deflate），并剔除调试符号 `*.pdb`/`*.exp`/`*.lib`
- chore: 同步版本至 v1.20.2（VERSION / pubspec `1.20.2+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.20.1] - 2026-09-23

### 文档
- docs: 修正 `docs/specs/stignore-gui-flutter/spec.md` 与 `docs/project.md` §9.1 滞后描述——补充 v1.19.0（设置对话框 + 磁盘持久化语言/主题，原右上角独立下拉收敛为齿轮按钮）、v1.19.1（扫描/替换跳过应用自身 exe 目录子树 `skipRoots`）、v1.20.0（异步遍历 + 扫描深度 `maxDepth` / 大目录过滤 `skipLargeDirs`/`maxFilesPerDir`）的已实现行为
- chore: 同步版本至 v1.20.1（VERSION / pubspec `1.20.1+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.20.0] - 2026-09-23

### 新增
- feat(app): 扫描选项
  - 扫描深度调节：默认 3 级，可调范围 1–10 级（`AppState.maxDepth` / `setMaxDepth`，UI 滑块；根目录记为第 1 级）
  - 大目录过滤：默认开启，跳过直接条目数 > 100 的子目录（其自身 `.stignore` 一并排除）；阈值可调（10–1000），可一键开闭（`AppState.filterLargeDirs` / `maxFilesPerDir`，UI 复选框 + 滑块）
  - `services/scanner.dart`：`findStignoreFilesRaw` 改为异步，新增 `maxDepth` / `maxFilesPerDir` / `skipLargeDirs`；深度超限即停止下探；大目录用流式计数 `Directory.list().take(n+1)` 提前判定，避免 `node_modules` 之类巨目录卡死
  - `i18n.dart`：新增 `scanDepth` / `skipLargeDirs` / `maxFilesPerDir` / `level`（en + zh）
  - `ui/home_page.dart`：新增 `_ScanOptions` 卡片（深度滑块 + 大目录过滤复选框/阈值滑块）
- chore: 同步版本至 v1.20.0（VERSION / pubspec `1.20.0+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

### 测试
- `scanner_test`：新增 `maxDepth limits how deep .stignore files are found`、`skipLargeDirs skips directories with too many entries`；`findStignoreFiles` 改为 `await`（函数现返回 `Future`）
- 本地 `flutter analyze` 无问题、`flutter test` **15/15** 通过

## [v1.19.1] - 2026-09-23

### 修复
- fix(app): 扫描与替换时自动忽略应用自身目录（运行中的 exe 所在目录）子树内的 `.stignore`，避免工具扫描/覆盖自带的打包规则（`assets/.stignore`）而自伤
  - `services/scanner.dart`：`findStignoreFilesRaw` 始终把 `p.dirname(Platform.resolvedExecutable)` 加入跳过集；`skipDir` 由「精确匹配单个目录」改为「目录及其全部子目录」整体跳过
  - `services/applier.dart`：`applyRules` 新增 `skipRoots` 参数；命中应用目录的清单项直接跳过（不备份/不写），作为既存清单的兜底
  - `state/app_state.dart`：新增 `appDirectory` getter；`scan()` 传 `skipDir: appDirectory`、`apply()` 传 `skipRoots: [appDirectory]`
  - `i18n.dart`：新增 `skippedAppDir`（en/zh），替换时命中应用目录即静默跳过
- chore: 同步版本至 v1.19.1（VERSION / pubspec `1.19.1+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

### 测试
- `scanner_test`：`skipDir` 改为子树跳过（嵌套 `.stignore` 同样被排除）
- `applier_test`：新增 `applyRules skips paths inside skipRoots`（命中 `skipRoots` 的 `.stignore` 不被替换/不备份）
- 本地 `flutter analyze` 无问题、`flutter test` **13/13** 通过

## [v1.19.0] - 2026-09-22

### 新增
- feat(app): 新增「设置」按钮与设置对话框，集中管理界面语言与明暗主题（AppBar 的语言下拉与主题切换按钮收敛为单一齿轮按钮）

### 修复
- fix(app): 语言与明暗主题选择持久化到磁盘，重启后自动恢复；此前仅保存在会话内存中，关闭窗口即丢失
  - 新增 `lib/services/settings_store.dart`：纯 `dart:io` JSON 读写（`%APPDATA%\SyncthingIgnoreGUI\settings.json`），**无新增依赖**；文件缺失或损坏时回退默认值
  - `lib/state/app_state.dart`：新增 `loadSettings()`，`setLanguage()` / `setTheme()` 变更即写盘（best-effort，写盘失败不影响 UI）；语言码按 `AppLocalizations.supported` 校验
  - `lib/main.dart`：`runApp` 前先 `await loadSettings()`，首帧即为上次的语言/主题，避免闪烁默认值
  - `lib/i18n.dart`：新增 `settings` / `close` 文案（en + zh）
- chore: 同步版本至 v1.19.0（VERSION / pubspec `1.19.0+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

### 测试
- 新增 `app/test/settings_store_test.dart`：缺省值 / 存读往返 / 损坏 JSON 回退 / `AppState` 启动恢复 / 变更写盘（5 项）
- `app/test/widget_test.dart`：语言切换用例改走设置对话框（新增设置按钮打开断言）
- 本地 `flutter analyze` 无问题、`flutter test` **12/12** 通过

## [v1.18.11] - 2026-09-22

### CI / 规范
- ci: 规范化构建产物的命名（对齐全局约定，见 `docs/project.md` §9.5「构建产物命名规范」）
  - 规范：`<产品名>-v<语义版本>-<os>-<arch>.<扩展名>`；产品名由 workflow 常量 `env.APP_NAME` 统一定义，版本取自根 `VERSION`（`needs.version.outputs.version` 注入，禁止硬编码）
  - CI 工作流头补注该命名规则；Actions 产物名由 `windows-x64-release` 改为 `SyncthingIgnoreGUI-v<版本>-windows-x64`（与归档名一致）
  - `release` 作业补 `prerelease` 标记：版本号含 `-`（如 `1.19.0-rc.1`）自动标预发布，不在文件名加后缀
- chore: 同步版本至 v1.18.11（VERSION / pubspec `1.18.11+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.18.10] - 2026-09-22

### 依赖 / 修复
- fix(app): 适配 `file_picker` `13.1.0` 与 `win32` `6.4.0` 的破坏性 API 变更，恢复 `flutter analyze` 通过
  - `lib/services/platform_io.dart`：`GetLogicalDrives()` 现返回 `Win32Result<int>`，改取 `.value`；`GetDriveType()` 参数类型改为 `PCWSTR`，用 `PCWSTR(ptr)` 包装原生指针
  - `lib/state/app_state.dart`：`FilePicker.saveFile()` 改为写入字节并返回 `Uri?`（新增必填 `bytes`），`pickManifest` 改传占位空字节并取 `uri.toFilePath()`
- chore: 同步版本至 v1.18.10（VERSION / pubspec `1.18.10+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.18.9] - 2026-09-22

### 依赖 / 修复
- fix: 升级 `file_picker` 至 `^11.0.0` 并改用其静态 API（`FilePicker.getDirectoryPath()` / `FilePicker.saveFile()`），移除已废弃的 `FilePicker.platform` getter 调用（`lib/state/app_state.dart`）
  - 原 `^8.0.0` 约束在解析到 11+ 版本时 `FilePicker.platform` getter 已被移除，导致 `flutter analyze` 报 `undefined_getter` 失败
- chore: 同步版本至 v1.18.9（VERSION / pubspec `1.18.9+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.18.8] - 2026-09-22

### CI
- ci: 完善 GitHub Actions 工作流 `.github/workflows/ci.yml`
  - 新增手动触发 `workflow_dispatch`；标签（发布）运行不再被 `concurrency` 取消
  - 顶层权限收敛为最小权限 `contents: read`，仅 `release` 作业提权 `contents: write`
  - 各作业新增 `timeout-minutes`；`build-windows` 增加 `flutter test --coverage`、覆盖率摘要（写入 Step Summary）与 LCOV 产物上传
  - `validate` 新增规则集副本身份报告（`.stignore` vs `app/assets/.stignore` 漂移，当前仅告警不阻断）
  - `release` 的发布说明改为从 `CHANGELOG.md` 提取对应版本小节（`body_path`），替代默认提交列表
- ci: 新增 `.github/dependabot.yml`（每周检查 `github-actions` 与 `pub` 依赖更新）
- docs: README / README_EN 新增 CI 状态徽章
- chore: 同步版本至 v1.18.8（VERSION / pubspec `1.18.8+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

### 文档
- docs: 修正 `docs/project.md` §3 规则集版本标注（1.18.6→1.18.5，对齐 `.stignore` 头 `//Version: 1.18.5`）
- docs: 同步 `docs/project.md` 内部 Flutter 版本引用至 1.18.8；更新 `docs/development-tasks.md` 与 Flutter 规格状态（`flutter analyze` 零告警已达成、CI `build-windows` 已落地产出 exe/zip）

## [v1.18.7] - 2026-09-22

### 构建
- chore(gitignore): 新增 coding 临时文件/目录忽略规则（`*.log` `*.log.*` `*.swp` `*.swo` `*~` `.DS_Store` `Thumbs.db` `desktop.ini` `app/.dart_tool/` `app/build/` `app/.flutter-plugins-dependencies` `app/coverage/`）
- chore(gitignore): 注释明确编程工具配置目录（`.codebuddy/` `.github/` `.vscode/` `.cursor/` `.claude/` `.idea/`）放行——保持跟踪、不忽略
- chore: 同步版本至 v1.18.7（VERSION / pubspec `1.18.7+1` / `AppState.version` / `manifest.dart` 示例 / README 徽章）

## [v1.18.6] - 2026-09-22

### 文档
- docs: 将主实现说明从 PowerShell 版切换为 Dart + Flutter 桌面版（README / README_EN 批量同步工具改为双方案：Flutter 主实现 + PowerShell 遗留）
- docs: 更新 `docs/project.md` §2/§3/§4/§8/§9/§9.4，明确实现分工与版本单一来源（Flutter 主实现 v1.18.6、PowerShell 遗留 v1.18.5、规则集独立版本）
- docs: 标记 `docs/specs/stignore-gui/spec.md` 为遗留实现，新增 Flutter 版规格 `docs/specs/stignore-gui-flutter/spec.md`
- docs: 新增开发任务清单 `docs/development-tasks.md`（剩余未完成任务跟踪）

### 构建
- chore: 同步版本至 v1.18.6（pubspec `1.18.6+1`、`AppState.version`、README 徽章）

### CI
- ci: 新增 GitHub Actions 工作流 `.github/workflows/ci.yml`
  - `version` 作业从根 `VERSION` 读取主实现版本，校验 `v*` 标签与 `VERSION` 一致
  - `validate` 作业校验 `SyncthingIgnoreGUI.ps1` 语法、`.stignore` 规则集，并分三轨校验版本一致性
    （Flutter 主实现 == VERSION / PowerShell 遗留内部一致 / 规则集内部一致）
  - `build-windows` 作业在 `windows-latest` 执行 `flutter pub get` / `analyze` / `test` / `build windows --release`
  - `release` 作业仅在 `v*` 标签推送时创建 GitHub Release 并上传 `SyncthingIgnoreGUI-vX.Y.Z-windows-x64.zip`
- chore: 新增根 `VERSION` 文件（v1.18.6），作为主实现版本单一来源供 CI 读取

### 修复（Flutter）
- fix(app): 修复 Flutter 桌面版编译错误，使 `flutter analyze` 通过（52 项 → 0）
  - `services/platform_io.dart`：补 `package:ffi` 导入并新增 `ffi` 依赖（`toNativeUtf16` / `free` 未定义）
  - `services/scanner.dart`：`Directory` / `File` 无 `name` getter → 改用 `p.basename(e.path)`；`Isolate.run` 误用双类型参数与双位置参数 → 改为 `Isolate.run<R>(() => _scanRoot(...))`
  - `test/scanner_test.dart` / `test/applier_test.dart`：`package:test/test.dart` → `package:flutter_test/flutter_test.dart`
  - 清理 8 处 dangling library doc comment（补 `library;`）及未用 import / 字段 / 局部变量 / 多余非空断言 / 未用 catch 变量

## [v1.18.5] - 2026-09-22

### 文档
- docs: 将 `openspec/` 规范文档迁移至 `docs/`（`docs/project.md` 与 `docs/specs/stignore-gui/spec.md`），更新目录结构树与内部引用
- docs: 同步版本号至 v1.18.5（脚本头 `//Version` / `$ScriptVersion` / `.stignore` 头 / README 徽章）

## [v1.18.4] - 2026-09-21

### 修复（GUI）
- fix(gui): 后台作业由克隆会话状态的 runspace 运行（`InitialSessionState::CreateDefault` + 复制脚本函数），修复 Scan/Apply 因 runspace 隔离抛 `CommandNotFoundException`、脚本变量不可见，导致**两个核心功能完全不可用**的严重缺陷
- fix(gui): Apply 进度/状态/摘要/日志改走 `Synchronized` 共享状态 + UI Timer 轮询；移除失效的 `Control.Invoke` 闭包（PowerShell 闭包无法跨 `Control.Invoke` 捕获脚本变量）
- fix(gui): 中文 `Lmsg` 分支 `Decode-Uni $X -f ...` 运算符优先级错误，致中文状态/摘要/进度/确认框/关于框显示未替换模板字面量，改为 `((Decode-Uni $X) -f ...)`
- fix(gui): `Write-LogLine` 的 `Color` 参数此前被忽略，日志框改用 `RichTextBox` 实现逐行着色
- fix(gui): 语言下拉框项本地化（中文界面显示 英文/中文）；`Pick-File` 初始目录跟随当前清单路径；修正停止应用提示中误用的全角小于号 `\uff1c` → `\uff1b`

### 文档
- docs: 版本同步至 v1.18.4（脚本头 `//Version` / `$ScriptVersion` / `.stignore` 头 / README 徽章 / docs）

## [v1.18.3] - 2026-09-21

### 新增（规则集）
- feat(stignore): 新增第 21 类「AI 编码助手与 Vibecoding 临时文件」，覆盖 20 个 AI 结对编程工具的数据/缓存目录（`.codex/` `.gemini/` `.qwen/` `.codeium/` `.continue/` `.cline/` `.roo/` `.kilocode/` `.cody/` `.trae/` `.junie/` `.supermaven/` `.opencode/` `.goose/` `.openhands/` `.augment/` `.tabnine/` `.qoder/` `.workbuddy/` `.amp/`），规则总数 310 → 330
- 仅忽略工具自有数据目录，不忽略 `CLAUDE.md` / `.cursorrules` / `AGENTS.md` / `GEMINI.md` 等项目指令文件

### 文档
- README / README_EN 分类概览新增第 21 类，徽章分类 20 → 21、规则数 310 → 330；版本同步至 v1.18.3

## [v1.18.2] - 2026-08-31

### 修复（GUI）
- fix(scan): 后台 job/timer 提升为脚本作用域（`$script:scanBg`/`scanHandle`/`scanTimer`）；点击开头清理上一次遗留任务，避免快速重击产生并行 runspace 池
- fix(scan): 取消分支 `$bg.Dispose()` 后置 handles 为 `$null`，完成判定加 `$null` 守卫，避免已释放对象被排队 tick 误调 `EndInvoke` 刷假错误
- fix(apply): 同上升级脚本作用域 + 清理 + 取消分支置 `$null` 守卫
- fix(apply): `finally` 仅恢复 UI，成功提示/清单刷新移入成功路径；job 抛错不再误报「Apply finished」（#6）
- fix(apply): `Get-FileHash` 包 `try/catch`，锁定/不可读文件计入 `errors` 并保留记录，不再终止整个 job（#5）
- fix(apply): 进度推送改为闭包直访问 `$progress`/`$lblPct`/`$lblStatus`，去除 `Controls.Find` 字符串查找（#3）
- fix(log): 移除 `Write-LogLine` 内 `DoEvents`，规避 `form.Invoke` 内的消息泵重入（#4）
- docs: 版本同步至 v1.18.2（脚本头 / `$ScriptVersion` / README 徽章与版本引用）

## [v1.18.1] - 2026-08-31

### 修复（GUI）
- fix(gui): 扫描/应用 Timer 的 `OnTick` 回调缺少顶层异常捕获，控件或后台任务句柄为 `$null` 时抛「不能对 Null 值表达式调用方法」并触发 JIT 调试弹窗
  - 为 `$btnScan` / `$btnApply` 两个 Timer tick 回调包裹 `try/catch`：捕获后写入日志（含 `$_.Exception.Message` 与 `$_.ScriptStackTrace`）、停止 Timer、调用 `Set-Busy $false` 恢复 UI，不再崩溃
  - `$bgHandle.IsCompleted` 判定加 `$null` 守卫
- docs: 版本同步至 v1.18.1（脚本头 / `$ScriptVersion` / README 徽章与版本引用）

## [v1.18.0] - 2026-08-31

### 新增（规则集）
- 补齐高频过滤缺口，新增 22 条规则（287 → 309），0 重复
- 编辑器/AI 工具：`.claude/`、`.windsurf/`、`.aider/`、`*.iml`、`.serverless/`
- Shell/REPL 历史：`.zsh_history`、`.bash_history`、`.sqlite_history`、`.node_repl_history`、`.python_history`
- 包管理器缓存：`.conda/`、`.spack/`、`.opam/`、`.stack-work/`、`.uv/`
- 测试/覆盖率缓存：`.cypress/`、`.playwright/`、`.allure/`
- 容器运行时：`.buildkit/`、`.podman/`、`.containerd/`

### 文档
- README / README_EN 分类概览同步新增项，徽章规则数 287 → 309；版本同步至 v1.18.0

---

## [v1.17.2] - 2026-08-31

### 新增（规则集）
- 新增 `**/logs/`、`**/log/` 日志目录忽略规则，归位至「Backup & Temporary Files」类；规则总数 285 → 287

### 重构（规则集）
- 原误置于「Database Files」类的 `logs/`、`log/` 移出，避免与数据库语义混淆

### 文档
- 版本同步至 v1.17.2：脚本头 `//Version`、`$ScriptVersion`、`.stignore` 头、README 徽章与版本引用

## [v1.17.1] - 2026-08-31

### 新增（GUI）
- 扫描时实时显示**当前正在遍历的目录**（此前只显示最新命中的 `.stignore` 文件路径）：状态行改为 `已完成根数/总数 | 已找到 N | 当前：<目录> | 耗时`，单根目录时省略根计数

### 重构（GUI）
- 扫描遍历由 `Get-ChildItem -Recurse -Filter` 改为显式栈深度优先 + `DirectoryInfo.EnumerateFileSystemInfos()`：管道无法上报当前位置，显式遍历才能把「当前目录」写入共享状态；一次枚举同时拿到文件与子目录，避免逐条额外 IO
- 无权限目录不再整体中断该根目录：改为跳过并累计 `ErrDirs`，扫描结束日志输出一行总数（不刷屏）；根目录不存在仍返回一条 `__error`

### 文档
- 版本同步至 v1.17.1：脚本头 `//Version`、`$ScriptVersion`、`.stignore` 头、README 徽章与版本引用

## [v1.17.0] - 2026-08-31

### 新增（GUI）
- 底部新增实时状态行：扫描/应用过程中显示「已完成根目录数 / 总数 · 已找到文件数 · 最新命中路径 · 耗时（mm:ss）」，路径过长自动截断
- 扫描结果边扫边出：命中即追加到结果列表，摘要同步显示「正在扫描... 当前已找到 N 个」
- 应用阶段实时显示「正在应用 N/M | 当前路径」

### 优化（GUI）
- 单一根目录（总量未知）时进度条改为滚动模式，不再显示 0%→100% 的假百分比；多根目录仍按根数显示真实百分比，此时状态行显示找到的文件数
- 进度驱动由后台 `form.Invoke` 回调改为共享状态 + UI Timer 拉取，去掉跨线程封送开销，并规避 Marquee 模式下赋值 Value 抛异常

### 修复（GUI）
- Apply 进度计数只在成功写入分支递增，跳过/一致/清理路径不计导致进度条偏慢 → 计数移到循环入口，每条有效路径均计入
- 版本同步至 v1.17.0：脚本头 `//Version`、`$ScriptVersion`、`.stignore` 头、README 徽章与版本引用

## [v1.16.0] - 2026-08-31

### 新增（规则集）
- 新增第 18 类「缓存与临时目录」：用 `(?i)` 前缀做**大小写不敏感**匹配，覆盖 `cache/`、`caches/`、`temp/`、`tmp/`、`.cache/`、`.tmp/`、`cachedata/`、`thumbnails/`、`thumbnail/`、`thumbs/` 等通用缓存/临时目录
- 新增第 19 类「浏览器与 Electron 存储缓存」：`CacheStorage/`、`Cache_Data/`、`CachedData/`、`CachedExtensions/`、`Code Cache/`、`GPUCache/`、`ShaderCache/`、`DawnCache/`、`D3DSCache/`、`INetCache/`、`Application Cache/`、`Local Storage/`、`Session Storage/`、`IndexedDB/`、`blob_storage/`、`Crashpad/`、`Crash Reports/`
- 新增第 20 类「系统临时与缓存位置」（根锚定）：`/tmp/`、`/var/tmp/`、`/var/cache/`、`/private/tmp/`、`/private/var/folders/`、`/Windows/Temp/`
- 补充开发缓存文件：`.eslintcache`、`.sass-cache/`、`.rollup.cache/`、`*.tsbuildinfo`

### 重构（规则集）
- 去重归位：把原先散落在「媒体与播放器缓存」类的 `.cache/`、`.thumbnails/`、`Cache/`、`Caches/`、`CacheStorage/`、`Code Cache/`、`GPUCache/`、`ShaderCache/`、`INetCache/` 统一移入新增的 18/19 类，消除 5 条重复规则
- 原 `**/Temp/`、`**/.tmp/` 由新类 `(?i)**/temp/`、`(?i)**/.tmp/`、`(?i)**/tmp/` 覆盖后删除，避免冗余

### 文档
- README / README_EN 分类列表同步为 20 类，徽章 17 → 20，规则数 258 → 285
- 新增两条提示：通用目录名（含 `cache/`、`temp/`、`tmp/`）可能误伤同名业务目录；`(?i)` 只匹配完整目录名不误伤 `MyCacheFolder/`、`Template/`
- 版本同步至 v1.16.0：脚本头、`$ScriptVersion`、`.stignore` 头、README 徽章与界面版本引用、`config.json`

## [v1.16.2] - 2026-08-31

### 文档
- 新增 `.github/` Community Health Files：`CONTRIBUTING.md`（架构红线、规则集编写约定、版本同步清单、PR 检查项）、`CODE_OF_CONDUCT.md`（Contributor Covenant v2.1 中文改编）、`SECURITY.md`（私有报告渠道与响应时限）、`SUPPORT.md`（文档索引 + 常见问题）
- 新增 `PULL_REQUEST_TEMPLATE.md` 与 `ISSUE_TEMPLATE/`（bug_report / rule-request / feature_request + `config.yml` 关闭空白 Issue 并指向 Discussions）
- README / README_EN 增补「参与贡献 / Contributing」入口，链接到上述文件
- 版本同步至 v1.16.2：脚本头 `//Version`、`$ScriptVersion`、`.stignore` 头、README 徽章与版本引用

## [v1.16.1] - 2026-08-31

### 文档
- 精简 README / README_EN：删除重复的界面布局图（mermaid + ASCII）与重复的「使用方式」段落，分类列表改为紧凑表格，合并快速开始与自定义建议
- 版本同步至 v1.16.1：脚本头 `//Version`、`$ScriptVersion`、`.stignore` 头、README 徽章与版本引用

## [v1.15.0] - 2026-08-31

### 修复（规则集）
- `/node_modules/**` 为根锚定，嵌套 `node_modules`（monorepo 子包）漏网 → 改 `**/node_modules/`
- `**/.vscode/*` 只匹配直接子项，`.vscode/extensions/**` 等深层文件仍同步 → 改 `**/.vscode/**`，`!` 行同步改为 `!**/.vscode/settings.json`
- `**/.swp` / `**/.swp` 类模式匹配不到 vim 真实交换文件（`.foo.swp`）→ 改 `**/*.swp` / `**/*.swo`，补充 `**/*.un~`
- `**/vendor/` 不匹配同步根级 `vendor/` → 并列 `/vendor/` 与 `**/vendor/`
- `**/*.db` 误伤 SQLite/KeePass 真实数据文件 → 移除，改保留 `*.db-wal` / `*.db-shm` / `*.db-journal` 临时文件
- `*.lock` 误伤 `Cargo.lock` → 收窄并反转保留 `Cargo.lock`、`package-lock.json`、`pnpm-lock.yaml`、`yarn.lock`、`composer.lock`、`poetry.lock`、`go.sum`、`flake.lock`
- 移除与注释自相矛盾的 `**.stfolder/` 与 `**.stversions`（忽略会破坏远端 folder marker 检测并静默禁用版本控制）
- 移除误伤面过宽的 `**Cache*`、`**Internet*`、`**download/`、`**downloads/`、`**log/`、`**logs/`、`**metadata/`、`**thumb/`、`**packages/`、`**Temp/`，改为具名缓存目录（`Code Cache/`、`GPUCache/`、`ShaderCache/`、`INetCache/` 等）
- `**Program Files/`、`**System Volume Information/` 改为根锚定，避免多级同名目录误伤
- 统一目录模式尾斜杠、文件模式 `**/*.ext` 前缀；去重 `**.cache` 与 `**/.cache/`、`**Cache*` 与 `/Cache/` 等冗余覆盖

### 新增（规则集）
- 新增第 17 个分类「构建产物与语言输出」：`target/`、`dist/`、`build/`、`bin/`、`obj/`、`out/`、`*.pyc`、`*.pyo`、`*.class`、`*.o`、`*.obj`、`*.pdb`、`*.ilk`、`*.dSYM/`
- 补充 `.svn/`、`.hg/`、`.scala-build/`、`.mvn/`、`cmake-build-*/`、`found.000/`、`ehthumbs.db`、`hiberfil.sys`、`.Trash-*/`、`nohup.out`、`*.log.*`
- 补充项目自身备份 `**/.stignore.bak.*`、`**/stignore-paths.json.bak.*`，避免 GUI 备份被同步

### 文档
- README / README_EN 分类列表同步新规则集，补齐第 17 项（此前徽章写 17 却只列 16 项）
- 修正 README 版本说明文案过时引用（v1.14.0 / 2026-08-07）与特性列表错位
- 版本同步至 v1.15.0：脚本头、`$ScriptVersion`、`.stignore` 头、README 徽章与界面版本引用、`config.json`

## [v1.14.1] - 2026-08-13

### 文档
- 统一分类数量描述：README/README_EN 徽章、特性列表、分类小节均修正为 17 个分类，与 `.stignore` 实际一致（原 16/12 表述错误）
- 补充 `.stignore` 头 `Updated` 日期与 CHANGELOG 发布日期差异说明，消除歧义
- 在 `openspec/project.md` 记录架构裁决：单一自包含脚本红线优先于全局「200 行拆分」规则

## [v1.14.0] - 2026-08-07

### 修复
- 修复 GUI 无法打开（致命）：PowerShell `-Command` 默认 MTA 线程，而 WinForms 要求 STA。脚本开头检测非 STA 时自动以 `powershell -STA -File` 重启自身（并透传退出码）；STA 重启块加异常兜底，失败时弹错误框而非静默退出。
- `EnableVisualStyles` 移至程序集加载后、控件创建前，确保视觉样式生效。
- 修复 `Apply-Language` 设 `SelectedIndex` 触发 `SelectedIndexChanged` 事件递归调用（加 `$script:applyingLang` 防重入标志），语言/主题切换事件均受保护。
- 给消息循环 `Application::Run` 外包全局异常兜底，未捕获异常弹出明细框而非静默闪退。
- 修复 `Apply-Theme` 对无 `BorderStyle` 属性的控件赋值导致的 `PropertyAssignmentException`；改为递归遍历所有控件（含嵌套容器）。
- 修复扫描/应用任务在独立 runspace 中通过 `form.Invoke` 进度回调引用 `$script:progress`/`$script:lblPct` 为 `$null` 引发的崩溃（改为按 `Name` 查找控件）。
- 深色模式视觉优化：输入控件改用自定义暗灰自绘边框（取代系统亮色 3D 边），按钮改为 Flat 风格 + 暗灰边框消除亮轮廓；清单输出路径框使用更醒目的中灰边框。
- 清单输出默认路径迁移至 `config/stignore-paths.json`，运行前确保 `config/` 目录存在；`.gitignore` 与文档同步更新。

## [v1.13.0] - 2026-08-07

### 修复
- 修复主题切换错位 bug：关闭窗体 `AutoScroll`（切换主题时重绘触发滚动条并把控件推出可视区）。
- 修复窗口滚动条问题：`AutoScroll` 改为 `false`，固定 720×640 布局，内容已全部收进范围内不再出现滚动条。
- `Apply-Theme` 末尾增加 `PerformLayout` + `Refresh`，确保主题切换重绘同步、消除残影/错位。

## [v1.12.0] - 2026-08-07

### 修复
- 修复 GUI 窗口溢出：重排所有控件坐标，使其全部收进窗体 640 高度内。
- 顶部语言/主题选择器同行对齐；按钮行统一 Y=212 并防右缘溢出。
- 结果列表/日志/进度条/状态栏 Y 坐标整体压缩，状态栏降至 Y=600，窗体 `MinimumSize` 调整为 640×560。

## [v1.11.0] - 2026-08-07

### 修复
- 取消竞态（扫描/应用）：点「停止」后强制中止后台 job，确保不再写入清单/文件。
- 版本栏本地化偏差：中文模式正确显示中文项目链接文案。
- 删除恒等死代码 `txtRoot` 赋值。
- 删除死代码 `Start-ScanJob`、`Update-Progress`。
- 完成/异常分支统一清零 `cancelFlag`，避免 Scan/Apply 间状态串扰。

## [v1.10.0] - 2026-08-06

### 新增
- 浅色/深色主题切换，并持久化到 `config.json`。
- 语言选择持久化到 `config.json`，下次启动自动恢复。
- 支持文件夹/`.stignore` 拖拽到窗口自动填充输入框。
- 结果显示 ListBox，双击可打开对应文件。
- 「停止」按钮，运行中可立即收回 UI 控制权。
- 「关于」按钮，显示版本与项目地址。

### 优化
- 进度条旁显示实时百分比文字。

### 修复
- 日志框自动滚动到底，始终可见最新行。

### 构建
- `config.json` 加入 `.gitignore`。

## [v1.9.0] - 2026-08-06

### 新增
- Apply 改为后台 runspace 执行，进度条显示真实百分比，消除界面卡顿。
- 扫描/应用后窗体显示文件数量摘要，启动自动加载现有清单。
- 非预览且非强制时 Apply 前弹出安全确认框，避免误写大量路径。
- 「清空日志」按钮。

### 修复
- 被替换目标恰为标准源 `.stignore` 自身时跳过备份，不生成无意义备份。

## [v1.8.0] - 2026-08-06

### 新增
- 备份轮转：`.stignore.bak.*` 与清单备份均最多保留 3 个，超出自动删除最旧。

## [v1.7.0] - 2026-08-06

### 修复
- 扫描改为后台 runspace + Timer 轮询，消除 GUI 线程阻塞导致的进度卡顿。

## [v1.6.0] - 2026-08-06

### 修复
- 语言切换下拉项混用真实中文导致乱码 → 改为纯 ASCII + `\u` 转义。

### 新增
- 底部状态栏显示版本号与可点击项目主页链接。

### 修复
- runspace 并行扫描改用内联脚本块，修复"无法识别 Find-StignoreFiles"错误。

## [v1.5.0] - 2026-08-06

### 性能
- runspace 线程池并行扫描 + `-Filter` 替代 `-Include`，扫描提速。

### 修复
- 统一日志函数为 `Write-LogLine`（修复旧调用未定义导致崩溃）。

## [v1.4.0] - 2026-08-06

### 新增
- 中英文界面切换（右上角下拉框，默认跟随系统区域）。

## [v1.3.0]

### 重构
- 合并命令行脚本为单一 GUI 工具，扫描/应用逻辑内联。

---

## 待办 / 已知限制
- [ ] 多驱动器并行度固定 4 线程（Flutter 主实现 `scanner` 默认 4 isolate；PowerShell 遗留版同），未根据驱动器数量自适应。
- [ ] 未做 git push 远程（需用户手动操作）。
- [x] 自动化测试：Flutter 主实现已有 90 个单元用例 + 2 个集成测试（`app/integration_test`），CI `test-unit`/`e2e` 强制运行；仅 PowerShell 遗留版因 GUI 测试成本高暂以语法解析 + 最小复现验证。
