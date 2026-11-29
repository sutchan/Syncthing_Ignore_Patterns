<!-- SyncthingIgnorePatterns v1.33.1 -->

# 安全策略

## 支持版本

本仓库提供「忽略规则集 + GUI 工具」。GUI 有两条实现线：**Flutter 桌面版**（`app/`，主实现，持续维护）与 **PowerShell 遗留版**（`SyncthingIgnoreGUI.ps1`，仅修复性维护）。没有长期维护的多个发行分支。**请始终使用最新版本**，安全修复只会在最新版本中发布。

| 版本 | 是否支持 |
|------|---------|
| 最新 `main` 分支 / 最新 release | ✅ 支持 |
| 历史版本 | ❌ 不支持（请升级后再复现） |

当前版本：Flutter 主实现见根 `VERSION` 与 `CHANGELOG.md`；PowerShell 遗留版见脚本头 `//Version`；规则集见根 `.stignore` 头 `//Version`。

## 报告漏洞

**请通过 GitHub 私有渠道报告，不要开公开 Issue：**

1. 打开仓库 → **Security** → **Report a vulnerability**（Security Advisories 私有报告）
2. 或直接访问：<https://github.com/sutchan/Syncthing_Ignore_Patterns/security/advisories/new>

报告时请包含：

- 漏洞类型与影响（例如：任意文件写入、路径穿越、备份被覆盖、隐私路径泄露）
- 受影响的文件与版本号
- 复现步骤（含 GUI 中的具体操作顺序与勾选的选项）
- 复现环境：使用的实现（Flutter 版 / PowerShell 版）、Windows 版本、工具版本、规则集版本；PowerShell 版另附 `$PSVersionTable.PSVersion`
- 可能的修复建议（可选）

### 报告时的隐私提醒

生成的 `config/stignore-paths.json` 与 `.stignore.bak.<时间戳>` **包含你本机的绝对路径**，可能泄露用户名、项目结构等隐私信息。提交任何日志、清单或截图前请先脱敏（把真实路径替换为 `C:\Users\<user>\...` 之类占位）。

## 响应预期

| 阶段 | 时限 |
|------|------|
| 确认收到报告 | 3 个工作日内 |
| 初步评估与影响定级 | 7 个工作日内 |
| 修复发布 | 视严重程度而定；高危问题优先处理 |

如果超过上述时限未收到回复，可在原报告中温和地追加提醒。

## 不在安全范围的事项

以下属于预期行为或已知限制，请改用普通 Issue 反馈：

- **工具会写入 `.stignore` 文件**：这是核心功能。非预览模式下会替换目标文件并生成 `.bak.<时间戳>` 备份（轮转 ≤3）。
- **扫描会读取全盘文件名**：扫描仅读取文件名与路径，不上传扫描结果；工具不会回传同步目录的路径或内容。
- **PowerShell 遗留版需要 STA 线程**：脚本已自动以 `powershell -STA` 重启自身，若仍打不开属兼容性问题而非安全漏洞（Flutter 版无此要求）。
- **规则集误伤真实文件**：如某条规则不小心忽略了不该忽略的文件，请用 `规则请求` Issue 模板反馈。

## 已知安全设计

- 扫描 / 应用全程本地进行，**不上传**扫描结果与本机路径。
- 工具在网络上仅有三项**用户主动触发**的只读/下载行为：检查忽略规则集更新（GitHub raw）、检查应用更新（GitHub Releases API）、下载更新归档（GitHub Releases）；不会在后台静默联网或回传数据。
- 一键更新会下载发布方 `.zip.sha256` sidecar（≤512 B），对归档做流式 SHA256 校验，并由 PowerShell 助手在解压前二次复核；同时检查归档条目路径，拒绝绝对路径 / 盘符 / `..` 越界（zip-slip）。校验不通过即删除归档并中止，绝不解压覆盖应用目录（BUG-5，v1.33.1 修复）。旧版 Release 缺 sidecar 时回退为 zip 魔数 + 200 MiB 上限校验。请仅从官方 Releases 渠道获取更新。
- 非「强制」模式下，Apply 前会弹出确认框，避免误写大量路径。
- 替换操作先备份，备份轮转最多保留 3 份，避免无限堆积。
- 运行时产物 `config/stignore-paths.json`、`config.json`、`*.bak.*` 均已加入 `.gitignore`，不会被误提交。
- PowerShell 遗留版保持纯 ASCII，中文以 `\uXXXX` 转义存储，避免编码被篡改导致的解析异常。
