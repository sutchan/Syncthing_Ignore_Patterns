<p align="center"><img src="docs/assets/logo-128.png" alt="SyncthingIgnoreGUI" width="104" height="104"></p>

# Syncthing Ignore Patterns

> A curated, ready-to-use `.stignore` rule set: 21 categories · 328 patterns that exclude system files, caches, build artifacts, and app data.

![Version](https://img.shields.io/badge/version-v1.33.1-blue)
![CI](https://github.com/sutchan/Syncthing_Ignore_Patterns/actions/workflows/ci.yml/badge.svg)
![Updated](https://img.shields.io/badge/updated-2026--11--19-brightgreen)
![License](https://img.shields.io/badge/license-MIT-green)
![Categories](https://img.shields.io/badge/categories-21-blueviolet)

[English](#english) | [中文](README.md)

---

## English

- ✅ **21 categories / 328 patterns** covering system files, caches, build artifacts, databases, and more
- ✅ **Zero-config**: drop it at the sync folder root and it works
- ✅ **Bilingual docs** plus a batch-sync GUI tool
- ✅ **Actively maintained** as the ecosystem evolves

> The `Updated` date in the `.stignore` header (`2026-11-19`) is the ruleset revision date and its version is `v1.18.6`; the tool release version lives in CHANGELOG (currently `v1.33.1`). One tracks "ruleset revision", the other "tool release" — they may differ and that is expected.

> **GUI tool**: the Flutter desktop build (primary implementation, v1.33.1, actively maintained) is recommended. The legacy `SyncthingIgnoreGUI.ps1` (PowerShell) is in maintenance mode for compatibility only; new features land in the Flutter build. See [docs/feature-comparison.md](docs/feature-comparison.md) for the capability matrix.

### Quick Start

1. Download `.stignore` and place it at the **root** of your Syncthing sync folder
2. Restart Syncthing or trigger a rescan — patterns take effect on the next scan

You can also paste the contents into the Web UI (default `http://localhost:8384`) → folder → **Edit** → **Ignore Patterns** and save; it applies immediately.

To split patterns across files, use `// #include`:

```text
#include .stignore-base
// Your custom rules below
**/my-secret-folder
*.local
```

### Pattern Syntax

| Pattern | Description |
|---------|-------------|
| `(?d)` | Allow deletion when the blocked parent dir is removed |
| `(?i)` | Case-insensitive matching |
| `!` | Negation (re-include) |
| `*` / `**` | Single-level / multi-level wildcard |
| `//` | Comment |

### Categories

See the `.stignore` file for the full rule set:

| # | Category | Typical patterns |
|---|----------|------------------|
| 1 | System & OS Files | `$RECYCLE.BIN/`, `.DS_Store`, `Thumbs.db`, `desktop.ini`, `System Volume Information/` |
| 2 | Database Files | `ibdata1`, `*.ibd`, `pg_wal/`, `*.sqlite3`, `*.db-wal` (no blanket `*.db`) |
| 3 | Backup & Temp Files | `*.tmp`, `*.bak`, `.delete/`, `Backup_of_*`, `.stignore.bak.*` |
| 4 | App Data & Caches | `.dropbox.cache/`, `WeChat Files/`, `BaiduNetdiskDownload/`, `SteamLibrary/` (keeps `.stfolder/`, `.stversions`) |
| 5 | Version Control | `.svn/`, `.hg/` (`.git/` synced by default, keeps branch info) |
| 6 | Package Manager Caches | `node_modules/`, `.npm/`, `.venv/`, `.cargo/`, `.gradle/`, `.m2/`, `vendor/`, `.conda/`, `.uv/`, `.opam/` |
| 7 | Frontend Build Caches | `.next/`, `.nuxt/`, `.svelte-kit/`, `.vite/`, `.turbo/`, `.vercel/` |
| 8 | Python & Test Caches | `.pytest_cache/`, `.mypy_cache/`, `.ruff_cache/`, `.tox/`, `.ipynb_checkpoints/`, `.cypress/`, `.playwright/`, `.allure/` |
| 9 | C/C++ & Rust Builds | `CMakeCache.txt`, `CMakeFiles/`, `cmake-build-*/`, `.clangd/` |
| 10 | JVM & Scala Builds | `.bloop/`, `.metals/`, `.scala-build/`, `.mvn/` |
| 11 | IDE & Tool Caches | `.idea/`, `.history/`, `.terraform/`, `.terragrunt-cache/`, `.helm/`, `.kube/` |
| 12 | Editors & Dev Tools | `.vscode/` (keeps `settings.json`), `.vim/`, `*.swp`, `*~`, `.cursor/`, `.claude/`, `.windsurf/`, `.aider/`, `*.iml` |
| 13 | Archives & Partial Downloads | `*.part`, `*.aria2`, `*.crdownload`, `downloading/` |
| 14 | Virtualization & Containers | `*.vmdk`, `*.qcow2`, `*.ova`, `.docker/`, `.vagrant/`, `.buildkit/`, `.podman/`, `.containerd/` |
| 15 | Media & Player Caches | `Spotify/`, `iTunes/Album Artwork/`, `PotPlayerMini*`, `.Spotlight-V100/` |
| 16 | Lock & Log Files | `*.lock` (re-includes `Cargo.lock`, `package-lock.json`, `yarn.lock`), `*.log`, `nohup.out`, `.zsh_history`, `.bash_history` |
| 17 | Build Artifacts | `target/`, `dist/`, `build/`, `bin/`, `obj/`, `*.pyc`, `*.class`, `*.o` |
| 18 | Cache & Temp Directories | `(?i)**/cache/`, `temp/`, `tmp/`, `.cache/`, `thumbnails/`, `.eslintcache` |
| 19 | Browser & Electron Caches | `Code Cache/`, `GPUCache/`, `ShaderCache/`, `IndexedDB/`, `blob_storage/` |
| 20 | OS Temp & Cache Locations | `/tmp/`, `/var/tmp/`, `/var/cache/`, `/Windows/Temp/` (root-anchored) |
| 21 | AI Coding Assistants & Vibecoding | `.codex/`, `.gemini/`, `.qwen/`, `.codeium/`, `.continue/`, `.cline/`, `.roo/`, `.kilocode/`, `.cody/`, `.trae/`, `.junie/`, `.supermaven/`, `.opencode/`, `.goose/`, `.openhands/`, `.augment/`, `.tabnine/`, `.qoder/`, `.workbuddy/`, `.amp/` (tool data dirs only; not CLAUDE.md etc.) |

> Heads-up 1: `dist/`, `build/`, `bin/`, `target/`, `cache/`, `temp/` in categories 17–18 are generic names. If you need to sync a folder with one of those names, delete the matching line.
> Heads-up 2: category 18 uses `(?i)` for case-insensitive matching and matches **whole directory names only**, so `MyCacheFolder/`, `Template/` and `Tempura/` are safe.

### Customization Tips

```text
!**/keep-this/     // whitelist: force-sync a folder (overrides ignore rules)
(?i)**.jpg         // case-insensitive
(?d)**/temp/**     // allow deletion with parent dir
```

Use the "Ignore Patterns" preview in the Web UI to verify matches before saving.

### Batch Sync Tool

The project ships two implementations with identical behavior (scan / apply / backup rotation / bilingual UI / light & dark themes):

> **Two-track note**: both implementations share the same `.stignore` ruleset and docs. **The Flutter edition is the primary implementation (actively evolving)**; **the PowerShell edition is a legacy maintenance track (fix-only, no new features)** for environments without Flutter.

#### Option 1: Dart + Flutter Desktop (recommended, primary · v1.33.1)

Located in `app/`, built into a standalone `.exe` — no PowerShell required on the target machine:

```bash
cd app
flutter config --enable-windows-desktop
flutter pub get
flutter build windows        # output: build/windows/x64/runner/Release/SyncthingIgnoreGUI.exe
```

- **UI**: root / manifest-path inputs, Preview / Force / Backup toggles, Scan / Apply / Stop / Clear-log buttons, progress bar, results & log lists
- **Language / Theme**: switch `English` / `中文` and `Light` / `Dark` at the top-right, applied instantly
- **Scan**: one isolate per root (4 by default), skips `.git` and the rules-source dir, tolerates access-denied folders; blank root covers fixed + mapped network drives, UNC paths `\\server\share` accepted (v1.26.0)
- **Apply**: SHA-256 compare skips identical files, `.bak.<timestamp>` backup before writing, `<base>.bak.*` rotation ≤3, `Force` cleans stale paths
- **Standard rules**: bundled as `assets/.stignore`, loaded via `rootBundle` at runtime; sync that copy when rules change
- **Drag & drop**: drop a folder or a `.stignore` / `.json` file onto the window to fill the scan root / manifest path (v1.25.0)
- **Updates**: check & download the ignore ruleset online; the app itself can be checked in "About" and updated with one click (v1.25.0)
- **Requirements**: Windows 10/11 x64. The release archive **bundles** the Flutter AOT runtime and the Visual C++ runtime (`vcruntime140.dll` / `msvcp140.dll` / `vcruntime140_1.dll`) — no separate runtime install needed; unzip and run `SyncthingIgnoreGUI.exe`
- **Release package**: `SyncthingIgnoreGUI-vX.Y.Z-windows-x64.zip` contains `SyncthingIgnoreGUI.exe`, `flutter_windows.dll`, `data/` (`app.so` + `flutter_assets/`), the bundled `.stignore`, and the VC++ runtime DLLs; debug symbols (`*.pdb`/`*.exp`/`*.lib`) are **excluded**

#### Option 2: PowerShell WinForms (legacy · maintenance · v1.18.5)

`SyncthingIgnoreGUI.ps1` is a single self-contained script for environments without Flutter:

```powershell
.\SyncthingIgnoreGUI.ps1                                   # auto-restarts on an STA thread (required by WinForms)
powershell -STA -NoProfile -File .\SyncthingIgnoreGUI.ps1   # equivalent
```

- **Language / Theme**: top-left switch, applied live and persisted to `config.json`
- **Scan**: runspace pool (≤4 threads) with `-Filter .stignore`; blank root scans all fixed drives, drag & drop supported
- **Options / Manifest**: Preview / Force / Back-up; manifest defaults to `config/stignore-paths.json`
- **Live status**: while scanning, the status line shows roots done, files found, the **current directory** and elapsed time; results stream in
- **More**: background execution keeps the UI responsive, double-click a result to open it, **Stop** aborts the background job

```mermaid
flowchart LR
    A[Scan<br/>parallel drives / isolates] --> B[Manifest stignore-paths.json<br/>backup rotate ≤3]
    B --> C[Apply<br/>write rules, per-file backup ≤3]
```

**Backup rotation**: `.stignore.bak.<timestamp>` and `stignore-paths.json.bak.<timestamp>` each keep **at most 3** copies — older ones are deleted automatically.

### Further Reading

- [Configuration & Interface Reference](docs/project.md#11-配置与接口参考) — install/build commands, `settings.json` and `stignore-paths.json` fields, ruleset source priority, MethodChannel and HTTP interfaces, release assets
- [Feature Spec](docs/specs/stignore-gui-flutter/spec.md) · [Project Spec](docs/project.md) · [Performance](docs/performance.md) · [Feature Comparison](docs/feature-comparison.md)
- [Task List](docs/tasks.md) (open items) · [Completed Tasks](docs/tasks-done.md) · [Changelog](CHANGELOG.md)

### Contributing

- [Contributing Guide](.github/CONTRIBUTING.md) — ruleset conventions, architecture red lines, and PR workflow
- [Code of Conduct](.github/CODE_OF_CONDUCT.md) · [Security Policy](.github/SECURITY.md) · [Support](.github/SUPPORT.md)

### License

Released under the [MIT License](LICENSE) — full text in [`LICENSE`](LICENSE).
