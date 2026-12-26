<div align="center">

# SillyTavern-Termux

**安卓设备上的 SillyTavern 一站式部署与管理解决方案**

[![GitHub Stars](https://img.shields.io/github/stars/print-yuhuan/SillyTavern-Termux.svg?style=for-the-badge&logo=github)](https://github.com/print-yuhuan/SillyTavern-Termux)
[![License](https://img.shields.io/badge/License-Custom%20NC-blue.svg?style=for-the-badge)](https://github.com/print-yuhuan/SillyTavern-Termux/blob/main/LICENSE)
[![Version](https://img.shields.io/badge/Version-2026.12.25-brightgreen.svg?style=for-the-badge)](https://github.com/print-yuhuan/SillyTavern-Termux/blob/main/Menu.sh)
[![Platform](https://img.shields.io/badge/Platform-Termux%20(Android)-orange.svg?style=for-the-badge&logo=android)](https://termux.dev/)
[![QQ一群](https://img.shields.io/badge/QQ一群-807134015-blue?style=for-the-badge&logo=tencentqq)](https://qm.qq.com/q/Z1kk7tCrcG)
[![QQ二群](https://img.shields.io/badge/QQ二群-1039656113-blue?style=for-the-badge&logo=tencentqq)](https://qm.qq.com/q/jgakXZz3Xi)

[项目简介](#-项目简介) • [快速上手](#-快速上手) • [菜单功能](#-菜单功能) • [备份与恢复](#-备份与恢复) • [常见问题](#-常见问题) • [最近更新](#-最近更新) • [社区与支持](#-社区与支持) • [回归测试](#-回归测试)

</div>

---

## 📖 项目简介

**SillyTavern-Termux** 用两个独立的 Bash 脚本，在 Android 的 Termux 中安装和管理 [SillyTavern](https://github.com/SillyTavern/SillyTavern)。酒馆服务运行在手机上，浏览器提供聊天、角色卡、世界书和扩展界面。连接模型所需的服务地址、权限和密钥由你自行配置。

- [Install.sh](./Install.sh) 准备 Termux 软件包、终端字体和酒馆本体，安装 npm 依赖并配置菜单自启动。
- [Menu.sh](./Menu.sh) 提供七个中文菜单，支持启动、更新、配置、插件管理、备份恢复、版本切换和脚本管理。
- [.env](./.env) 是公开的版本与资源清单。脚本只读取约定的字段，不执行清单内容，也不写入或删除用户的 `$HOME/.env`。

当前脚本版本为 **2026.12.25**。`INSTALL_VERSION`、`MENU_VERSION`、`MIN_MENU_VERSION` 均为 `2026122501`，菜单更新日期 `UPDATE_DATE` 为 `2026-12-25`。酒馆本体、插件和 Discord 安装包各自独立更新。

> **已有用户请注意**　本次整理沿用原版本号。常规更新只下载版本更高的脚本，重新安装也会复用兼容的菜单。已有同版本的用户可能无法自动获取本次修改。需要手动替换时请先阅读[脚本更新与卸载](#-脚本更新与卸载)。

## 🚀 快速上手

### 1. 安装 Termux

建议在 Android 7.0 或更高版本上使用官方 GitHub 或 F-Droid 发行版。请按设备架构和系统版本选择安装包，已有 Termux 时优先沿用原下载渠道。安装前可查阅 [Termux 安装说明](https://github.com/termux/termux-app#installation)。

| 下载渠道 | 获取方式 |
|:---|:---|
| [GitHub Releases](https://github.com/termux/termux-app/releases) | 在发布页的 Assets 中选择适用于设备的 APK，不确定架构时可选 `universal` 包 |
| [F-Droid](https://f-droid.org/packages/com.termux/) | 通过 F-Droid 客户端或应用详情页安装 |

首次打开 Termux，等待初始化完成。请使用普通 Termux 会话，安装器检查 `$PREFIX` 是否为 `/data/data/com.termux/files/usr`，并要求主目录可写。

- **网络**需要访问 Termux 软件源、GitHub、`raw.githubusercontent.com` 和 npm 软件源。
- **空间**要容纳 Git 历史、程序文件、依赖、缓存及后续用户数据。可运行 `df -h "$HOME"` 查看可用空间。安装大小和耗时随版本、设备和网络变化。
- **Node.js** 优先安装长期支持版。以目标版本 `package.json` 的 `engines.node` 为准，例如 SillyTavern 1.20.1 要求 Node.js 20 或更高版本。
- **共享存储**用于导出、导入和下载 Discord。拒绝授权后仍可继续安装，使用这些功能前请在 Android 设置中为 Termux 授权。

### 2. 复制一条命令安装

如果已有酒馆，请先停止服务并备份。若 `~/Menu.sh` 是自己的同名脚本，请先移到其他位置。确认信任[安装脚本源码](./Install.sh)后，将下面整段复制到 Termux 执行。

```bash
(
  file=$(mktemp "$HOME/.st-install.XXXXXX") || exit 1
  trap 'rm -f -- "$file"' EXIT
  curl -q -fsSL --proto '=https' --proto-redir '=https' \
    --connect-timeout 10 --max-time 120 --max-filesize 2097152 \
    --speed-limit 1024 --speed-time 30 --retry 2 --retry-delay 10 \
    -o "$file" 'https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/Install.sh' || exit 1
  if ! bash -n "$file" || [ "$(grep '^INSTALL_VERSION=' "$file")" != 'INSTALL_VERSION=2026122501' ]; then
    echo '安装脚本校验失败，请核对仓库中的安装说明。' >&2
    exit 1
  fi
  sleep 10 && bash "$file"
)
```

命令在临时文件中校验语法和版本，不覆盖 `~/Install.sh`。请使用当前仓库中的完整命令，版本不匹配时先检查来源。连续访问 GitHub 时会有至少 10 秒的等待。遇到限流请停止重复操作，按服务端提示稍后再试。

<details>
<summary><b>安装的八个步骤，以及重装时会保留的内容</b></summary>

1. 检查 Termux 环境、运行状态和共享存储。已有内容的 `~/storage` 会保留。
2. 保留现有镜像配置，按需选择官方镜像，执行 `pkg update` 和 `pkg upgrade`。这一步会升级 Termux 软件包。
3. 补齐 Git、curl、zip、unzip、`flock`（util-linux）、Node.js 和 npm。
4. 保留可用的 `~/.termux/font.ttf`。需要时下载并校验 Maple Mono NF CN。字体下载失败时仍可继续安装。
5. 将官方 `release` 分支克隆到临时目录，检查后移入 `~/SillyTavern`。重装会复用有效的 Git 安装。已有目录无法确认时保留原文件并停止。
6. 安装 `~/Menu.sh`，复用语法有效且达到最低版本要求的菜单。替换旧文件时先保存副本。
7. 按顺序检查 `~/.bashrc`、`~/.bash_profile`、`~/.profile`，避免重复写入。需要新增时选用第一个已有文件，均不存在时使用 `~/.bashrc`。
8. 按目标 Node.js 要求安装生产依赖，最多尝试三次，保留 npm 缓存。依赖安装成功后再写入新增的菜单自启动项。

</details>

### 3. 启动、访问与停止

1. 安装完成后按任意键进入菜单，再按 `1` 启动酒馆。打开新的 Termux Bash 会话时会尝试自动进入**菜单**，酒馆服务仍需手动启动。
2. 等待终端显示服务地址，在本机浏览器打开该地址。默认可试 [http://127.0.0.1:8000/](http://127.0.0.1:8000/)。在酒馆的「API 连接」中配置服务商、模型和密钥。
3. 要停止服务，返回启动它的 Termux 会话按 `Ctrl+C`。按提示回到菜单后可再次启动，主菜单按 `0` 退出脚本。

如未自动进入菜单，可随时手动打开。

```bash
bash "$HOME/Menu.sh"
```

## 📋 菜单功能

主菜单和多数子菜单按一次数字键即可选择。出现「回车」提示或输入内存值时，请输入完整数字再按回车。确认操作按 `y` 或 `Y`，取消按 `n`。菜单中的 `0` 用于返回上一级或退出。屏幕较窄时插件分类会换行，软键盘遮挡内容时可收起键盘或上滑查看。

| 主菜单 | 操作 |
|:---|:---|
| `1. 启动酒馆` | 在当前会话启动服务，检查本体、启动脚本、依赖路径和运行锁 |
| `2. 更新酒馆` | 获取 `origin/release`，检查本地修改并安全快进，安装对应依赖 |
| `3. 酒馆配置` | 设置局域网监听和内存上限，从备份恢复启动文件或配置文件 |
| `4. 酒馆插件` | 查看插件详情，按公有或指定用户范围安装、卸载 |
| `5. 系统维护` | 查看和修复依赖，导出或导入数据、本体，切换酒馆版本 |
| `6. 脚本管理` | 检查安装脚本和菜单更新，查看更新日志，卸载酒馆 |
| `7. 关于脚本` | 查看作者信息、加群、邮件反馈，获取 Discord 和社群链接 |

> **先停服再维护。** 安装、更新、修改配置、插件安装卸载、备份恢复和版本切换等操作共用运行锁。脚本优先使用 `bash start.sh`，缺少启动文件时使用 `npm start`。唤醒锁不可用时请保持 Termux 在前台。Android 的后台限制仍可能中止服务。

### 🔧 局域网与配置

进入 `3. 酒馆配置` → `1. 局域网配置项`。

1. **先保护账户。** 仅在可信 Wi-Fi 或个人热点使用。先从本机为所有账户设置密码。若需先开启账户功能，请先断开外部网络，在本机完成密码设置后再接入局域网。
2. 停止酒馆，选择 `1. 开启网络监听` 并确认。脚本将 `listen`、`enableUserAccounts` 和 `enableDiscreetLogin` 设为 `true`，把现有白名单中的 `127.0.0.1` 改为 `0.0.0.0/0`。**该规则允许所有 IPv4 来源，范围可超出本地子网。** 请勿将端口暴露到公网。
3. 选择 `3. 获取内网地址`，重新启动酒馆，在同一网络的另一台设备上访问，例如 `http://192.168.1.100:8000/`。协议和端口以实际配置为准。无法连接时查看 `4. 内网连接帮助`。
4. 不再需要外部访问时，停止酒馆并选择 `2. 关闭网络监听`，重新启动。此操作只关闭 `listen`，保留账户认证和现有白名单。需要恢复先前白名单时请核对配置备份。

脚本用酒馆安装的 `yaml` 模块解析并验证 `~/SillyTavern/config.yaml`，首次修改监听且没有备份时保存 `config.yaml.bak`。配置顶层必须是映射，布尔开关请使用 `true` 或 `false`，避免对待修改的字段使用 YAML 锚点。

| `3. 酒馆配置` 的其他选项 | 说明 |
|:---|:---|
| `2. 修改内存限制` | 输入 1024–8192 MB 的整数，写入 `~/.st-memory-limit`。下次启动通过 `NODE_OPTIONS` 设置 V8 老生代堆上限，进程总内存可能更高。旧版写入 `start.sh` 的标准参数会自动迁移 |
| `3. 恢复启动文件` | 使用酒馆目录中已有的 `start.sh.bak`，通过 Bash 语法检查后替换 `start.sh` |
| `4. 恢复配置文件` | 使用已有的 `config.yaml.bak`，通过 YAML 校验后替换整个配置文件。恢复前另存需要保留的新设置 |

### 🧩 公有与私有插件

停止酒馆，进入 `4. 酒馆插件` → `1. 安装插件` 或 `2. 卸载插件`。先输入范围编号并按回车。

| 范围 | 插件根目录 |
|:---|:---|
| `1` 公有，所有用户共用 | `~/SillyTavern/public/scripts/extensions/third-party/` |
| `2` 起为私有，仅所选用户 | `~/SillyTavern/data/<用户名>/extensions/` |

私有列表按现有用户目录名排序，包含 `default-user`，忽略以 `.` 或 `_` 开头的目录、普通文件和符号链接。编号可能随用户增减变化，操作前请核对用户名。没有用户目录时仍可选公有范围。

| 安装编号与插件 | 菜单署名 | 功能与要求 |
|:---|:---|:---|
| 1. [酒馆助手](https://github.com/N0VI028/JS-Slash-Runner) | KAKAA、青空莉想做舞台少女的狗 | 交互渲染、脚本、变量与世界书，需要 SillyTavern 1.13.0+ |
| 2. [记忆表格](https://github.com/muyoou/st-memory-enhancement) | 木悠，配套预设作者 LSR | 聊天补全模式下编辑记忆表格、导入模板并配置注入，见[上游教程](https://github.com/muyoou/st-memory-enhancement/wiki) |
| 3. [自定义模型](https://github.com/LenAnderson/SillyTavern-CustomModels) | LenAnderson | 补充 OpenAI、Claude 和 Google/Gemini 连接的模型名，需有对应服务权限 |
| 4. [小白X](https://github.com/RT15548/LittleWhiteBox) | biex | 剧情记忆、变量、绘图、语音与小白 OS，需要 SillyTavern 1.14+ |
| 5. [柏宝书](https://github.com/baibai-git/ST-BaiBai-Book) | 柏柏 | 自动摘要、分层总结和时间线，需要 SillyTavern 1.12.13+，请启用记忆引擎 |
| 6. [提示词模板](https://github.com/zonde306/ST-Prompt-Template) | zonde306 | 使用 EJS 处理提示词、变量及消息，模板可执行 JavaScript |
| 7. [龙血玄黄·数据库](https://github.com/AlbusKen/shujuku) | Albus | 剧情表格、纪要及世界书同步。使用酒馆预设 API 生成时需要酒馆助手，请勿与同功能脚本版同时运行 |

- **安装**时按上表编号查看详情并确认。脚本先克隆到所选范围的临时目录，检查插件清单文件和目标路径。已有同名目录时保留原文件。
- **卸载**时使用当前范围内重新排列的编号，输入后按回车并确认。所选目录及其本地修改将被删除，其他范围的同名副本保留。
- **使用**时重新启动酒馆并刷新网页，在扩展设置里检查启用状态。只加载可信脚本或模板，使用绘图、语音等外部服务前请核对发送内容。完整来源、作者与许可见[插件说明](./docs/plugin-content.md)。

### 💾 备份与恢复

进入 `5. 系统维护`。所有备份都保存在手机共享存储 `/storage/emulated/0/SillyTavern/`。导出时按需创建目录，导入时按文件名区分类型。

| 导出 / 导入编号 | ZIP 文件名 | 范围 |
|:---|:---|:---|
| `3` / `5` 酒馆数据 | `SillyTavern-Data_YYYYMMDD_HHMMSS.zip` | 包含实际存在的 `data/` 和 `public/`，可含聊天、角色卡、用户设置及公有和私有插件。根目录的 `config.yaml` 不在其中 |
| `4` / `6` 酒馆本体 | `SillyTavern_YYYYMMDD_HHMMSS.zip` | 整个 `~/SillyTavern/`，包括现有数据、配置、Git 历史和本地修改，排除顶层 `node_modules/` 中的依赖。如需保留主目录里的菜单和内存设置，请自行另存 |

> **ZIP 未加密，可能包含聊天、凭据和密钥。** 请妥善保管，不要将备份上传到公开反馈渠道。本体备份还包含可执行脚本，只恢复可信来源的文件。

1. **导出。** 先停止服务，再选择备份类型。Termux 主目录和共享存储各需容纳一份压缩包。脚本先打包并校验，再复制到共享存储、比对内容并改名。同名备份不会被覆盖。写入失败时请查看终端显示的私有副本位置。
2. **选择备份。** 建议先导出现状。把待恢复的 ZIP 放入上面的目录，进入对应导入项，在按修改时间排列的列表中输入序号并回车。导入数据需要已有酒馆目录。
3. **核对覆盖范围。** 数据导入会整体替换包内列出的目录，其他目录保留。本体导入会整体替换酒馆目录。若现有酒馆有 `data/` 而本体备份缺少它，脚本会再次询问，继续将移除现有用户数据。
4. **等待校验和替换。** 除现有文件外，Termux 主目录还需容纳一份 ZIP 和全部解压内容。脚本先复制到私有目录，检查路径、空间和压缩包完整性，再临时解压。本体还会检查项目文件和 Node.js 要求。异常路径、符号链接、特殊文件、重复条目或加密备份可能导致中止。
5. **检查结果。** 替换失败时脚本尝试整组回滚。若提示回滚未完成，请保留终端列出的 `.st_rollback.*` 和 `.st_restore.*` 副本，先核对内容。恢复本体后建议联网执行 `5 → 2` 修复依赖，再启动并检查聊天、配置和插件。

### 🔄 更新酒馆与切换版本

操作前请备份数据和代码修改。不同版本的插件、配置和用户数据格式可能不兼容。

- **更新本体**选择主菜单 `2. 更新酒馆`。脚本获取 `origin/release`，检查当前分支、本地提交和修改。已有 `release` 只做安全快进。处在旧标签时可以用此入口回到 `release`。
- **切换版本**选择 `5. 系统维护` → `7. 酒馆版本切换`。按 `1` 查看标签，按 `2` 选择版本，按 `3` 查看帮助。输入当前列表中的序号，回车后再确认。标签拉取失败时会注明列表来自本地。切换标签后处于分离 HEAD 状态，若需保留本地提交，请先用分支保存。
- **依赖恢复**在 `5. 系统维护` 中按 `1` 查看依赖版本，按 `2` 更新 Termux 软件包、补齐工具并安装酒馆依赖。更新或切换代码后若 npm 安装失败，代码可能已变化，修复成功后再启动。

### 📦 脚本更新与卸载

| `6. 脚本管理` | 行为 |
|:---|:---|
| `1. 菜单脚本更新` | 从远程 `.env` 读取版本，分别比较 `~/Install.sh` 和 `~/Menu.sh`。缺少安装脚本时可补装。先校验全部待更新脚本的语法和版本，再替换文件。失败时尝试回滚，菜单更新成功后自动重启 |
| `2. 查看更新日志` | 查看当前菜单内置的历史更新记录 |
| `3. 一键卸载酒馆` | 确认后删除通过检查的 `~/SillyTavern` 及其数据、配置和插件，清理能识别的项目脚本、内存设置和菜单自启动项 |

**需要同版本修改时**，先停止酒馆并退出菜单，核对[仓库中的 Menu.sh](./Menu.sh) 与本地内容。确认 `~/Menu.sh` 属于本项目后，可将它移到其他位置保留，再执行上方安装命令。安装器会补齐缺少的菜单。验证新菜单后再迁移个人改动。临时安装命令不会改写已有的 `~/Install.sh`。若「菜单脚本更新」无法读取本地版本，请先核实同名文件的来源。

**卸载不可撤销。** 请先导出备份并确认文件可用。卸载保留 Termux、已安装的软件包、字体、个人 `~/.env`、无关启动配置及共享存储中的导出备份。无法确认酒馆目录归属时会停止卸载，无法识别的同名脚本会保留。

### ℹ️ 关于脚本与资源

`7. 关于脚本` 中的 `1` 至 `3` 分别显示作者信息、加群入口和邮件反馈。选择 `4. 资源获取` 后可使用以下功能。

- `1. 应用安装` → `1. 安装 Discord` 获取 [Discord 348.10 - Stable](https://github.com/print-yuhuan/SillyTavern-Termux/releases/tag/Discord_348.10-Stable)（arm64-v8a，Android 7.0+）。菜单校验 SHA-256 摘要和 APK 结构后，尝试打开系统安装器。已通过校验的同名文件会直接复用，其他同名文件需先自行移动。若未弹出安装界面，可在文件管理器中打开已校验的 `/storage/emulated/0/Download/Discord.apk` 并按系统提示确认。
- `2. 酒馆社群` 提供酒馆、类脑、旅程和棱镜四个频道。输入编号并回车。若系统没有可用的浏览器或邮件应用，请手动复制显示的链接或收件地址。

---

## ❓ 常见问题

<details>
<summary><b>下载失败或安装中断，如何继续？</b></summary>

请先看失败步骤。`pkg` 报错时检查 Termux 软件源，克隆和脚本下载失败时检查 GitHub 与原始文件域名，npm 报错时检查软件源、剩余空间和 Node.js 版本。curl 错误 `6` 表示域名解析失败，`7` 表示无法连接，`28` 表示请求超时。

解决原因后重新执行安装命令。不要删除原有酒馆目录或直接用新仓库覆盖它。若提示现有目录无效，请先备份，再核实 `.git`、`server.js` 和 `package.json`。

</details>

<details>
<summary><b>提示已有服务运行，或浏览器无法访问怎么办？</b></summary>

先检查其他 Termux 会话。已有服务请使用原地址，或在原会话按 `Ctrl+C` 停止。等待其他维护操作结束后再试。`~/.st_run.flock` 可以长期存在，进程退出后系统会释放锁，无需手动删除该文件。

先从本机检查终端打印的地址和端口，再检查其他设备的网络、热点隔离和白名单。获取内网地址失败时可查看 Android 的 Wi-Fi 详情。若能打开页面但模型没有响应，请单独核对 API 设置和服务商返回信息。

</details>

<details>
<summary><b>出现 EBADENGINE、缺少依赖或 YAML 校验失败怎么办？</b></summary>

用 `5 → 1` 查看 Node.js 和 npm 版本。出现 `EBADENGINE` 时按报错中的版本范围选择兼容环境，避免强制跳过检查。执行 `5 → 2` 修复依赖。首次启动前可能还没有 `config.yaml`，请先启动一次再停服配置。若仍无法解析，请检查缩进、重复键、字段类型及备份文件内容。

</details>

<details>
<summary><b>备份目录不可用，或看不到导入文件怎么办？</b></summary>

检查 Termux 的存储权限、`~/storage/shared` 和备份目录。已有内容的 `~/storage` 会保留，请先确认其中是否有个人文件，避免直接重建目录。核对 ZIP 文件名前缀及后缀、所选导入类型、存储空间和文件权限。把损坏的压缩包改名无法修复内容。

</details>

<details>
<summary><b>提示 Git 有本地修改或无法快进怎么办？</b></summary>

在 Termux 命令行运行以下只读命令，检查当前分支、提交和改动。请先备份私有数据，并妥善保存自己的代码修改。若存在未完成的 Git 操作，请先处理再重试。

```bash
git -C "$HOME/SillyTavern" status --short --branch
git -C "$HOME/SillyTavern" log -5 --oneline --decorate
```

</details>

---

## 🆕 最近更新

**v2026.12.25**

- 选择 `1. 启动酒馆` 即可直接运行 SillyTavern。升级后旧启动设置自动失效，无需手动清理文件。
- 重装时会检查菜单版本，先校验再替换过旧的菜单。酒馆正在运行时，安装器会提示先停止服务。
- 更新酒馆时会检查本地修改和提交，只有能安全快进时才更新已有的 `release` 分支。依赖安装失败后保留 npm 缓存重试。
- 备份前检查符号链接和本体文件，恢复前检查目标目录与运行锁。配置文件恢复失败时保留原文件。

**v2026.10.16**

- 👥 **多用户插件**：安装与卸载先选择范围，`1` 固定为公有目录，其余按用户名排序；私有插件分别管理，卸载仅影响所选范围
- 🧩 **插件说明**：统一简介、核心亮点、使用须知与参考文档，按实际功能补充安全提示
- 🎨 **插件配色**：保留完善后的文案，插件菜单、详情页标题和正文配色对照 `cc0e75b` 恢复
- ✍️ **格式与署名**：区分插件作者与配套预设作者；七个插件统一使用 `© 2026 {copyright_owner}. All rights reserved.` 页脚，另行保留已确认的许可说明；记忆表格交流反馈使用“官方Q群：1030109849”

**v2026.10.15 更新内容：**

- 🧩 **新增插件**：新增 [龙血玄黄·数据库](https://github.com/AlbusKen/shujuku)，开发作者 Albus，支持安装与卸载
- 🛡️ **监听与认证**：使用 YAML 解析、校验和原子替换修改配置；关闭监听保留账户认证，修改后重启酒馆生效
- 🔒 **维护互斥**：恢复、更新、依赖修复、版本切换和卸载与启动共用系统锁，请先停止运行中的酒馆再维护
- 🔧 **版本与内存**：切换前检查目标版本的 Node.js 要求；内存限制独立保存，自动迁移旧设置，更新后继续生效
- 🧪 **安装与输入**：校验现有酒馆本体；自启动检测排除注释并检查写入结果；修复超长数字校验、输入结束循环和 Android 内网地址前缀

**v2026.10.14 更新内容：**

- 🔒 **启动恢复**：启动锁改用系统 `flock` 锁，相关进程结束后自动释放；升级前遗留的空锁目录会自动清理，仍在运行的服务会阻止重复启动
- 🔧 **依赖完善**：安装与依赖修复补齐 `util-linux`，提供 `flock` 命令；目录权限或系统锁错误会单独提示
- 📦 **Discord 更新**：[348.10 - Stable（348010）](https://github.com/print-yuhuan/SillyTavern-Termux/releases/tag/Discord_348.10-Stable)，安装包适用于 arm64-v8a 设备，最低要求 Android 7.0，脚本下载链接已同步更新

**v2026.10.13 更新内容：**

- 🛡️ **安装与恢复保护**：保留现有非 Git 安装，拒绝无效本体与符号链接备份，目录替换失败时整组回滚
- 🧪 **产物校验**：下载与自更新校验成功后才替换，备份打包或校验失败不会提示成功
- 🔧 **维护修复**：依赖修复接入酒馆模块安装，检查目标版本的 Node.js 要求，兼容带空格的备份文件名
- 🔗 **进程与网络**：仅清理本次启动会话的服务，下载统一设置超时、低速检测和重试
- 🧩 **插件与作者**：新增 [小白X](https://github.com/RT15548/LittleWhiteBox)、[柏宝书](https://github.com/baibai-git/ST-BaiBai-Book)、[提示词模板](https://github.com/zonde306/ST-Prompt-Template)，支持安装与卸载；[记忆表格](https://github.com/muyoou/st-memory-enhancement) 补齐木悠、LSR 两位开发作者，模型插件统一命名为“自定义模型”
- ✍️ **署名格式**：开发作者优先使用中文名，无中文名时保留英文，多位作者用顿号分隔；版权署名使用英文，项目与插件说明的版权年份统一为 © 2026
- 🎯 **酒馆社群**：[酒馆频道](https://discord.gg/sillytavern)、[类脑频道](https://discord.gg/odysseia)、[旅程频道](https://discord.gg/elysianhorizon)、[棱镜频道](https://discord.gg/prismairp)，共 4 项，输入频道编号后回车即可选择
- 💬 **加群交流**：现有群统一命名为 [QQ一群（807134015）](https://qm.qq.com/q/Z1kk7tCrcG)，新增 [QQ二群（1039656113）](https://qm.qq.com/q/jgakXZz3Xi)；作者信息展示两个群号，加群交流支持选择一群或二群，文档中的加群入口同步更新
- 🖌️ **字体致谢与许可**：感谢 [subframe7536](https://github.com/subframe7536) 提供 [Maple Mono](https://github.com/subframe7536/maple-font) 字体，作者信息中同步展示字体来源与许可；仓库附带上游原始许可证 [MapleMono-OFL.txt](./MapleMono-OFL.txt)，字体按 SIL Open Font License 1.1 分发

> 完整更新内容可在菜单 `6. 脚本管理` → `2. 查看更新日志` 查看。

---

## 💬 社区与支持

<table>
<tr>
<td align="center" width="33%">
<img src="https://img.shields.io/badge/QQ一群-807134015-blue?style=for-the-badge&logo=tencentqq" alt="QQ一群"/>
<br><br>
<b>QQ一群</b>
<br>
<a href="https://qm.qq.com/q/Z1kk7tCrcG">点击加入 QQ一群</a>
<br><br>
<img src="https://img.shields.io/badge/QQ二群-1039656113-blue?style=for-the-badge&logo=tencentqq" alt="QQ二群"/>
<br><br>
<b>QQ二群</b>
<br>
<a href="https://qm.qq.com/q/jgakXZz3Xi">点击加入 QQ二群</a>
<br><br>
交流安装与使用经验
</td>
<td align="center" width="33%">
<img src="https://img.shields.io/badge/Email-print.yuhuan@gmail.com-red?style=for-the-badge&logo=gmail" alt="Email"/>
<br><br>
<b>邮件反馈</b>
<br>
<a href="mailto:print.yuhuan@gmail.com">发送邮件</a>
<br><br>
提交问题描述与建议
</td>
<td align="center" width="33%">
<img src="https://img.shields.io/badge/GitHub-Issues-black?style=for-the-badge&logo=github" alt="GitHub Issues"/>
<br><br>
<b>GitHub Issues</b>
<br>
<a href="https://github.com/print-yuhuan/SillyTavern-Termux/issues">提交反馈</a>
<br><br>
Bug 报告<br>功能请求<br>公开讨论
</td>
</tr>
</table>

反馈时请附上设备型号、Android 与 Termux 版本、脚本和酒馆版本、出错步骤及相关日志。分享前请遮盖 API 密钥、访问令牌、账户信息和聊天内容。

[项目主页](https://github.com/print-yuhuan/SillyTavern-Termux) · [历史发布资源](https://github.com/print-yuhuan/SillyTavern-Termux/releases) · [SillyTavern 官方文档](https://docs.sillytavern.app/) · [官方 Discord](https://discord.gg/sillytavern) · [Reddit 社区](https://reddit.com/r/SillyTavernAI)

## 🧪 回归测试

请在 Linux 或 WSL 中以普通用户进入本仓库根目录。准备 Bash、Python 3、Git、Node.js、npm、GNU coreutils、findutils、awk、`cmp`、`flock` 和 Info-ZIP 的 `unzip`。将 `ST_REVIEW_YAML_DIR` 指向已有的 `yaml` 包目录，按实际路径调整。

```bash
bash -n Install.sh
bash -n Menu.sh
ST_REVIEW_YAML_DIR="$HOME/SillyTavern/node_modules/yaml" python3 -m unittest discover -s tests -v
git diff --check
```

测试使用独立临时目录、本地 Git 仓库和模拟下载，真实 npm 用例以离线模式运行。未指定路径且系统找不到 `yaml` 时，相关测试会跳过。验收时请检查失败、错误和跳过数量，并在 Android 的真实 Termux 环境中用隔离数据核对本次修改后的脚本。

欢迎通过 [Pull Request](https://github.com/print-yuhuan/SillyTavern-Termux/pulls) 提交改进。请同时说明改动、验证环境、测试结果及未覆盖项，Shell 脚本与 `.env` 使用 LF 换行。

## 📄 许可与致谢

- 本项目由 **欤歡（print-yuhuan）** 维护，脚本及文档遵循[自定义非商业许可](./LICENSE)。非商业使用、修改和分发须保留署名与完整许可，并注明所做的修改。项目禁止商业用途，不提供商业授权。
- 感谢 [SillyTavern](https://github.com/SillyTavern/SillyTavern)（AGPL-3.0）和 [Termux](https://termux.dev/) 的开发团队，以及提供反馈、测试和改进的用户。
- [MapleMono.ttf](./MapleMono.ttf) 为 **Maple Mono NF CN**，由 [subframe7536](https://github.com/subframe7536) 开发，来源为 [Maple Mono](https://github.com/subframe7536/maple-font)。字体按 **SIL Open Font License 1.1** 分发，完整版权与许可见 [MapleMono-OFL.txt](./MapleMono-OFL.txt)。
- 感谢 KAKAA、青空莉想做舞台少女的狗、木悠、LSR、LenAnderson、biex、柏柏、zonde306、Albus 等作者。第三方插件与预设的署名和许可见[插件说明](./docs/plugin-content.md#署名与许可)。

---

<div align="center">

**Made with ❤️ by 欤歡**

[⬆ 回到顶部](#sillytavern-termux)

</div>
