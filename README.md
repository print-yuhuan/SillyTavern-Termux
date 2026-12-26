<div align="center">

# SillyTavern-Termux

**在 Android 手机上用 Termux 安装和管理 [SillyTavern](https://github.com/SillyTavern/SillyTavern)**

[![Termux on Android](https://img.shields.io/badge/Android-Termux-3DAA73?style=flat-square&logo=android&logoColor=white)](https://termux.dev/)
[![脚本版本](https://img.shields.io/badge/Version-2026.12.27-3478C5?style=flat-square)](./Menu.sh)
[![非商业许可](https://img.shields.io/badge/License-Custom%20NC-7357B8?style=flat-square)](./LICENSE)
[![GitHub Stars](https://img.shields.io/github/stars/print-yuhuan/SillyTavern-Termux?style=flat-square&logo=github)](https://github.com/print-yuhuan/SillyTavern-Termux)

[快速上手](#-快速上手) · [菜单功能](#-菜单功能) · [备份与恢复](#-备份与恢复) · [常见问题](#-常见问题) · [社区与支持](#-社区与支持)

</div>

## 🚀 快速上手

酒馆运行在手机上。你可以在 Termux 的中文菜单中启动和维护酒馆，在浏览器里聊天、管理角色卡和世界书。模型服务和 API 密钥需自行准备。

### 1. 安装 Termux

建议使用 Android 7.0 或更高版本。从 [GitHub Releases](https://github.com/termux/termux-app/releases) 或 [F-Droid](https://f-droid.org/packages/com.termux/) 安装 Termux，首次打开时等待初始化完成。已安装的用户可直接进入下一步。

### 2. 一键部署

确认信任[安装脚本](./Install.sh) 后，将下方命令复制到 Termux 执行。重装前请先停止酒馆并[备份数据](#-备份与恢复)。

> 命令会覆盖 **`~/Install.sh`**。如果 `~/Install.sh` 或 `~/Menu.sh` 是你自己的脚本，请先移到其他位置。

```bash
cd ~ && curl -fLO https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/Install.sh && sleep 3 && bash Install.sh
```

下载完成后会等待 **3 秒** 再开始安装。安装器和菜单连续访问 GitHub、重试下载或重试安装 npm 依赖时，等待间隔均为 **3 秒**。

安装器会升级 Termux 软件包。若提示找不到 `curl`，请先运行 `pkg install curl`。

### 3. 启动酒馆

1. 安装完成后按任意键进入主菜单，按 <kbd>1</kbd> 启动酒馆。
2. 等待终端显示访问地址，在手机浏览器中打开。默认地址为 [http://127.0.0.1:8000/](http://127.0.0.1:8000/)，以终端输出为准。
3. 在酒馆的「API 连接」中选择服务商和模型，按需填写服务地址和密钥。

**停止服务**时，回到启动酒馆的 Termux 会话，按 <kbd>Ctrl</kbd> + <kbd>C</kbd>。回到主菜单后，按 <kbd>0</kbd> 退出。

**下次使用**时，新开的 Termux Bash 会话会尝试自动打开菜单，仍需按 <kbd>1</kbd> 启动酒馆。若菜单没有出现，可手动运行以下命令。

```bash
bash ~/Menu.sh
```

<details>
<summary><b>安装前检查</b> · 系统、网络、空间与存储权限</summary>

- **系统**　从 GitHub 下载时，在 Assets 中选择适合设备的 APK。不确定架构时可选 `universal` 包。更新 Termux 时建议沿用原渠道，详见 [Termux 安装说明](https://github.com/termux/termux-app#installation)。
- **环境**　请使用普通 Termux 会话，确保主目录可写，`$PREFIX` 为 `/data/data/com.termux/files/usr`。
- **网络**　安装需要访问 Termux 软件源、GitHub、`raw.githubusercontent.com` 和 npm 软件源。
- **空间**　运行 `df -h "$HOME"` 查看可用空间，给 Git 历史、依赖、缓存和后续聊天数据留出余量。
- **权限**　暂不授权共享存储也能继续安装。导入或导出备份、下载 Discord 前，请在 Android 设置中为 Termux 授权。

</details>

<details>
<summary><b>安装过程</b> · 会修改哪些文件？重装时会保留什么？</summary>

[Install.sh](./Install.sh) 按以下顺序执行。安装中断时请先排查报错，再重新运行部署命令。

1. 检查 Termux 环境、运行状态和共享存储，保留已有内容的 `~/storage`。
2. 保留现有镜像配置，按需选择官方镜像，运行 `pkg update` 和 `pkg upgrade`。
3. 补齐 Git、curl、zip、unzip、`flock`（util-linux）、Node.js 和 npm。缺少 Node.js 时优先安装长期支持版。
4. 保留可用的 `~/.termux/font.ttf`，否则尝试下载并校验 Maple Mono NF CN。字体下载失败不影响后续安装。
5. 将官方 `release` 分支克隆到临时目录，校验后移入 `~/SillyTavern`。重装时复用有效的 Git 安装，无法确认目录归属时保留原文件并停止。
6. 安装 [Menu.sh](./Menu.sh) 到 `~/Menu.sh`。已有菜单通过语法检查且达到最低版本要求时直接复用，替换旧菜单前会保存副本。
7. 依次检查 `~/.bashrc`、`~/.bash_profile` 和 `~/.profile`，避免重复添加菜单自启动项。需要新增时选用第一个已有文件，均不存在时使用 `~/.bashrc`。
8. 按酒馆 `package.json` 中的 Node.js 版本要求安装生产依赖，最多尝试三次，保留 npm 缓存。成功后再写入新增的菜单自启动项。

</details>

## 📋 菜单功能

按数字键选择菜单，按 `0` 返回或退出。`5 → 3` 表示在主菜单按 `5`，再按 `3`。确认时按 `y` 或 `Y`，取消按 `n`。看到「回车」提示时，输入完整编号或数值后再按回车。

| 主菜单 | 常用操作 |
| :--- | :--- |
| `1` [启动酒馆](#3-启动酒馆) | 在当前会话运行服务 |
| `2` [更新酒馆](#-更新酒馆与切换版本) | 更新到官方 `release` 分支，或从旧版本返回该分支 |
| `3` [酒馆配置](#-局域网与配置) | 开关局域网访问、调整内存、恢复启动文件和配置 |
| `4` [酒馆插件](#-公有与私有插件) | 为所有用户或指定用户安装、卸载插件 |
| `5` [系统维护](#-备份与恢复) | 备份与恢复、[修复依赖或切换版本](#-更新酒馆与切换版本) |
| `6` [脚本管理](#-脚本更新与卸载) | 更新脚本、查看更新日志、卸载酒馆 |
| `7` [关于脚本](#-社区与支持) | 查看作者信息、加群交流、邮件反馈、获取 Discord |

> [!IMPORTANT]
> **维护前请先停止酒馆。** 安装、更新、修改配置、增删插件、备份恢复和版本切换都与酒馆共用运行锁。请回到启动服务的会话按 `Ctrl+C`，等服务退出后再操作。

### 🔄 更新酒馆与切换版本

操作前请备份数据，并单独保存本地代码修改。不同版本的插件、配置和用户数据格式可能不兼容。

- **更新酒馆**　主菜单按 `2`。脚本获取 `origin/release` 并检查分支、本地提交和修改。已有的 `release` 分支只在能安全快进时更新。
- **切换版本**　进入 `5 → 7`，按 `1` 查看版本标签，按 `2` 选择版本，按 `3` 查看帮助。输入序号并回车，核对标签后按 `y` 确认。拉取失败时会标明使用本地标签。切换后处于分离 HEAD 状态，需要保留的提交请先用分支保存。
- **修复依赖**　用 `5 → 1` 查看依赖版本，用 `5 → 2` 更新 Termux 软件包、补齐工具并安装酒馆依赖。若更新或切换后 npm 安装失败，代码可能已经改变，请先修复再启动。

### 🔧 局域网与配置

只在本机使用时，无需开启网络监听。要从另一台设备访问，请进入 `3 → 1`「局域网配置项」。

> [!WARNING]
> 开启监听会将白名单中已有的 `127.0.0.1` 改为 `0.0.0.0/0`，允许所有 IPv4 来源，范围可能超出本地子网。请仅在可信的 Wi-Fi 或个人热点中使用，不要将端口暴露到公网。

1. **设置密码。** 在本机为所有账户设置密码。若需先启用账户功能，请先断开外部网络，在本机完成密码设置后再接入局域网。
2. **开启监听。** 停止酒馆，选择 `1. 开启网络监听` 并确认。脚本会同时开启 `listen`、`enableUserAccounts` 和 `enableDiscreetLogin`。
3. **连接设备。** 选择 `3. 获取内网地址`，重启酒馆。在同一网络的另一台设备上打开显示的地址，如 `http://192.168.1.100:8000/`。协议和端口以实际配置为准。连接失败时可按 `4` 查看帮助。
4. **关闭监听。** 停止酒馆，选择 `2. 关闭网络监听`，再重新启动。此操作仅关闭 `listen`，保留账户认证和现有白名单。需要还原白名单时，请核对配置备份。

<details>
<summary><b>调整内存或恢复配置</b> · 主菜单 3 的其他选项</summary>

- **`3 → 2` 修改内存限制**　输入 1024–8192 MB 的整数。设置保存在 `~/.st-memory-limit`，下次启动通过 `NODE_OPTIONS` 设置 V8 老生代堆上限，进程总内存可能更高。旧版写入 `start.sh` 的标准参数会自动迁移。
- **`3 → 3` 恢复启动文件**　校验酒馆目录中的 `start.sh.bak`，通过 Bash 语法检查后替换 `start.sh`。
- **`3 → 4` 恢复配置文件**　校验 `config.yaml.bak` 后替换整个 `config.yaml`，请先另存需要保留的新设置。

首次修改监听且尚无备份时，脚本会备份 `~/SillyTavern/config.yaml`。脚本使用酒馆安装的 `yaml` 模块解析配置。顶层必须是映射，布尔值请用 `true` 或 `false`，避免在待修改字段上使用 YAML 锚点。

</details>

### 🧩 公有与私有插件

进入 `4. 酒馆插件`，按 `1` 安装或按 `2` 卸载。先输入范围编号并回车，再选择插件。

- **公有（`1`）**　所有用户共用，安装在 `public/scripts/extensions/third-party/`。
- **私有（`2` 起）**　仅所选用户使用，安装在 `data/<用户名>/extensions/`。列表按用户目录名排序，含 `default-user`。用户增减后编号可能变化，请核对用户名。

以上路径均相对于 `~/SillyTavern/`。安装时可先查看详情，已有同名目录会保留。**卸载列表会重新编号**，确认后会删除所选目录及其中的本地修改，其他范围的副本不受影响。

<details>
<summary><b>查看 7 款可安装插件</b> · 编号、用途与版本要求</summary>

| 安装编号与插件 | 用途与要求 |
| :--- | :--- |
| `1` [酒馆助手](https://github.com/N0VI028/JS-Slash-Runner) | 渲染交互界面，运行脚本，管理变量和世界书。需 SillyTavern 1.13.0+ |
| `2` [记忆表格](https://github.com/muyoou/st-memory-enhancement) | 在聊天补全模式下编辑记忆表格、导入模板并配置提示词注入。参见[使用教程](https://github.com/muyoou/st-memory-enhancement/wiki) |
| `3` [自定义模型](https://github.com/LenAnderson/SillyTavern-CustomModels) | 补充 OpenAI、Claude 和 Google/Gemini 连接的模型名，需有对应服务权限 |
| `4` [小白X](https://github.com/RT15548/LittleWhiteBox) | 提供剧情记忆、变量、绘图、语音和小白 OS。需 SillyTavern 1.14+ |
| `5` [柏宝书](https://github.com/baibai-git/ST-BaiBai-Book) | 自动摘要、分层总结与时间线管理。需 SillyTavern 1.12.13+，请启用记忆引擎 |
| `6` [提示词模板](https://github.com/zonde306/ST-Prompt-Template) | 用 EJS 处理提示词、变量和消息，模板可执行 JavaScript |
| `7` [龙血玄黄·数据库](https://github.com/AlbusKen/shujuku) | 管理剧情表格与纪要，同步世界书。使用酒馆预设 API 生成时需酒馆助手，请勿与同功能脚本版同时运行 |

</details>

完成后重启酒馆并刷新网页，在「扩展设置」中检查启用状态。仅加载可信的脚本和模板，使用绘图、语音等外部服务前请核对发送内容。详见[插件说明与资料来源](./docs/plugin-content.md)。

### 💾 备份与恢复

停止酒馆后，从主菜单按下表操作。备份统一存放在手机共享存储的 `/storage/emulated/0/SillyTavern/` 目录中。

| 备份类型 | 导出 | 导入 | 适用场景 |
| :--- | :---: | :---: | :--- |
| 酒馆数据 | `5 → 3` | `5 → 5` | 保留聊天、角色卡、用户设置和插件 |
| 酒馆本体 | `5 → 4` | `5 → 6` | 同时保留程序、配置、Git 历史和本地修改 |

> [!WARNING]
> **ZIP 未加密**，可能包含聊天记录、账户凭据和 API 密钥，请勿公开分享。本体备份还包含可执行脚本，请仅恢复可信来源的文件。

**导出前**，确认 Termux 主目录和共享存储各能容纳一份压缩包。脚本会先打包校验，再复制到共享存储，同名文件不会被覆盖。若写入失败，请查看终端提示的私有副本位置。

**恢复前**，先导出当前数据。将 ZIP 放入上述目录，选择对应的导入项，输入文件序号并回车。确认前请核对替换范围。

- **酒馆数据** · `SillyTavern-Data_YYYYMMDD_HHMMSS.zip`

  导出时打包实际存在的 `data/` 和 `public/`。导入时需要已有酒馆目录，脚本会整体替换压缩包中列出的目录，保留其他目录和根目录的 `config.yaml`。

- **酒馆本体** · `SillyTavern_YYYYMMDD_HHMMSS.zip`

  导入时会整体替换 `~/SillyTavern/`。如果备份缺少 `data/`，继续恢复会移除现有用户数据。本体包不含顶层 `node_modules/` 中的依赖，也不含主目录下的菜单和内存设置。

**恢复本体后**，建议联网执行 `5 → 2` 修复依赖，再启动酒馆，检查聊天记录、配置和插件。

<details>
<summary><b>恢复失败时如何处理？</b></summary>

- **空间不足**　除现有文件外，Termux 主目录还需容纳一份 ZIP 及其全部解压内容。
- **校验失败**　检查压缩包是否完整，有无异常路径、符号链接、特殊文件、重复条目或加密内容。本体备份还会检查项目文件和 Node.js 版本要求。
- **替换失败**　脚本会尝试整组回滚。若提示回滚未完成，请保留终端列出的 `.st_rollback.*` 和 `.st_restore.*` 副本，核对内容后再处理。

</details>

### 📦 脚本更新与卸载

`6. 脚本管理` 用于管理本项目的脚本。更新 SillyTavern 本体请使用主菜单 `2`。

- **`6 → 1` 菜单脚本更新**　按远程 [.env](./.env) 中的版本号分别检查 `~/Install.sh` 和 `~/Menu.sh`。仅下载更高版本或补齐缺少的安装脚本。全部通过语法和版本校验后再替换，失败时尝试回滚。菜单更新成功后自动重启。
- **`6 → 2` 查看更新日志**　查看当前菜单内置的历史记录。
- **`6 → 3` 一键卸载酒馆**　删除 `~/SillyTavern` 及其中的数据、配置和插件，清理能识别的项目脚本、内存设置和菜单自启动项。**卸载不可撤销，请先导出并核对备份。**

卸载会保留 Termux、已安装的软件包、字体、个人 `~/.env`、无关启动配置及共享存储中的备份。无法确认酒馆目录归属时会停止卸载，无法识别的同名脚本会保留。

<details>
<summary><b>版本号相同，怎样获取仓库里的菜单改动？</b></summary>

常规更新会跳过同版本脚本，重装也会复用兼容的菜单。要手动更新，请先停止酒馆并退出菜单，核对本地文件与[仓库中的 Menu.sh](./Menu.sh)。确认 `~/Menu.sh` 属于本项目后，将它移到其他位置备份，再运行[部署命令](#2-一键部署)。安装器会补齐缺少的菜单。验证新菜单后，再迁移个人修改。

仓库中的 [.env](./.env) 是公开的版本与资源清单。脚本只读取约定字段，不执行清单内容，也不会写入或删除个人 `~/.env`。

</details>

## ❓ 常见问题

<details>
<summary><b>下载失败或安装中断，怎样继续？</b></summary>

先看终端最后报错的步骤。`pkg` 失败时检查 Termux 软件源，克隆或脚本下载失败时检查 GitHub 与 `raw.githubusercontent.com` 的连接，npm 失败时检查软件源、剩余空间和 Node.js 版本。

curl 错误 `6` 表示域名解析失败，`7` 表示无法连接，`28` 表示请求超时。遇到 GitHub 限流时请停止重试，按服务端提示等待。

解决问题后重新运行[部署命令](#2-一键部署)。若提示现有酒馆目录无效，请先备份，再核对 `.git`、`server.js` 和 `package.json`，避免直接删除或覆盖原目录。

</details>

<details>
<summary><b>提示已有服务运行，或锁文件一直存在怎么办？</b></summary>

检查其他 Termux 会话。已有服务可直接使用原地址，或在原会话按 `Ctrl+C` 停止。若有维护任务正在执行，请等它完成。进程退出后系统会释放锁，`~/.st_run.flock` 可以长期存在，无需手动删除。

</details>

<details>
<summary><b>浏览器打不开酒馆、切到后台就断开，或模型没有响应？</b></summary>

- **本机打不开**　核对终端显示的地址、协议和端口。脚本优先通过 `bash start.sh` 启动服务，缺少启动文件时使用 `npm start`。若启动失败，请检查终端报错。
- **后台断开**　Android 可能限制后台进程。唤醒锁不可用时，请保持 Termux 在前台。
- **其他设备打不开**　检查[局域网设置](#-局域网与配置)、热点隔离和白名单。切换网络后请重新获取内网地址，也可在 Android 的 Wi-Fi 详情中查看。
- **页面正常，模型无响应**　核对 API 地址、模型名称、密钥和服务商返回的错误信息。

</details>

<details>
<summary><b>出现 EBADENGINE、缺少依赖或 YAML 校验失败怎么办？</b></summary>

用 `5 → 1` 查看 Node.js 和 npm 版本。出现 `EBADENGINE` 时，请按酒馆 `package.json` 的 `engines.node` 要求选择兼容版本，再执行 `5 → 2` 修复依赖。

首次启动前可能还没有 `config.yaml`，请先启动一次再停服配置。若仍无法解析，请检查缩进、重复键、字段类型和备份内容。

</details>

<details>
<summary><b>无法访问备份目录，或导入时找不到文件？</b></summary>

检查 Termux 的存储权限、`~/storage/shared` 和[备份目录](#-备份与恢复)。核对 ZIP 文件名前缀、后缀和导入类型是否匹配。已有内容的 `~/storage` 会保留，请先确认其中是否有个人文件，避免直接重建目录。

</details>

<details>
<summary><b>Git 提示有本地修改或无法快进怎么办？</b></summary>

在 Termux 中运行以下只读命令，检查分支、提交和改动。先备份私有数据、保存代码修改，并处理未完成的 Git 操作，再重试更新。

```bash
git -C "$HOME/SillyTavern" status --short --branch
git -C "$HOME/SillyTavern" log -5 --oneline --decorate
```

</details>

## 💬 社区与支持

| 用途 | 入口 |
| :--- | :--- |
| 安装与使用交流 | [QQ 一群 · 807134015](https://qm.qq.com/q/Z1kk7tCrcG) · [QQ 二群 · 1039656113](https://qm.qq.com/q/jgakXZz3Xi) |
| 问题反馈与功能建议 | [GitHub Issues](https://github.com/print-yuhuan/SillyTavern-Termux/issues) · [print.yuhuan@gmail.com](mailto:print.yuhuan@gmail.com) |
| Discord 频道 | [酒馆](https://discord.gg/sillytavern) · [类脑](https://discord.gg/odysseia) · [旅程](https://discord.gg/elysianhorizon) · [棱镜](https://discord.gg/prismairp) |
| 更多资源 | [SillyTavern 官方文档](https://docs.sillytavern.app/) · [Reddit 社区](https://reddit.com/r/SillyTavernAI) · [项目发布页](https://github.com/print-yuhuan/SillyTavern-Termux/releases) |

反馈时请附上设备型号、Android 和 Termux 版本、脚本和酒馆版本、出错步骤及相关日志。**分享前请遮盖密钥、令牌、账户信息和聊天内容。**

<details>
<summary><b>如何从菜单获取 Discord 或加入社群？</b></summary>

进入 `7 → 4`「资源获取」，按 `2` 查看酒馆社群，输入频道编号并回车。若系统无法打开浏览器，请手动复制显示的链接。

需要安装 Discord 时，选择 `1. 应用安装` → `1. 安装 Discord`。当前提供 [Discord 348.10 - Stable](https://github.com/print-yuhuan/SillyTavern-Termux/releases/tag/Discord_348.10-Stable)，适用于 arm64-v8a、Android 7.0+ 设备。

菜单会校验 SHA-256 摘要和 APK 结构，复用通过校验的同名文件。若已有其他同名文件，请先移动或重命名。若系统安装器没有弹出，可在文件管理器中打开已校验的 `/storage/emulated/0/Download/Discord.apk`。

</details>

## 🧪 回归测试

欢迎通过 [Pull Request](https://github.com/print-yuhuan/SillyTavern-Termux/pulls) 提交改进。请说明改动、验证环境、测试结果和未覆盖项。Shell 脚本与 `.env` 使用 LF 换行。

<details>
<summary><b>在 Linux 或 WSL 中运行测试</b></summary>

以普通用户进入仓库根目录，准备 Bash、Python 3、Git、Node.js、npm、GNU coreutils、findutils、awk、`cmp`、`flock` 和 Info-ZIP 的 `unzip`。将 `ST_REVIEW_YAML_DIR` 改为本机已有的 `yaml` 包目录。

```bash
bash -n Install.sh
bash -n Menu.sh
ST_REVIEW_YAML_DIR="$HOME/SillyTavern/node_modules/yaml" python3 -m unittest discover -s tests -v
git diff --check
```

测试使用独立临时目录、本地 Git 仓库和模拟下载，真实 npm 用例以离线模式运行。未指定路径且系统找不到 `yaml` 时，相关测试会跳过。请检查失败、错误和跳过数量。修改脚本后，请在 Android 的 Termux 环境中用隔离数据验证相关操作。

</details>

## 📄 许可与致谢

项目由 **欤歡（print-yuhuan）** 维护。脚本和文档遵循[自定义非商业许可](./LICENSE)。非商业使用、修改和分发须保留署名与完整许可，并注明所做的修改。项目禁止商业用途，不提供商业授权。

- 感谢 [SillyTavern](https://github.com/SillyTavern/SillyTavern)（AGPL-3.0）和 [Termux](https://termux.dev/) 的开发团队，以及提供反馈、测试和改进的用户。
- [MapleMono.ttf](./MapleMono.ttf) 为 [subframe7536](https://github.com/subframe7536) 开发的 [Maple Mono NF CN](https://github.com/subframe7536/maple-font)，按 SIL Open Font License 1.1 分发，完整版权与许可见 [MapleMono-OFL.txt](./MapleMono-OFL.txt)。
- 感谢 KAKAA、青空莉想做舞台少女的狗、木悠、LSR、LenAnderson、biex、柏柏、zonde306、Albus 等作者。第三方插件和预设的署名及许可见[插件说明](./docs/plugin-content.md#署名与许可)。

---

<div align="center">

[↑ 回到顶部](#sillytavern-termux)

</div>
