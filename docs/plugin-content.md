# 插件说明规范与资料来源

[返回项目首页](../README.md) · [安装与卸载范围](#安装与卸载范围) · [署名与许可](#署名与许可) · [使用须知与资料来源](#使用须知与资料来源) · [终端展示规范](#终端展示规范)

在主菜单选择 `4. 酒馆插件`。下表列出安装菜单的固定编号、上游仓库和安装后的目录名。酒馆网页中的扩展名可能与菜单简称不同，可在对应目录的 `manifest.json` 中查看 `display_name`。

| 安装编号 | 插件与上游仓库 | 目录名 |
|:---:|:---|:---|
| 1 | [酒馆助手](https://github.com/N0VI028/JS-Slash-Runner) | `JS-Slash-Runner` |
| 2 | [记忆表格](https://github.com/muyoou/st-memory-enhancement) | `st-memory-enhancement` |
| 3 | [自定义模型](https://github.com/LenAnderson/SillyTavern-CustomModels) | `SillyTavern-CustomModels` |
| 4 | [小白X](https://github.com/RT15548/LittleWhiteBox) | `LittleWhiteBox` |
| 5 | [柏宝书](https://github.com/baibai-git/ST-BaiBai-Book) | `ST-BaiBai-Book` |
| 6 | [提示词模板](https://github.com/zonde306/ST-Prompt-Template) | `ST-Prompt-Template` |
| 7 | [龙血玄黄·数据库](https://github.com/AlbusKen/shujuku) | `shujuku` |

## 安装与卸载范围

请先停止运行中的酒馆。安装、卸载与酒馆运行及其他维护操作共用运行锁。进入 `1. 安装插件` 或 `2. 卸载插件` 后，输入范围编号并按回车。

| 范围编号 | 可用范围 | 插件根目录 |
|:---:|:---|:---|
| 1 | 公有，所有用户共用 | `$HOME/SillyTavern/public/scripts/extensions/third-party/` |
| 2 起 | 私有，仅所选用户 | `$HOME/SillyTavern/data/<用户名>/extensions/` |

用户列表按目录名排序。菜单只读取 `data` 下一级的用户目录，忽略普通文件、符号链接及名称以 `_` 或 `.` 开头的目录。`default-user` 和其他用户一样参与编号。新增或移除用户后，编号可能变化，请以当前显示的用户名为准。

- **安装**时按上表中的单键编号查看详情，按 `y` 或 `Y` 确认。脚本先将仓库下载到当前范围的临时目录，检查清单与目标路径后再移入正式目录。已有同名目录时保留原文件。私有安装只在已有用户目录中按需创建 `extensions`。
- **卸载**时按当前范围的目录列表重新编号。请核对范围与插件名，输入卸载编号并按回车，再按 `y` 或 `Y` 确认。卸载会删除所选目录及其中的本地修改，其他范围的同名目录保留。
- **返回**时选择 `0`。若要切换用户，先从插件列表返回范围选择页。完成操作后重新启动酒馆，刷新网页，在扩展设置中检查启用状态。

> 公有与私有范围决定插件文件的安装位置。插件可执行的脚本以及绘图、语音、模型等服务仍可能接触聊天内容或凭据。仅启用来源可信的扩展、脚本和模板，使用外部服务前请核对发送内容。

## 署名与许可

详情页保留项目原有的作者显示及 `© 2026 {copyright_owner}. All rights reserved.` 页脚。页脚用于展示，具体授权范围、上游版权年份及第三方声明以各插件随附文件为准。

| 插件 | 详情页署名 | 页脚署名 | 上游许可与说明 |
|:---|:---|:---|:---|
| 酒馆助手 | KAKAA、青空莉想做舞台少女的狗 | N0VI028 | [PolyForm Noncommercial 1.0.0](https://github.com/N0VI028/JS-Slash-Runner/blob/main/LICENSE) |
| 记忆表格 | 木悠，配套预设作者 LSR | muyoou、lesser | [清单](https://github.com/muyoou/st-memory-enhancement/blob/master/manifest.json)中的作者为 `muyoo`，仓库账号为 `muyoou` |
| 自定义模型 | LenAnderson | LenAnderson | [清单署名](https://github.com/LenAnderson/SillyTavern-CustomModels/blob/master/manifest.json) |
| 小白X | biex | biex | [Apache License 2.0 及附加署名条款](https://github.com/RT15548/LittleWhiteBox/blob/main/docs/LICENSE.md)，上游版权为 © 2025 biex |
| 柏宝书 | 柏柏 | BaiBai | [清单署名](https://github.com/baibai-git/ST-BaiBai-Book/blob/main/manifest.json) |
| 提示词模板 | zonde306 | zonde306 | [GNU AGPL-3.0](https://github.com/zonde306/ST-Prompt-Template/blob/main/LICENSE) |
| 龙血玄黄·数据库 | Albus | Albus | 沿用原作者署名。[上游清单](https://github.com/AlbusKen/shujuku/blob/main/manifest.json)的 `author` 字段为 `Cline (AI Assisted)` |

记忆表格、自定义模型、柏宝书和龙血玄黄·数据库的现有资料未确认独立许可证。涉及再分发或修改时，请先核对上游授权。

## 使用须知与资料来源

### 酒馆助手

[插件清单](https://github.com/N0VI028/JS-Slash-Runner/blob/main/manifest.json)要求 SillyTavern **1.13.0 或更新版本**，作者字段为 `KAKAA`。插件可渲染交互界面、执行 JavaScript，操作变量、世界书与消息。即使使用 iframe，脚本仍可能读取 API 密钥、聊天记录和设置。导入前请查阅[上游安全提示](https://github.com/N0VI028/JS-Slash-Runner/blob/main/README.md)和[酒馆助手文档](https://n0vi028.github.io/JS-Slash-Runner-Doc/)。

### 记忆表格

酒馆中显示为「记忆增强表格」，仅适用于**聊天补全模式**。可编辑人物、事件和物品表格，保存模板，配置提示词注入及数据展示。替换模板前先备份数据。安装与排错见[上游说明](https://github.com/muyoou/st-memory-enhancement/blob/master/README.md)和[使用教程](https://github.com/muyoou/st-memory-enhancement/wiki)，插件官方Q群为 `1030109849`。

使用 LSR 配套预设时，请按预设说明配置提示词模板、世界书、正则及消息条数限制。包括 [Extension-MessageLimit](https://github.com/SillyTavern/Extension-MessageLimit) 在内的配套工具仅按方案需要安装。

### 自定义模型

[上游说明](https://github.com/LenAnderson/SillyTavern-CustomModels/blob/master/README.md)列出 OpenAI、Claude 和 Google/Gemini 三类连接。先配置可用接口，再在扩展设置中填写服务商支持的模型名。模型访问权限和实际可用性由接口服务决定。

### 小白X

[安装说明](https://github.com/RT15548/LittleWhiteBox/blob/main/README.md)要求 SillyTavern **1.14 或更新版本**。可按需启用剧情记忆与规划、角色卡图库、变量与任务、绘图、语音和小白 OS。配置说明见「扩展设置 → 小白X → 功能文档」或[上游用户文档](https://github.com/RT15548/LittleWhiteBox/blob/main/docs/user/index.md)。

上游给出的署名格式为 `Based on LittleWhiteBox by biex`。修改、再分发和第三方资源的声明见 [COPYRIGHT](https://github.com/RT15548/LittleWhiteBox/blob/main/docs/COPYRIGHT) 和 [NOTICE](https://github.com/RT15548/LittleWhiteBox/blob/main/docs/NOTICE)。

### 柏宝书

[插件清单](https://github.com/baibai-git/ST-BaiBai-Book/blob/main/manifest.json)要求 SillyTavern **1.12.13 或更新版本**。在设置中打开「柏宝书 · 记忆引擎」后，可自动生成摘要、分层总结，管理人物、物品和时间线。摘要可跟随主 API，副 API 和向量记忆均为可选功能。记忆随聊天保存，删除聊天前请先备份。迁移与配置见[上游说明](https://github.com/baibai-git/ST-BaiBai-Book/blob/main/README.md)。

### 提示词模板

在扩展设置中启用 Prompt Template 后，可使用 EJS 动态处理提示词、角色卡、世界书和消息。模板能在发送提示词前及收到模型回复后执行 JavaScript。导入模板时请检查代码，也要留意模型输出中的可执行语句。详见[中文说明](https://github.com/zonde306/ST-Prompt-Template/blob/main/README_CN.md)、[功能文档](https://github.com/zonde306/ST-Prompt-Template/blob/main/docs/features_cn.md)和[接口参考](https://github.com/zonde306/ST-Prompt-Template/blob/main/docs/reference_cn.md)。

### 龙血玄黄·数据库

菜单安装插件版，用于管理剧情表格与纪要、同步世界书并按需检索记忆。请勿与同一功能的用户脚本同时运行。[插件入口](https://github.com/AlbusKen/shujuku/blob/main/src/entry-extension.ts)说明，酒馆助手为可选依赖。缺少酒馆助手时，聊天和世界书等功能可使用酒馆原生接口。「使用酒馆预设 API 生成」需要酒馆助手，也可改用自定义 API。迁移前请备份聊天和世界书。

## 终端展示规范

- **安装列表**保留七个插件各自的名称和分类颜色。窄屏时将分类移到下一行，宽屏时按显示列对齐。卸载列表使用蓝色编号和绿色名称，返回项为黄色。
- **详情页**依次展示仓库地址、插件简介、核心亮点、使用须知、安全提示、参考文档、交流反馈、插件名称、开发作者、预设作者、版权和许可。安全提示、文档、反馈、预设作者与许可按实际资料显示。
- **主标题**中酒馆助手为绿色、记忆表格为蓝色、自定义模型为紫色，其余为青色。简介标题为青色，亮点标题为蓝色。仓库地址、使用须知、安全提示、参考文档和交流反馈标题为黄色。
- **正文**中酒馆助手的简介为绿色，记忆表格和自定义模型的亮点为绿色，其余说明正文为白色。链接使用终端默认前景色。插件名称为青色，作者为绿色，版权与许可为紫色加粗。
- **维护说明**中保留作者昵称的原始大小写，分开标注插件作者与预设作者。功能和须知用「·」分项，规划中的功能不列为现有能力。更新安装列表时，同步核对详情、卸载名称、[插件测试](../tests/test_plugins.py)和 [README](../README.md)。
