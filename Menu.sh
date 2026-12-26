#!/data/data/com.termux/files/usr/bin/bash
# =========================================================================
# SillyTavern-Termux 菜单主脚本（GitHub）
# =========================================================================

# ==== 彩色输出定义 ====
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
BRIGHT_BLUE='\033[1;94m'
BRIGHT_MAGENTA='\033[1;95m'
NC='\033[0m'

# ==== 版本与远程资源 ====
# 菜单版本号用于数值比较，发布更新时递增。
MENU_VERSION=2026122702
UPDATE_DATE="2026-12-27"
UPDATE_CONTENT="
===============================================
SillyTavern-Termux 更新日志 2026-12-27
===============================================

  ● 一键部署命令精简为一行，安装器和菜单的 GitHub 请求及下载重试间隔统一为 3 秒
  ● npm 依赖安装失败后等待 3 秒再重试，最多尝试三次
  ● 优化 README 导航、操作说明和常见问题，历史更新可在本菜单查看

===============================================
SillyTavern-Termux 更新日志 2026-12-25
===============================================

  ● 启动只运行 SillyTavern，旧版设置无需手动修改
  ● 配置菜单精简为四项，恢复文件前检查备份并保留原文件直至替换成功
  ● 重装时升级过旧的菜单，安装与卸载均保留用户主目录的 .env
  ● 更新酒馆前检查本地修改，依赖安装重试不再清空 npm 缓存
  ● 加强备份与恢复的路径检查，运行时拒绝并发恢复

===============================================
SillyTavern-Termux 更新日志 2026-10-16
===============================================

  ● 插件安装与卸载支持公有及多用户私有目录，按序号选择用户范围
  ● 依据上游文档与参考资料补全七个插件的介绍、亮点和使用须知
  ● 插件菜单与详情页配色严格对照 cc0e75b，保留现有文案与版权格式
  ● 区分插件与配套预设的要求和署名，保留上游许可说明
  ● 全部插件统一使用 © 2026 英文版权页脚，交流反馈使用「官方Q群」

===============================================
SillyTavern-Termux 更新日志 2026-10-15
===============================================

  ● 新增龙血玄黄·数据库插件，开发作者 Albus
  ● 监听配置使用 YAML 校验和原子替换，关闭监听保留账户认证
  ● 恢复、更新、依赖修复、版本切换和卸载与运行会话共享锁
  ● 切换版本前检查目标 Node.js 要求，失败返回明确状态
  ● 内存限制独立保存并迁移旧设置，更新后继续生效
  ● 修复超长数字校验、输入结束循环和 Android 内网地址前缀
  ● 安装增加本体校验，自启动检测排除注释并检查写入结果

===============================================
SillyTavern-Termux 更新日志 2026-10-14
===============================================

本次更新修复异常退出后的启动锁恢复，并更新 Discord 应用安装资源。

  ● 启动锁改用系统 flock 锁，相关进程结束后自动释放，不再因残留目录无法启动
  ● 自动识别仍在运行的服务，安全清理旧版残留的空启动锁目录
  ● 正常退出及挂断会话时清理本次服务，安装与依赖修复补齐 util-linux
  ● Discord 安装包更新至 348.10 - Stable（348010）
  ● 当前安装包适用于 arm64-v8a 设备，最低系统要求为 Android 7.0
  ● 下载链接已切换至仓库新发布资源，附件名称仍为 Discord.apk

===============================================
SillyTavern-Termux 更新日志 2026-10-13
===============================================

本次更新完善安装、恢复与维护流程，并更新插件、社群与字体资源说明。

───────────────────────────────────────────────
【安装与数据保护】
───────────────────────────────────────────────
  ● 重新安装时保留现有非 Git 目录，避免误删用户数据
  ● 恢复前检查本体结构与符号链接，替换失败时整组回滚
  ● 导出备份增加打包结果与完整性检测，支持带空格的备份文件名
  ● 脚本、配置与字体先下载到临时文件，校验成功后才替换

───────────────────────────────────────────────
【维护与更新】
───────────────────────────────────────────────
  ● 自更新检查脚本语法、版本号与替换结果
  ● 修复依赖环境同时重装酒馆依赖，检查 Node.js 版本要求
  ● 启动与退出仅管理本次会话创建的服务进程
  ● 下载统一增加连接超时、总超时、低速检测与重试

───────────────────────────────────────────────
【酒馆插件】
───────────────────────────────────────────────
  ● 新增小白X、柏宝书、提示词模板，支持安装与卸载
  ● 记忆表格使用 muyoou/st-memory-enhancement 仓库，开发作者为木悠、LSR
  ● 模型插件统一命名为自定义模型
  ● 开发作者优先使用中文名，多位作者用顿号分隔；版权署名使用英文
  ● 项目与插件说明的版权年份统一更新为 © 2026

───────────────────────────────────────────────
【社群与字体资源】
───────────────────────────────────────────────
  ● 酒馆社群统一使用频道名称，输入频道编号后回车即可选择
  ● 提供酒馆、类脑、旅程与棱镜共 4 个频道
  ● 现有交流群统一命名为 QQ一群：807134015
  ● 新增 QQ二群：1039656113，并更新二群加群链接
  ● 作者信息展示两个群号，加群交流支持选择一群或二群
  ● 感谢 subframe7536 提供 Maple Mono 字体
  ● 作者信息新增字体项目与 SIL Open Font License 1.1 许可说明
  ● 仓库附带字体原始许可证，文档同步补充字体致谢

───────────────────────────────────────────────
【注意事项】
───────────────────────────────────────────────
  ⚠️ 回滚未完成时会显示副本位置，请保留副本并检查后再操作

===============================================
"
REMOTE_ENV_URL="https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/.env"
REMOTE_INSTALL_URL="https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/Install.sh"
REMOTE_MENU_URL="https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/Menu.sh"
QQ_GROUP_1="807134015"
QQ_GROUP_1_LINK="https://qm.qq.com/q/Z1kk7tCrcG"
QQ_GROUP_2="1039656113"
QQ_GROUP_2_LINK="https://qm.qq.com/q/jgakXZz3Xi"
FEEDBACK_EMAIL="print.yuhuan@gmail.com"

# ==== 通用函数 ====
# 单键菜单忽略上一次选择留下的换行。确认时仅接受明确的 y/Y。
read_key() {
    local key
    while IFS= read -rsn1 key; do
        if [[ -z "$key" || "$key" == $'\r' ]]; then
            [[ "$1" == confirm || "$1" == ans ]] || continue
            key=n
        fi
        printf -v "$1" '%s' "$key"
        printf '\n'
        return 0
    done
    printf '\n'
    return 1
}

invalid_choice() {
    echo -e "${RED}${BOLD}>> 无效选项，请重新输入。${NC}"
    [[ ! -t 0 ]] || sleep 0.5
}

press_any_key() {
    echo -e "${CYAN}${BOLD}>> 按任意键返回菜单…${NC}"
    IFS= read -rsn1 || :
}

# 清屏时保留回滚缓冲区。软键盘挤压高度时允许菜单自然滚动。
menu_screen() {
    local rows cols
    if [[ -t 1 && -t 0 ]]; then
        read -r rows cols < <(stty size 2>/dev/null)
        [[ "$cols" =~ ^[1-9][0-9]{0,3}$ ]] && COLUMNS=$cols
        if (( rows >= 12 )); then
            printf '\033[H\033[2J'
        elif (( rows < 5 )); then
            printf '%b>> 请收起软键盘或上滑查看菜单。%b\n' "$YELLOW$BOLD" "$NC"
        fi
    fi
}

menu_rule() {
    local width=${COLUMNS:-48} bar
    [[ "$width" =~ ^[1-9][0-9]{0,3}$ ]] || width=48
    (( width > 36 )) && width=36
    printf -v bar '%*s' "$width" ''
    printf '%b%s%b\n' "$CYAN$BOLD" "${bar// /=}" "$NC"
}

menu_title() {
    local title="$1" width="$2" available=${COLUMNS:-48}
    if (( available >= width + 10 )); then title="==== $title ===="; fi
    printf '%b%s%b\n' "$CYAN$BOLD" "$title" "$NC"
}

# 调用者必须是子 Shell；描述符随退出关闭，维护期间阻止启动与其他维护。
acquire_maintenance_lock() {
    local run_lock="$HOME/.st_run.flock" lock_status running_pid
    command -v flock >/dev/null 2>&1 || {
        echo -e "${RED}${BOLD}>> 缺少 flock，请先安装 util-linux。${NC}"; return 1;
    }
    if [ -L "$run_lock" ] || { [ -e "$run_lock" ] && [ ! -f "$run_lock" ]; }; then
        echo -e "${RED}${BOLD}>> 运行锁路径异常，已中止维护。${NC}"
        return 1
    fi
    if ! { exec {maintenance_fd}>>"$run_lock"; } 2>/dev/null; then
        echo -e "${RED}${BOLD}>> 无法打开运行锁，请检查主目录权限。${NC}"
        return 1
    fi
    if flock -n -E 75 "$maintenance_fd"; then
        :
    else
        lock_status=$?
        if [ "$lock_status" -eq 75 ]; then
            echo -e "${YELLOW}${BOLD}>> 酒馆或其他维护仍在运行，请先停止后重试。${NC}"
        else
            echo -e "${RED}${BOLD}>> 无法获取系统运行锁，已中止维护。${NC}"
        fi
        exec {maintenance_fd}>&-
        return 1
    fi
    if [ -d "$HOME/SillyTavern" ] && running_pid=$(find_running_st_service); then
        echo -e "${YELLOW}${BOLD}>> 检测到运行服务 PID=${running_pid}，请先停止后维护。${NC}"
        exec {maintenance_fd}>&-
        return 1
    fi
}

memory_limit_is_valid() {
    [[ "$1" =~ ^[0-9]{1,4}$ ]] && (( 10#$1 >= 1024 && 10#$1 <= 8192 ))
}

set_memory_limit() (
    local limit="$1" tmp
    memory_limit_is_valid "$limit" || return 1
    [[ ! -L "$HOME/.st-memory-limit" && ( ! -e "$HOME/.st-memory-limit" || -f "$HOME/.st-memory-limit" ) ]] || return 1
    tmp=$(mktemp "$HOME/.st-memory.XXXXXX") || return 1
    trap 'rm -f -- "$tmp"' EXIT
    printf '%s\n' "$((10#$limit))" > "$tmp" && mv -fT -- "$tmp" "$HOME/.st-memory-limit"
)

# 将旧菜单写入 start.sh 的限制迁入独立配置，再去除命令行覆盖参数。
migrate_memory_limit() {
    local start="$HOME/SillyTavern/start.sh" legacy
    [[ ! -L "$HOME/SillyTavern" && ! -L "$start" && ! -L "$HOME/.st-memory-limit" ]] || return 1
    [ -f "$start" ] || return 0
    legacy=$(sed -n 's/^[[:space:]]*node --max-old-space-size=\([0-9][0-9]*\) "server\.js" "\$@"[[:space:]]*$/\1/p' "$start" | head -n1)
    [ -n "$legacy" ] || return 0
    if [ ! -f "$HOME/.st-memory-limit" ]; then
        set_memory_limit "$legacy" || {
            echo -e "${RED}${BOLD}>> 旧内存设置无效或无法迁移，请重新设置内存限制。${NC}"
            return 1
        }
    fi
    # 更新前先保留已提交到旧版本的内存设置，避免提前修改干净的工作树。
    [ "${1:-}" = save-only ] && return 0
    sed -Ei 's/^([[:space:]]*node )--max-old-space-size=[0-9]+ ("server\.js" "\$@"[[:space:]]*)$/\1\2/' "$start"
}

apply_memory_limit() {
    local limit file="$HOME/.st-memory-limit"
    [[ -e "$file" || -L "$file" ]] || return 0
    [[ -f "$file" && ! -L "$file" ]] && limit=$(<"$file") && memory_limit_is_valid "$limit" || {
        echo -e "${RED}${BOLD}>> 内存设置无效，请重新设置内存限制。${NC}"; return 1;
    }
    export NODE_OPTIONS="${NODE_OPTIONS:+$NODE_OPTIONS }--max-old-space-size=$((10#$limit))"
}

# 备份与恢复都先写同目录临时文件，避免复制失败时截断原文件。
copy_config_file() (
    local source="$1" target="$2" tmp
    [ -f "$source" ] && [ -s "$source" ] && [ ! -L "$source" ] || return 1
    if [ -L "$target" ] || { [ -e "$target" ] && [ ! -f "$target" ]; }; then
        return 1
    fi
    tmp=$(mktemp "${target}.copy.XXXXXX") || return 1
    trap 'rm -f -- "$tmp"' EXIT
    cp -p -- "$source" "$tmp" && mv -fT -- "$tmp" "$target"
)

save_memory_setting() (
    local maintenance_fd
    [[ -d "$HOME/SillyTavern" && ! -L "$HOME/SillyTavern" && ! -L "$HOME/SillyTavern/start.sh" ]] &&
        acquire_maintenance_lock && set_memory_limit "$1" && migrate_memory_limit
)

restore_config_file() (
    local name="$1" target="$HOME/SillyTavern/$1"
    local maintenance_fd
    [[ "$name" = start.sh || "$name" = config.yaml ]] || return 1
    [[ -d "$HOME/SillyTavern" && ! -L "$HOME/SillyTavern" ]] && acquire_maintenance_lock || return 1
    if [[ ! -s "$target.bak" || ! -f "$target.bak" || -L "$target.bak" ]] ||
       { [[ "$name" = start.sh ]] && ! bash -n "$target.bak"; } ||
       { [[ "$name" = config.yaml ]] && ! process_lan_yaml "$target.bak" "" validate; } ||
       ! copy_config_file "${target}.bak" "$target"; then
        echo -e "${RED}${BOLD}>> 无法恢复 $name，请检查 ${name}.bak 备份、文件类型和目录权限。${NC}"
        return 1
    fi
    echo -e "${GREEN}${BOLD}>> 已从 ${name}.bak 恢复 $name，下次启动生效。${NC}"
)

process_lan_yaml() {
    node --input-type=commonjs - "$@" <<'JS'
const fs = require('fs');
const path = require('path');
try {
    const [file, temporary, mode] = process.argv.slice(2);
    const YAML = require(require.resolve('yaml', { paths: [path.dirname(file)] }));
    const doc = YAML.parseDocument(fs.readFileSync(file, 'utf8'));
    if (doc.errors.length) throw doc.errors[0];
    if (!YAML.isMap(doc.contents)) throw new Error('配置顶层必须是映射');
    if (mode === 'validate') process.exit(0);
    // 不修改可能被其他字段通过锚点引用的值。
    const setFlag = (key, value) => {
        const field = doc.get(key, true);
        if (field && (!YAML.isScalar(field) || field.anchor || typeof field.value !== 'boolean')) {
            throw new Error('请检查布尔配置项 ' + key);
        }
        doc.set(key, value);
    };
    setFlag('listen', mode === 'true');
    if (mode === 'true') {
        for (const key of ['enableUserAccounts', 'enableDiscreetLogin']) {
            setFlag(key, true);
        }
        const whitelist = doc.get('whitelist', true);
        if (whitelist && (!YAML.isSeq(whitelist) || whitelist.anchor)) throw new Error('请检查 whitelist 列表');
        if (YAML.isSeq(whitelist)) {
            for (const entry of whitelist.items) {
                if (!YAML.isScalar(entry) || entry.anchor) throw new Error('请检查 whitelist 条目');
                if (entry.value === '127.0.0.1') entry.value = '0.0.0.0/0';
            }
        }
    }
    const output = String(doc);
    const checked = YAML.parse(output);
    if (checked.listen !== (mode === 'true') || (checked.listen &&
        (checked.enableUserAccounts !== true || checked.enableDiscreetLogin !== true))) {
        throw new Error('监听或账户设置验证失败');
    }
    fs.writeFileSync(temporary, output);
    fs.chmodSync(temporary, fs.statSync(file).mode & 0o777);
} catch (error) {
    console.error(`配置校验或修改失败：${error.message}`);
    process.exit(1);
}
JS
}

set_lan_listen() (
    local mode="$1" config="$HOME/SillyTavern/config.yaml" tmp
    local maintenance_fd
    [[ -d "$HOME/SillyTavern" && ! -L "$HOME/SillyTavern" && ! -L "$config.bak" ]] || return 1
    acquire_maintenance_lock || return 1
    [[ "$mode" = true || "$mode" = false ]] || return 1
    [ -f "$config" ] && [ ! -L "$config" ] || return 1
    tmp=$(mktemp "${config}.lan.XXXXXX") || return 1
    trap 'rm -f -- "$tmp"' EXIT
    process_lan_yaml "$config" "$tmp" "$mode" || return 1
    if [ ! -f "${config}.bak" ]; then
        copy_config_file "$config" "${config}.bak" || return 1
    fi
    mv -fT -- "$tmp" "$config"
)

# 只解析目标包的 JSON，使用 npm 自带的 semver，不加载待恢复或切换版本的模块。
check_package_compatibility() {
    node --input-type=commonjs - "$1" "$(type -P npm)" <<'JS'
const fs = require('fs');
const path = require('path');
const { createRequire } = require('module');
try {
    const [, , target, cli] = process.argv;
    const pkg = JSON.parse(fs.readFileSync(target, 'utf8'));
    if (pkg.name !== 'sillytavern') throw new Error('目标不是有效的 SillyTavern 安装包');
    const required = pkg.engines && pkg.engines.node;
    if (required !== undefined) {
        if (typeof required !== 'string' || !required.trim() || /[\x00-\x1f\x7f]/.test(required)) {
            throw new Error('Node.js 版本要求无效');
        }
        const npmPath = process.platform === 'win32'
            ? path.join(path.dirname(process.execPath), 'node_modules/npm/package.json')
            : fs.realpathSync(cli);
        const semver = createRequire(npmPath)('semver');
        if (!semver.satisfies(process.versions.node, required)) {
            throw new Error(`当前 Node.js ${process.versions.node} 不满足目标版本要求 ${required}`);
        }
    }
} catch (error) {
    console.error(`目标版本预检失败：${error.message}`);
    process.exit(1);
}
JS
}

check_version_compatibility() (
    local commit="$1" tree mode kind object size name found=0 target_package
    tree=$(git ls-tree -l "$commit" -- package.json server.js start.sh) || return 1
    while read -r mode kind object size name; do
        [[ "$mode" == 100644 || "$mode" == 100755 ]] && [[ "$kind" == blob && "$size" -gt 0 ]] || return 1
        case "$name" in
            package.json|server.js) (( ++found )) ;;
        esac
    done <<< "$tree"
    (( found == 2 )) || return 1
    target_package=$(mktemp "$HOME/.st_version_package.XXXXXX") || return 1
    trap 'rm -f -- "$target_package"' EXIT
    git show "$commit:package.json" > "$target_package" && check_package_compatibility "$target_package"
)

# ==== 下载与文件校验（与安装脚本保持一致）====
# 菜单内连续访问 GitHub 和下载重试的间隔（秒）。
GITHUB_REQUEST_INTERVAL=3

# 只解析独立的十进制版本号。拒绝重复字段和超长数字，不执行清单内容。
valid_version() {
    [[ "$1" =~ ^[1-9][0-9]{0,17}$ ]]
}

get_version() {
    local value
    [[ -f "$1" && ! -L "$1" ]] || return 1
    value=$(grep "^$2=" "$1") || return 1
    value=${value#*=}
    value=${value%$'\r'}
    valid_version "$value" || return 1
    printf '%s\n' "$value"
}

# flock 覆盖等待和请求。时间写入同一文件，供子进程和其他 Termux 会话复用。
github_request() {
    local lock="$HOME/.st-github.flock" github_fd last status=0
    if [[ -L "$lock" || ( -e "$lock" && ! -f "$lock" ) ]] ||
       ! { exec {github_fd}>>"$lock"; } 2>/dev/null; then
        echo -e "$CYAN$BOLD>> 无法打开 GitHub 请求锁。$NC" >&2
        return 1
    fi
    if ! flock "$github_fd" || [[ $(stat -c %h -- "$lock") != 1 ]]; then
        exec {github_fd}>&-
        return 1
    fi
    if [[ -s "$lock" ]]; then
        if ! IFS= read -r last < "$lock" || [[ ! "$last" =~ ^[1-9][0-9]{0,14}$ ]]; then
            echo -e "$RED$BOLD>> GitHub 请求锁格式异常，已取消请求。$NC" >&2
            exec {github_fd}>&-
            return 1
        fi
        # 按整秒计时，临界秒仍需等待，避免跨秒时实际间隔过短。
        if (( EPOCHSECONDS - last <= GITHUB_REQUEST_INTERVAL )); then
            echo -e "$CYAN$BOLD>> 等待 ${GITHUB_REQUEST_INTERVAL} 秒后继续访问 GitHub…$NC" >&2
            sleep "$GITHUB_REQUEST_INTERVAL" || status=1
        fi
    fi
    if (( status == 0 )); then
        GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1024 GIT_HTTP_LOW_SPEED_TIME=30 "$@" || status=$?
        printf '%s\n' "$EPOCHSECONDS" > "$lock" || status=1
    fi
    exec {github_fd}>&-
    return "$status"
}

download_resource() {
    local url="$1" output="$2" max_seconds="${3:-120}" progress="${4:-silent}" limit=2097152
    local -a display_args=(--silent --show-error)
    case "$max_seconds" in
        30) limit=65536 ;;
        300) limit=67108864 ;;
        900) limit=536870912 ;;
    esac
    [ "$progress" = progress ] && display_args=(--progress-bar)
    github_request curl -q -fL "${display_args[@]}" --proto '=https' --proto-redir '=https' \
        --connect-timeout 10 --max-time "$max_seconds" --max-filesize "$limit" \
        --speed-limit 1024 --speed-time 30 --retry 2 --retry-delay "$GITHUB_REQUEST_INTERVAL" \
        -o "$output" -- "$url"
}

validate_resource() {
    local file="$1" kind="$2" expected="${3:-}" version
    [[ -f "$file" && -s "$file" && ! -L "$file" ]] || return 1
    case "$kind" in
        menu|install)
            bash -n "$file" || return 1
            version=$(get_version "$file" "${kind^^}_VERSION") || return 1
            if [ "$kind" = menu ] && [ "$version" -lt "${MIN_MENU_VERSION:-1}" ]; then
                return 1
            fi
            [ -z "$expected" ] || [ "$version" = "$expected" ]
            ;;
        font)
            node - "$file" <<'JS'
const fs = require('fs');
try {
    const b = fs.readFileSync(process.argv[2]);
    if (b.length < 12) process.exit(1);
    let faces = [0];
    if (b.subarray(0, 4).toString('ascii') === 'ttcf') {
        const count = b.readUInt32BE(8);
        if (!count || 12 + count * 4 > b.length) process.exit(1);
        faces = Array.from({ length: count }, (_, i) => b.readUInt32BE(12 + i * 4));
    }
    for (const face of faces) {
        const signature = b.subarray(face, face + 4).toString('hex');
        if (face + 12 > b.length || !['00010000', '4f54544f', '74727565'].includes(signature)) process.exit(1);
        const count = b.readUInt16BE(face + 4);
        if (!count || face + 12 + count * 16 > b.length) process.exit(1);
        for (let i = 0; i < count; i++) {
            const offset = b.readUInt32BE(face + 12 + i * 16 + 8);
            const length = b.readUInt32BE(face + 12 + i * 16 + 12);
            if (offset + length > b.length) process.exit(1);
        }
    }
} catch { process.exit(1); }
JS
            ;;
        apk)
            # 仓库 Discord_348.10-Stable 的 Release 附件。切换资源时同步核对摘要。
            printf '%s  %s\n' de0d73fd09536a802312717ae6b2e8512634b2d59df0e80d20daa1a16693f87d "$file" \
                | sha256sum -c --status - || return 1
            unzip -t "$file" >/dev/null 2>&1 \
                && unzip -Z1 "$file" | grep -qx 'AndroidManifest\.xml'
            ;;
        *) return 1 ;;
    esac
}

download_validated() {
    local url="$1" target="$2" kind="$3" expected="${4:-}"
    local max_seconds="${5:-120}" progress="${6:-silent}" tmp
    [[ ! -L "$target" && ( ! -e "$target" || -f "$target" ) ]] || return 1
    tmp=$(mktemp "${target}.download.XXXXXX") || return 1
    if download_resource "$url" "$tmp" "$max_seconds" "$progress" \
       && validate_resource "$tmp" "$kind" "$expected" \
       && { [[ "$kind" != "menu" && "$kind" != "install" ]] || chmod +x "$tmp"; } \
       && mv -fT -- "$tmp" "$target"; then
        return 0
    fi
    rm -f -- "$tmp"
    return 1
}

# 备份列表以 NUL 分隔路径，支持空格、引号和换行等文件名字符。
list_backup_files() {
    local directory="$1" pattern="$2" record
    backup_files=()
    while IFS= read -r -d '' record; do
        backup_files+=("${record#* }")
    done < <(find "$directory" -maxdepth 1 -type f -name "$pattern" \
        -printf '%T@ %p\0' | sort -z -nr)
}

# 只读取机器可识别的路径列表，目录以固定顺序返回，不能把 ZIP 文件名当作 Shell 表达式。
archive_scope() (
    local archive="$1" kind="$2"
    set -o pipefail
    unzip -Z1 "$archive" 2>/dev/null | awk -v kind="$kind" '
        index($0, "\\") || /[[:cntrl:]]|\/\/|(^|\/)\.\.?($|\/)/ {exit 1}
        {
            path=$0
            sub(/\/$/, "", path)
            if (seen[path]++) exit 1
        }
        kind=="data" && /^data\// {d=1; next}
        kind=="data" && /^public\// {p=1; next}
        kind=="full" && /^SillyTavern\// {full=1; next}
        {exit 1}
        END {
            if (full) print "SillyTavern"
            else if (d || p) print (d && p ? "data public" : d ? "data" : "public")
            else exit 1
        }'
)

# Info-ZIP 的长列表包含 Unix 文件类型和解压大小。解压前拒绝链接、设备、管道和加密条目。
check_archive_entries() (
    local archive="$1" destination="${2:-}" available=""
    set -o pipefail
    if [ -n "$destination" ]; then
        available=$(df -Pk "$destination" | awk 'NR==2 {print $4}') || return 1
        [[ "$available" =~ ^[0-9]+$ ]] || return 1
    fi
    unzip -Z -l "$archive" 2>/dev/null | awk -v available="$available" '
        $2 ~ /^[0-9]+\.[0-9]+$/ {
            if ($1 ~ /^[lbpcs]/ || $5 ~ /^[BT]/ || $4 !~ /^[0-9]+$/) exit 1
            total += $4
            count++
        }
        END {
            if (!count) exit 1
            if (length(available) && total > available * 1024) {
                print ">> Termux 剩余空间不足，无法解压备份。"
                exit 1
            }
        }'
)

validate_tavern_installation() {
    local directory="$1" file
    [[ -d "$directory" && ! -L "$directory" ]] || return 1
    for file in "$directory/server.js" "$directory/package.json"; do
        [[ -f "$file" && -s "$file" && ! -L "$file" ]] || return 1
    done
    node - "$directory/package.json" <<'JS'
const fs = require('fs');
try {
    const pkg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
    if (pkg.name !== 'sillytavern') process.exit(1);
} catch { process.exit(1); }
JS
}

validate_restore_tree() {
    local root="$1" scope="$2" unexpected actual="" name
    unexpected=$(find "$root" ! -type d ! -type f -print -quit) || return 1
    [ -z "$unexpected" ] || return 1
    unexpected=$(find "$root" -mindepth 1 -maxdepth 1 ! -name data ! -name public ! -name SillyTavern -print -quit) || return 1
    [ -z "$unexpected" ] || return 1
    for name in data public SillyTavern; do
        [ -e "$root/$name" ] || continue
        [ -d "$root/$name" ] || return 1
        actual+="${actual:+ }$name"
    done
    [ "$actual" = "$scope" ] || return 1
    if [ "$scope" = SillyTavern ]; then
        validate_tavern_installation "$root/SillyTavern" &&
            check_package_compatibility "$root/SillyTavern/package.json"
    fi
}

# 只允许创建目录或替换已有的实体目录，包括失效链接在内的其他路径均保留。
check_restore_targets() {
    local target
    for target in "$@"; do
        if [[ -L "$target" || ( -e "$target" && ! -d "$target" ) ]]; then
            printf '%b>> 目标不是实体目录，已中止恢复：%s%b\n' "$RED$BOLD" "$target" "$NC"
            return 1
        fi
    done
}

# 在导入子 Shell 中持锁到替换结束，锁冲突时不解压整份备份。
acquire_restore_lock() {
    acquire_maintenance_lock || return 1
    if [[ -e "$HOME/.st_restore.lock" || -L "$HOME/.st_restore.lock" ]]; then
        echo -e "${YELLOW}${BOLD}>> 检测到已有恢复操作。若已停止，请检查恢复锁目录：$HOME/.st_restore.lock${NC}"
        return 1
    fi
}

# 在同一文件系统内整组替换；异常时逆序回滚，失败副本不会被删除。
commit_restore() (
    local staged_root="$1" target_root="$2" rollback name i committed=0 rollback_failed=0 device
    local restore_lock="$HOME/.st_restore.lock"
    shift 2
    local -a names=("$@") saved=() installed=()
    # 沿用导入流程已获取的维护锁，提交前再次确认目标类型。
    [ -n "${maintenance_fd:-}" ] && (( ${#names[@]} > 0 )) || return 1
    [ -d "$staged_root" ] && [ ! -L "$staged_root" ] || return 1
    [ -d "$target_root" ] && [ ! -L "$target_root" ] || return 1
    for name in "${names[@]}"; do
        case "$name" in data|public|SillyTavern) ;; *) return 1 ;; esac
        check_restore_targets "$target_root/$name" || return 1
    done
    device=$(stat -c %d "$staged_root") || return 1
    if [ "$(stat -c %d "$target_root")" != "$device" ]; then
        echo -e "${RED}${BOLD}>> 恢复目录不在同一文件系统，已中止替换，请先检查目录位置。${NC}"
        return 1
    fi
    rollback=$(mktemp -d "$HOME/.st_rollback.XXXXXX") || return 1
    if ! mkdir "$restore_lock" 2>/dev/null; then
        rmdir -- "$rollback" 2>/dev/null || true
        echo -e "${YELLOW}${BOLD}>> 检测到已有恢复操作或恢复目录不可写，已中止替换。${NC}"
        echo -e "${CYAN}${BOLD}>> 若恢复已停止，请检查并清理恢复锁目录：${restore_lock}${NC}"
        return 1
    fi
    # 由 EXIT 陷阱间接调用。
    # shellcheck disable=SC2317
    rollback_restore() {
        for ((i=${#installed[@]}-1; i>=0; i--)); do
            name="${installed[$i]}"
            if [[ ! -e "$staged_root/$name" && -e "$target_root/$name" ]]; then
                mv -T -- "$target_root/$name" "$staged_root/$name" || rollback_failed=1
            fi
        done
        for ((i=${#saved[@]}-1; i>=0; i--)); do
            name="${saved[$i]}"
            if [ -e "$rollback/$name" ] || [ -L "$rollback/$name" ]; then
                mv -nT -- "$rollback/$name" "$target_root/$name" && [ ! -e "$rollback/$name" ] || rollback_failed=1
            fi
        done
    }
    # 由 EXIT 陷阱间接调用。
    # shellcheck disable=SC2317
    finish_restore() {
        local status=$?
        trap - EXIT
        trap '' INT TERM HUP
        if [ "$committed" -eq 0 ]; then
            rollback_restore
            if [ "$rollback_failed" -eq 1 ]; then
                echo -e "${RED}${BOLD}>> 自动回滚失败，请勿删除回滚目录：${rollback}${NC}"
                status=1
            else
                rmdir -- "$rollback" 2>/dev/null || true
                echo -e "${YELLOW}${BOLD}>> 恢复未完成，现有数据已保留，临时副本位于：${staged_root}${NC}"
            fi
        elif ! rm -rf -- "$rollback"; then
            echo -e "${YELLOW}${BOLD}>> 恢复已完成，旧副本清理失败，请稍后检查：${rollback}${NC}"
        fi
        rmdir -- "$restore_lock" 2>/dev/null || true
        exit "$status"
    }
    trap 'finish_restore' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    for name in "${names[@]}"; do
        [ -d "$staged_root/$name" ] && [ ! -L "$staged_root/$name" ] || return 1
        if [ -e "$target_root/$name" ] || [ -L "$target_root/$name" ]; then
            if [ "$(stat -c %d "$target_root/$name")" != "$device" ]; then
                echo -e "${RED}${BOLD}>> 目标目录位于其他文件系统，已中止恢复：${name}${NC}"
                return 1
            fi
            saved+=("$name")
            mv -T -- "$target_root/$name" "$rollback/$name" || return 1
        fi
    done
    for name in "${names[@]}"; do
        installed+=("$name")
        mv -nT -- "$staged_root/$name" "$target_root/$name" && [ ! -e "$staged_root/$name" ] || return 1
    done
    committed=1
)

create_backup() (
    local kind="$1" filename="$2" destination="$3" tmp archive unexpected scope pending="" preserve=0
    local -a exclusions=()
    shift 3
    if [ "$kind" = full ]; then
        if ! validate_tavern_installation SillyTavern; then
            echo -e "${RED}${BOLD}>> 无法校验酒馆本体，请检查 server.js、package.json 和 Node.js。${NC}"
            return 1
        fi
        exclusions=(-x "SillyTavern/node_modules/*")
    fi
    if ! unexpected=$(find "$@" -path SillyTavern/node_modules -type d -prune -o ! -type d ! -type f -print -quit) ||
       [ -n "$unexpected" ]; then
        echo -e "${RED}${BOLD}>> 备份目录包含符号链接、特殊文件或无法读取，已中止导出。${NC}"
        return 1
    fi
    if [[ -e "$destination/$filename" || -L "$destination/$filename" ]]; then
        echo -e "${RED}${BOLD}>> 同名备份已存在，请稍后重试。${NC}"
        return 1
    fi
    tmp=$(mktemp -d "$HOME/.st_backup.XXXXXX") || {
        echo -e "${RED}${BOLD}>> 无法创建备份临时目录，请检查主目录权限和剩余空间。${NC}"
        return 1
    }
    trap '[ -z "$pending" ] || rm -f -- "$pending"; ((preserve)) || rm -rf -- "$tmp"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    archive="$tmp/$filename"
    # -MM 防止跳过不可读文件；-y 防止打包过程中意外跟随新出现的链接。
    if ! zip -r "$archive" "$@" -y -q -MM "${exclusions[@]}" ||
       ! scope=$(archive_scope "$archive" "$kind") || [ "$scope" != "$*" ] ||
       ! check_archive_entries "$archive" || ! unzip -t -P '' "$archive" >/dev/null 2>&1; then
        echo -e "${RED}${BOLD}>> 打包或校验失败，请检查备份内容、文件权限和剩余空间。${NC}"
        return 1
    fi

    # 共享存储与主目录通常不在同一文件系统。先复制并比对，再在目标目录无覆盖改名。
    if ! pending=$(mktemp "$destination/.st_backup.XXXXXX") ||
       ! cp --remove-destination -- "$archive" "$pending" ||
       ! cmp -s -- "$archive" "$pending" ||
       ! mv -nT -- "$pending" "$destination/$filename" || [ -e "$pending" ]; then
        preserve=1
        printf '%b>> 写入共享存储失败，请检查同名文件、权限和剩余空间。已校验的备份保留在 %s%b\n' "$RED$BOLD" "$archive" "$NC"
        return 1
    fi
    pending=""
    printf '%b>> 导出完成，已校验并保存到 %s/%s%b\n' "$GREEN$BOLD" "$destination" "$filename" "$NC"
)

# 每种工具只读取一次。优先 Wi-Fi / 热点，其次为以太网，排除蜂窝和 VPN。
get_lan_ipv4() {
    local tool output address
    for tool in ip ifconfig; do
        command -v "$tool" >/dev/null 2>&1 || continue
        if [[ "$tool" == ip ]]; then
            output=$(ip -4 -o addr show scope global 2>/dev/null) || continue
        else
            output=$(ifconfig 2>/dev/null) || continue
        fi
        address=$(awk -v tool="$tool" '
            tool == "ip" { iface=$2; addr=$4; sub(/\/.*/, "", addr) }
            tool == "ifconfig" && /^[^[:space:]]/ { iface=$1; next }
            tool == "ifconfig" && $1 != "inet" { next }
            tool == "ifconfig" { addr=$2; sub(/^addr:/, "", addr) }
            {
                if (split(addr, parts, ".") != 4 || parts[1] == 127 || parts[1] == 0) next
                for (i=1; i<=4; i++) if (parts[i] !~ /^[0-9]+$/ || parts[i] > 255) next
                if (iface ~ /^(wlan|ap[0-9]|swlan|wifi)/) { print addr; found=1; exit }
                if (!fallback && iface ~ /^(eth|en)/) fallback=addr
            }
            END { if (!found && fallback) print fallback }
        ' <<< "$output")
        if [[ -n "$address" ]]; then printf '%s\n' "$address"; return 0; fi
    done
    return 1
}

# Termux 的 shared 通常是符号链接，仍需检查实际目录的访问权限。
storage_accessible() {
    local path="$HOME/storage/shared"
    [[ -d "$path" && -r "$path" && -x "$path" ]]
}

request_storage_access() {
    local i directory="$HOME/storage" first
    storage_accessible && return 0
    # termux-setup-storage 可能重建整个目录，须保留已有文件、隐藏项和失效链接。
    if [[ -L "$directory" || -e "$directory" ]]; then
        if [[ -L "$directory" || ! -d "$directory" || ! -r "$directory" || ! -x "$directory" ]] \
           || ! first=$(find "$directory" -mindepth 1 -maxdepth 1 -print -quit) || [ -n "$first" ]; then
            echo -e "${YELLOW}${BOLD}>> 已保留 ~/storage。请在 Android 设置中为 Termux 授权并检查 shared 链接。${NC}"
            return 1
        fi
    fi
    if ! command -v termux-setup-storage >/dev/null 2>&1; then
        echo -e "${YELLOW}${BOLD}>> 未找到 termux-setup-storage，无法申请存储权限。${NC}"
        return 1
    fi
    echo -e "${CYAN}${BOLD}>> 如需导入和导出备份，请在系统弹窗中允许访问存储。${NC}"
    if ! termux-setup-storage; then
        echo -e "${YELLOW}${BOLD}>> 申请存储权限失败，请检查 Termux 的应用权限。${NC}"
        return 1
    fi
    for ((i=0; i<15; i++)); do
        storage_accessible && return 0
        sleep 1 || return 1
    done
    storage_accessible
}

check_storage_permission() {
    request_storage_access && return 0
    echo -e "${RED}${BOLD}>> 无法访问共享存储。若权限申请超时或被拒绝，请在系统设置中授权后重试。${NC}"
    return 1
}

# ==== SillyTavern 依赖安装（需在 SillyTavern 目录下调用）====
install_st_deps() {
    local attempt required_node path retry_delay=3
    for path in package.json package-lock.json npm-shrinkwrap.json node_modules .npmrc; do
        if [[ -L "$path" || ( -e "$path" && "$path" = node_modules && ! -d "$path" ) \
            || ( -e "$path" && "$path" != node_modules && ! -f "$path" ) ]]; then
            echo -e "${RED}${BOLD}>> $path 是符号链接或类型异常，已中止依赖安装。${NC}"
            return 1
        fi
    done
    if ! required_node=$(node - <<'JS'
const fs = require('fs');
try {
    const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
    if (pkg.name !== 'sillytavern') process.exit(1);
    const required = pkg.engines?.node;
    if (required !== undefined && (typeof required !== 'string' || !required.trim() || /[\x00-\x1f\x7f]/.test(required))) process.exit(1);
    process.stdout.write(required || '未指定');
} catch { process.exit(1); }
JS
    ); then
        echo -e "${RED}${BOLD}>> 请检查酒馆 package.json 中的项目名称和 Node.js 版本要求。${NC}"
        return 1
    fi
    printf '%b>> 当前 Node.js：%s，酒馆版本要求：%s%b\n' "${CYAN}${BOLD}" "$(node -v)" "$required_node" "$NC"
    for attempt in 1 2 3; do
        echo -e "${CYAN}${BOLD}>> 正在安装 SillyTavern 依赖（第 $attempt/3 次）…${NC}"
        # 仅对本次安装设置前缀，保留用户的 .npmrc 和仓库中的锁文件。
        if NPM_CONFIG_PREFIX="$PREFIX" NODE_ENV=production npm install --engine-strict --no-force --no-save \
            --no-audit --no-fund --loglevel=error --omit=dev --prefer-offline; then
            return 0
        fi
        if [ "$attempt" -lt 3 ]; then
            echo -e "${YELLOW}${BOLD}>> 依赖安装失败，${retry_delay} 秒后重试…${NC}"
            sleep "$retry_delay" || return 1
        fi
    done
    echo -e "${YELLOW}${BOLD}>> 若日志提示 EBADENGINE，请安装满足版本要求的 Node.js 后重试。${NC}"
    return 1
}

# =========================================================================
# 1. 启动酒馆
# =========================================================================
# 内核锁被进程继承并随最后一个文件描述符关闭而释放；锁文件保持固定 inode。
# 再检查同一安装目录中的实际服务，兼容旧版启动及未继承锁的残留子进程。
find_running_st_service() {
    local proc executable arg npm_cli start_arg
    local -a args
    for proc in /proc/[0-9]*; do
        # 直接比较目录的设备号和 inode，避免为每个进程派生 readlink。
        [[ "$proc/cwd" -ef "$HOME/SillyTavern" ]] || continue
        { mapfile -d '' -t args < "$proc/cmdline"; } 2>/dev/null || continue
        [ "${#args[@]}" -gt 0 ] || continue
        executable=${args[0]##*/}
        case "$executable" in
            node|nodejs|npm|bash|sh) ;;
            *) continue ;;
        esac
        npm_cli=0; start_arg=0
        for arg in "${args[@]:1}"; do
            case "${arg##*/}" in
                server.js|start.sh) echo "${proc##*/}"; return 0 ;;
                npm-cli.js) npm_cli=1 ;;
            esac
            [ "$arg" = start ] && start_arg=1
        done
        if [ "$start_arg" -eq 1 ] && { [ "$executable" = npm ] || [ "$npm_cli" -eq 1 ]; }; then
            echo "${proc##*/}"; return 0
        fi
    done
    return 1
}

start_tavern() (
    echo -e "\n${CYAN}${BOLD}==== 启动 SillyTavern ====${NC}"
    local dep
    for dep in node npm git flock; do
        if ! command -v "$dep" >/dev/null 2>&1; then
            echo -e "${RED}${BOLD}>> 检测到缺失依赖：$dep，请先修复依赖环境。${NC}"
            [ "$dep" = "flock" ] && echo -e "${YELLOW}${BOLD}>> 也可运行 pkg install util-linux 安装启动锁依赖。${NC}"
            return 1
        fi
    done

    local session_lock="$HOME/.st_run.flock" legacy_lock="$HOME/.st_run.lock" session_fd lock_status running_pid
    local tavern_pid="" wake_locked=0 service_status=0
    if [ -L "$session_lock" ] || { [ -e "$session_lock" ] && [ ! -f "$session_lock" ]; }; then
        echo -e "${RED}${BOLD}>> 启动锁路径异常，请检查：${session_lock}${NC}"
        return 1
    fi
    umask 077
    if ! { exec {session_fd}>>"$session_lock"; } 2>/dev/null; then
        echo -e "${RED}${BOLD}>> 无法打开启动锁文件，请检查主目录权限或存储空间。${NC}"
        return 1
    fi
    if flock -n -E 75 "$session_fd"; then
        :
    else
        lock_status=$?
        if [ "$lock_status" -eq 75 ]; then
            echo -e "${YELLOW}${BOLD}>> 检测到已有启动会话或服务仍在运行，已取消重复启动。${NC}"
            echo -e "${CYAN}${BOLD}>> 请在原会话按 Ctrl+C 停止服务，或等待维护完成。${NC}"
        else
            echo -e "${RED}${BOLD}>> 无法获取系统启动锁，请检查目录权限或运行环境。${NC}"
        fi
        exec {session_fd}>&-
        return 1
    fi
    if running_pid=$(find_running_st_service); then
        echo -e "${YELLOW}${BOLD}>> 检测到现有服务仍在运行（PID：${running_pid}），已取消重复启动。${NC}"
        echo -e "${CYAN}${BOLD}>> 请先停止现有服务后重试，无需手动删除启动锁。${NC}"
        exec {session_fd}>&-
        return 1
    fi
    # 必须先持锁再进入安装目录，避免并发恢复时在已经被替换的目录中启动。
    if ! validate_tavern_installation "$HOME/SillyTavern" || ! cd "$HOME/SillyTavern"; then
        echo -e "${RED}${BOLD}>> 酒馆目录、本体文件或权限异常，请检查安装或恢复本体备份。${NC}"
        return 1
    fi
    if [[ -L start.sh || ( -e start.sh && ( ! -f start.sh || ! -s start.sh || ! -r start.sh ) ) ]]; then
        echo -e "${RED}${BOLD}>> start.sh 不是可读取的普通文件或内容为空，请先恢复启动文件。${NC}"
        return 1
    fi
    if [[ -L node_modules || ( -e node_modules && ! -d node_modules ) ]]; then
        echo -e "${RED}${BOLD}>> node_modules 路径异常，请检查依赖目录。${NC}"
        return 1
    fi
    if [ -e "$legacy_lock" ] || [ -L "$legacy_lock" ]; then
        if [ ! -L "$legacy_lock" ] && [ -d "$legacy_lock" ] && rmdir -- "$legacy_lock" 2>/dev/null; then
            echo -e "${CYAN}${BOLD}>> 已自动清理旧版残留启动锁，可以重新启动。${NC}"
        else
            echo -e "${RED}${BOLD}>> 旧版启动锁路径异常或目录非空，请检查：${legacy_lock}${NC}"
            exec {session_fd}>&-
            return 1
        fi
    fi
    # 由 EXIT 陷阱间接调用。
    # shellcheck disable=SC2317
    stop_session_process() {
        local pid="$1" attempt
        [ -n "$pid" ] || return 0
        kill -TERM -- "-$pid" 2>/dev/null || true
        for ((attempt=0; attempt<50; attempt++)); do
            kill -0 -- "-$pid" 2>/dev/null || break
            command sleep 0.1
        done
        if kill -0 -- "-$pid" 2>/dev/null; then
            kill -KILL -- "-$pid" 2>/dev/null || true
        fi
        wait "$pid" 2>/dev/null || true
    }
    # 由 EXIT 陷阱间接调用。
    # shellcheck disable=SC2317
    cleanup_session() {
        trap '' INT TERM HUP
        stop_session_process "$tavern_pid"
        if [ "$wake_locked" -eq 1 ]; then
            termux-wake-unlock || echo -e "${YELLOW}${BOLD}>> 未能解除唤醒锁，请手动执行 termux-wake-unlock。${NC}"
        fi
        # 子进程仍持有描述符时继续保护会话，不删除锁文件。
        exec {session_fd}>&-
    }
    trap 'cleanup_session' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    migrate_memory_limit && apply_memory_limit || return 1

    # 为本次服务创建独立进程组，退出时只终止该组。
    set -m || return 1
    if command -v termux-wake-lock >/dev/null 2>&1 &&
       command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-lock; then
        wake_locked=1
    else
        echo -e "${YELLOW}${BOLD}>> 唤醒锁不可用，请保持 Termux 在前台运行。${NC}"
    fi
    echo -e "${CYAN}${BOLD}>> 服务启动后请访问终端显示的地址，按 Ctrl+C 停止。${NC}"
    if [ -f start.sh ]; then
        bash start.sh &
    else
        npm start &
    fi
    tavern_pid=$!
    wait "$tavern_pid" || service_status=$?
    if (( service_status != 0 && service_status != 130 )); then
        echo -e "${RED}${BOLD}>> 酒馆异常退出（状态码 $service_status），请检查上方日志。若缺少依赖，请在系统维护中修复。${NC}"
    fi
    return "$service_status"
)

# =========================================================================
# 2. 更新酒馆
# =========================================================================
enter_tavern_repository() {
    local dep
    for dep in git "$@"; do
        if ! command -v "$dep" >/dev/null 2>&1; then
            echo -e "${RED}${BOLD}>> 缺少 $dep，请先修复依赖环境。${NC}"
            return 1
        fi
    done
    if [[ -L "$HOME/SillyTavern" ]] || ! cd "$HOME/SillyTavern"; then
        echo -e "${RED}${BOLD}>> 无法进入酒馆目录，请检查路径和权限。${NC}"
        return 1
    fi
    if [[ -L .git || ! -e .git ]] || ! local_commit=$(git rev-parse --verify 'HEAD^{commit}' 2>/dev/null); then
        echo -e "${RED}${BOLD}>> SillyTavern 目录不是有效的 Git 仓库。${NC}"
        return 1
    fi
    current_ref=$(git symbolic-ref -q HEAD) || {
        [ "$?" -eq 1 ] || return 1
        current_ref=""
    }
}

# 请求远端前及实际切换前均检查工作树。用户取消或网络失败时不改写启动文件。
prepare_version_change() {
    local phase="$1" git_dir state original normalized summary
    if [[ "$phase" = apply ]] && { [[ "$(git rev-parse --verify 'HEAD^{commit}')" != "$local_commit" ]] ||
       [[ "$(git symbolic-ref -q HEAD)" != "$current_ref" ]]; }; then
        echo -e "${YELLOW}${BOLD}>> 当前提交或分支已变化，请重新检查后再操作。${NC}"
        return 1
    fi
    if ! validate_tavern_installation "$HOME/SillyTavern" ||
       [[ -L start.sh || -L node_modules || ( -e node_modules && ! -d node_modules ) ]]; then
        echo -e "${RED}${BOLD}>> 酒馆本体、启动脚本或依赖目录异常，请先检查安装。${NC}"
        return 1
    fi
    git_dir=$(git rev-parse --absolute-git-dir) || return 1
    for state in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-apply rebase-merge sequencer BISECT_LOG index.lock; do
        if [ -e "$git_dir/$state" ]; then
            echo -e "${YELLOW}${BOLD}>> Git 操作尚未完成，请先检查 git status。${NC}"
            return 1
        fi
    done
    if ! git diff --cached --quiet || ! git diff --quiet -- . ':(exclude)start.sh'; then
        echo -e "${YELLOW}${BOLD}>> 检测到未提交的修改，请先提交或使用 git stash 保存后重试。${NC}"
        return 1
    fi
    if git diff --quiet -- start.sh; then
        [ "$phase" = check ] || migrate_memory_limit save-only
        return $?
    fi

    # 仅允许旧版菜单写入的内存参数。权限、文件类型或其他内容变化均保留。
    if [ ! -f start.sh ] || ! summary=$(git diff --summary -- start.sh) || [ -n "$summary" ] ||
       ! original=$(git rev-parse --verify HEAD:start.sh) ||
       ! normalized=$(set -o pipefail
           sed -E 's/^([[:space:]]*node )--max-old-space-size=[0-9]+ ("server\.js" "\$@"[[:space:]]*)$/\1\2/' start.sh |
               git hash-object --path=start.sh --stdin) ||
       [ "$normalized" != "$original" ]; then
        echo -e "${YELLOW}${BOLD}>> start.sh 存在本地修改，请先检查并保存修改。${NC}"
        return 1
    fi
    [ "$phase" = check ] || { migrate_memory_limit && git diff --quiet -- start.sh; }
}

update_tavern() (
    echo -e "\n${CYAN}${BOLD}==== 更新 SillyTavern ====${NC}"
    local maintenance_fd current_ref local_commit release_commit remote_commit
    local remote_ref=refs/remotes/origin/release
    local -a switch_args=(release)
    acquire_maintenance_lock || { press_any_key; return 1; }
    enter_tavern_repository node npm && prepare_version_change check || { press_any_key; return 1; }

    echo -e "${CYAN}${BOLD}>> 正在检查远程更新…${NC}"
    # 明确请求 release，远端删除或重命名分支时不能沿用过期的跟踪引用。
    if ! github_request git fetch origin "refs/heads/release:$remote_ref" ||
       ! remote_commit=$(git rev-parse --verify "$remote_ref^{commit}"); then
        echo -e "${RED}${BOLD}>> 无法获取远程 release 分支，请检查网络和仓库配置。${NC}"
        press_any_key; return 1
    fi

    release_commit=$local_commit
    if [ "$current_ref" != refs/heads/release ]; then
        # 旧标签可以直接离开，避免丢失未被分支或标签引用的本地提交。
        if ! git merge-base --is-ancestor "$local_commit" "$remote_commit" &&
           ! git describe --tags --exact-match HEAD >/dev/null 2>&1; then
            echo -e "${YELLOW}${BOLD}>> 当前版本含有远端未收录的提交，请先检查本地版本。${NC}"
            press_any_key; return 1
        fi
        if ! release_commit=$(git rev-parse --quiet --verify 'refs/heads/release^{commit}'); then
            switch_args=(--track -c release "$remote_ref")
            release_commit=$remote_commit
        fi
    fi
    if [ "$release_commit" != "$remote_commit" ] &&
       ! git merge-base --is-ancestor "$release_commit" "$remote_commit"; then
        echo -e "${YELLOW}${BOLD}>> 本地 release 含有远端未收录的提交，无法快进更新，已保留原版本。${NC}"
        press_any_key; return 1
    fi
    if [ "$local_commit" != "$remote_commit" ] && ! check_version_compatibility "$remote_commit"; then
        echo -e "${RED}${BOLD}>> 目标版本的本体或运行环境检查失败，已保留现有代码和依赖。${NC}"
        press_any_key; return 1
    fi
    prepare_version_change apply || { press_any_key; return 1; }
    if [ "$current_ref" != refs/heads/release ] && ! git switch --no-overwrite-ignore "${switch_args[@]}"; then
        echo -e "${RED}${BOLD}>> 无法切换到 release 分支，已中止更新。${NC}"
        press_any_key; return 1
    fi
    if [[ "$(git rev-parse --verify 'HEAD^{commit}')" != "$release_commit" ]]; then
        echo -e "${RED}${BOLD}>> release 分支已变化，请重新检查后再更新。${NC}"
        press_any_key; return 1
    elif [ "$release_commit" = "$remote_commit" ]; then
        echo -e "${CYAN}${BOLD}>> SillyTavern 代码已是最新版本。${NC}"
    elif ! git merge --ff-only --no-overwrite-ignore "$remote_commit"; then
        echo -e "${RED}${BOLD}>> 代码快进更新失败，已中止依赖重装。${NC}"
        press_any_key; return 1
    fi

    migrate_memory_limit || { press_any_key; return 1; }
    echo -e "${CYAN}${BOLD}>> 正在检查并修复依赖模块…${NC}"
    if ! install_st_deps; then
        echo -e "${RED}${BOLD}>> 依赖安装失败，请检查日志后重试，或在系统维护中选择「修复依赖环境」。${NC}"
        press_any_key; return 1
    fi
    echo -e "${GREEN}${BOLD}>> SillyTavern 更新完成，代码和依赖均已更新。${NC}"
    press_any_key
)

# =========================================================================
# 3. 酒馆配置
# =========================================================================
tavern_config_menu() {
    local config_choice mem_limit error_msg
    while true; do
        menu_screen
        menu_title "酒馆配置" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 局域网配置项${NC}"
        echo -e "${BLUE}${BOLD}2. 修改内存限制${NC}"
        echo -e "${CYAN}${BOLD}3. 恢复启动文件${NC}"
        echo -e "${RED}${BOLD}4. 恢复配置文件${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-4）：${NC}"
        read_key config_choice || break

        case "$config_choice" in
            0) break ;;
            1) lan_config_menu ;;
            2)
                if [ ! -d "$HOME/SillyTavern" ]; then
                    echo -e "${RED}${BOLD}>> 未检测到 SillyTavern 目录。${NC}"; press_any_key; continue
                fi
                while true; do
                    echo -ne "${CYAN}${BOLD}请输入新的内存限制（1024–8192 MB）：${NC}"
                    IFS= read -r mem_limit || return 0

                    if [ -z "$mem_limit" ]; then
                        error_msg=">> 输入不能为空，请输入有效的数字。"
                    elif ! memory_limit_is_valid "$mem_limit"; then
                        error_msg=">> 请输入 1024-8192 范围内的数值。"
                    else
                        error_msg=""
                        break
                    fi

                    echo -e "${RED}${BOLD}$error_msg${NC}"
                done

                if ! save_memory_setting "$mem_limit"; then
                    echo -e "${RED}${BOLD}>> 内存设置保存或迁移失败，请检查目录权限。${NC}"
                    press_any_key; continue
                fi
                echo -e "${GREEN}${BOLD}>> 内存限制已设置为 $((10#$mem_limit)) MB，下次启动生效。${NC}"
                press_any_key
                ;;
            3) restore_config_file start.sh; press_any_key ;;
            4) restore_config_file config.yaml; press_any_key ;;
            *) invalid_choice ;;
        esac
    done
}

lan_config_menu() {
    local lan_choice ip
    while true; do
        menu_screen
        menu_title "局域网配置项" 12
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 开启网络监听${NC}"
        echo -e "${RED}${BOLD}2. 关闭网络监听${NC}"
        echo -e "${BLUE}${BOLD}3. 获取内网地址${NC}"
        echo -e "${MAGENTA}${BOLD}4. 内网连接帮助${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-4）：${NC}"
        read_key lan_choice || break
        case "$lan_choice" in
            0) break ;;
            1|2)
                local mode=false
                if [ "$lan_choice" = 1 ]; then
                    echo -e "${YELLOW}${BOLD}>> 将启用账户登录，并把白名单中的 127.0.0.1 改为 0.0.0.0/0。请先设置密码，仅在可信网络使用。${NC}"
                    echo -ne "${YELLOW}${BOLD}确认开启监听？（y/N）：${NC}"
                    local confirm
                    read_key confirm || return 0
                    [[ "$confirm" = [yY] ]] || continue
                    mode=true
                fi
                if ! set_lan_listen "$mode"; then
                    echo -e "${RED}${BOLD}>> 监听配置修改失败，请检查 config.yaml、依赖和目录权限。${NC}"
                elif [ "$mode" = true ]; then
                    echo -e "${GREEN}${BOLD}>> 网络监听已开启，重启酒馆后允许外部设备访问。${NC}"
                    echo -e "${RED}${BOLD}>> 请先在「用户设置 → 管理用户」中设置密码，以免同一网络内的其他人访问聊天记录和 API 密钥。${NC}"
                else
                    echo -e "${GREEN}${BOLD}>> 监听配置已关闭，账户认证已保留。重启酒馆后仅限本机访问。${NC}"
                fi
                press_any_key
                ;;
            3)
                ip=$(get_lan_ipv4)
                if [ -n "$ip" ]; then
                    menu_rule
                    echo -e "使用默认端口时，在同一网络的浏览器中访问："
                    echo -e "${GREEN}${BOLD}http://$ip:8000/${NC}"
                    menu_rule
                else
                    echo -e "${YELLOW}${BOLD}>> 未检测到可用的局域网地址。${NC}"
                    echo -e "${RED}${BOLD}>> 请检查 Wi-Fi 或热点连接后重试。${NC}"
                fi
                press_any_key
                ;;
            4)
                local current_ip
                menu_title "局域网连接指南" 14
                echo -e "${CYAN}${BOLD}1. 连接同一 Wi-Fi 或个人热点。${NC}"
                echo "   仅在可信网络中开启监听，先为所有账户设置密码。"
                echo -e "${CYAN}${BOLD}2. 开启监听并重新启动酒馆。${NC}"
                echo "   保持 Termux 运行，确认终端显示的端口和协议。"
                echo -e "${CYAN}${BOLD}3. 用其他设备的浏览器访问。${NC}"
                if current_ip=$(get_lan_ipv4); then
                    printf '%b   默认地址为 http://%s:8000/%b\n' "$GREEN$BOLD" "$current_ip" "$NC"
                else
                    echo "   请从系统网络设置查看本机 IP，默认端口为 8000。"
                fi
                echo "   切换网络后请重新获取地址，并检查白名单和热点隔离设置。"
                menu_rule
                press_any_key
                ;;
            *)
                invalid_choice
                ;;
        esac
    done
}

# =========================================================================
# 4. 酒馆插件
# =========================================================================
# 插件说明只负责展示；安装、卸载逻辑保持独立。
plugin_detail_section() {
    local title="$1" content="$2" title_color="${3:-$CYAN$BOLD}" text_color="${4:-$WHITE}"
    [ -n "$content" ] || return 0
    printf '%b%s：%b\n%b%s%b\n\n' "$title_color" "$title" "$NC" "$text_color" "$content" "$NC"
}

show_community_plugin_details() {
    local name repo author copyright_owner heading_color introduction highlights usage safety="" documents="" license_info=""
    local preset_author="" community="" introduction_color="$WHITE" highlights_color="$WHITE"
    case "$1" in
        JS-Slash-Runner)
            copyright_owner="N0VI028" heading_color="$GREEN" introduction_color="$GREEN"
            name="酒馆助手"
            repo="https://github.com/N0VI028/JS-Slash-Runner"
            author="KAKAA、青空莉想做舞台少女的狗"
            introduction=$'为 SillyTavern 提供前端界面渲染与脚本运行能力，\n让角色卡、聊天消息和外部应用能够与酒馆交互。'
            highlights=$'· 界面渲染：展示 HTML、CSS 和 JavaScript 交互界面。\n· 脚本系统：运行全局或角色脚本，响应酒馆事件。\n· 数据交互：管理变量、世界书、消息和预设。\n· 功能联动：控制生成、播放音频或连接外部应用。'
            usage=$'· 当前上游要求 SillyTavern 1.13.0 或更新版本。\n· 安装后刷新页面，按角色卡说明配置脚本与渲染。'
            safety=$'· 自定义脚本可读取 API 密钥、聊天记录和设置。\n· 仅导入来源可信、功能明确的脚本与前端内容。'
            documents="https://n0vi028.github.io/JS-Slash-Runner-Doc/"
            license_info=$'许可协议：PolyForm Noncommercial 1.0.0\n完整条款：仓库 LICENSE 文件。'
            ;;
        st-memory-enhancement)
            copyright_owner="muyoou、lesser" heading_color="$BLUE" highlights_color="$GREEN"
            name="记忆表格"
            repo="https://github.com/muyoou/st-memory-enhancement"
            author="木悠"
            preset_author="LSR（配套表格预设）"
            introduction=$'以可编辑表格保存人物、事件与物品等长期记忆，\n通过提示词注入和表格展示辅助长篇对话。'
            highlights=$'· 结构化记录：按模板整理角色、事件和物品信息。\n· 模板管理：保存不同作用域的模板，导入导出配置。\n· 提示词注入：配合深度注入、全局宏和世界书。\n· 表格展示：在聊天中查看数据，按需编辑展示样式。'
            usage=$'· 仅适用于聊天补全模式；安装后选择表格模板。\n· 使用 LSR 配套预设时，按其说明配置提示词模板、\n  世界书与正则；这些配置不是插件的通用依赖。\n· 导入前备份；聊天中替换模板时确认数据处理方式。\n· 定期检查填表结果；LSR 预设的大总结需手动触发。'
            documents="https://github.com/muyoou/st-memory-enhancement/wiki"
            community="官方Q群：1030109849"
            ;;
        SillyTavern-CustomModels)
            copyright_owner="LenAnderson" heading_color="$MAGENTA" highlights_color="$GREEN"
            name="自定义模型"
            repo="https://github.com/LenAnderson/SillyTavern-CustomModels"
            author="LenAnderson"
            introduction=$'为 SillyTavern 已有的模型连接补充自定义模型名称，\n便于选择服务商实际提供、但未列入默认列表的模型。'
            highlights=$'· 连接支持：适用于 OpenAI、Claude 和 Google/Gemini。\n· 名称补充：在扩展设置中添加需要的模型名称。'
            usage=$'· 先配置可用接口，再填写服务商提供的准确模型名。\n· 插件只补充名称；模型权限与可用性由接口服务决定。'
            documents="https://github.com/LenAnderson/SillyTavern-CustomModels/blob/master/README.md"
            ;;
        LittleWhiteBox)
            copyright_owner="biex" heading_color="$CYAN"
            name="小白X"
            repo="https://github.com/RT15548/LittleWhiteBox"
            author="biex"
            introduction=$'整合剧情记忆、交互渲染与多媒体工具，\n为 SillyTavern 角色扮演提供可按需启用的功能模块。'
            highlights=$'· 渲染交互：支持代码块、流式模板与音频播放。\n· 剧情管理：生成总结，管理变量、状态和循环任务。\n· 多媒体工具：对接 NovelAI 绘图与 TTS 语音服务。\n· 应用面板：通过小白 OS 使用地图、通讯等功能。\n· 消息检查：查看发送给 AI 的内容，按需拦截请求。'
            usage=$'· 需要 SillyTavern 1.14 或更新版本。\n· 刷新后，在「扩展设置 → 小白X」启用模块或查看功能文档。\n· 绘图、语音等功能需另行配置对应服务与凭据。'
            safety=$'· 渲染内容可执行脚本；仅启用可信模板和代码。\n· 对接外部服务前，确认发送内容与 API 使用范围。'
            documents="https://github.com/RT15548/LittleWhiteBox/blob/main/docs/user/index.md"
            license_info=$'许可协议：Apache License 2.0，含自定义署名要求。\n完整条款：docs/LICENSE.md、docs/COPYRIGHT、docs/NOTICE。'
            ;;
        ST-BaiBai-Book)
            copyright_owner="BaiBai" heading_color="$CYAN"
            name="柏宝书"
            repo="https://github.com/baibai-git/ST-BaiBai-Book"
            author="柏柏"
            introduction=$'通过剧情摘要、分层总结与记忆召回，\n整理长篇对话中的人物、物品、场景和时间线。'
            highlights=$'· 自动摘要：逐楼记录剧情，合并为多层总结。\n· 剧情台账：跟踪人物、物品、地点、计划与悬念。\n· 时间管理：记录故事内时间，梳理事件先后关系。\n· 向量召回：按需检索相关历史，补充当前上下文。\n· 记忆延续：携带数据新建对话，导入旧总结或 Horae 数据。'
            usage=$'· 需要 SillyTavern 1.12.13 或更新版本。\n· 安装后打开「柏宝书 · 记忆引擎」总开关。\n· 摘要可跟随主 API，也可单独配置副 API。\n· 向量记忆为可选功能；使用前配置服务并评估耗时。\n· 记忆数据跟随聊天保存，删除聊天前请先备份。'
            documents="https://github.com/baibai-git/ST-BaiBai-Book/blob/main/README.md"
            ;;
        ST-Prompt-Template)
            copyright_owner="zonde306" heading_color="$CYAN"
            name="提示词模板"
            repo="https://github.com/zonde306/ST-Prompt-Template"
            author="zonde306"
            introduction=$'使用 EJS 模板扩展酒馆宏，\n让提示词、角色卡、世界书和消息随对话状态动态变化。'
            highlights=$'· 动态语法：使用变量、条件、循环与 JavaScript。\n· 双阶段处理：生成前处理提示词，接收后处理回复。\n· 变量作用域：管理全局、聊天和消息级状态。\n· 注入控制：按指定位置插入内容，兼容酒馆原有宏。'
            usage=$'· 在扩展设置中启用插件，再使用兼容 EJS 的模板。\n· 模板语句可能在生成与渲染时执行，需按文档配置。\n· 修改预设、世界书或变量初始化内容前请先备份。'
            safety=$'· EJS 模板能够执行 JavaScript，并读写酒馆数据。\n· 仅使用可信模板，检查 AI 输出中的可执行语句。'
            documents="https://github.com/zonde306/ST-Prompt-Template/blob/main/docs/features_cn.md"
            license_info=$'许可协议：GNU AGPL-3.0\n完整条款：仓库 LICENSE 文件。'
            ;;
        shujuku)
            copyright_owner="Albus" heading_color="$CYAN"
            name="龙血玄黄·数据库"
            repo="https://github.com/AlbusKen/shujuku"
            author="Albus"
            introduction=$'以结构化表格和剧情纪要整理长期记忆，\n结合世界书同步与按需召回，为后续对话提供参考。'
            highlights=$'· 剧情数据：记录时间、地点、人物、物品、技能和任务。\n· 自动更新：按对话更新表格与纪要，也可手动同步。\n· 世界书联动：同步表格内容与索引，配置关键词注入。\n· 记忆召回：按需配置剧情纪要的向量检索。\n· 模板编辑：使用默认表格，或调整模板与生成配置。'
            usage=$'· 当前入口安装插件版；不要同时运行同一脚本版。\n· 插件模式可独立运行，酒馆助手为可选依赖。\n· 使用酒馆预设 API 生成需酒馆助手；也可用自定义 API。\n· 向量检索需另配相关接口；迁移前备份聊天和世界书。'
            ;;
        *) return 1 ;;
    esac
    menu_screen
    if (( ${COLUMNS:-48} < 30 )); then
        printf '%b%s%b\n\n' "$heading_color$BOLD" "$name" "$NC"
    else
        printf '%b====== %s ======%b\n\n' "$heading_color$BOLD" "$name" "$NC"
    fi
    plugin_detail_section "仓库地址" "$repo" "$YELLOW$BOLD" "$NC"
    plugin_detail_section "插件简介" "$introduction" "$CYAN$BOLD" "$introduction_color"
    plugin_detail_section "核心亮点" "$highlights" "$BLUE$BOLD" "$highlights_color"
    plugin_detail_section "使用须知" "$usage" "$YELLOW$BOLD"
    plugin_detail_section "安全提示" "$safety" "$YELLOW$BOLD"
    plugin_detail_section "参考文档" "$documents" "$YELLOW$BOLD" "$NC"
    plugin_detail_section "交流反馈" "$community" "$YELLOW$BOLD" "$YELLOW$BOLD"
    printf '%b插件名称：%s%b\n' "$CYAN$BOLD" "$name" "$NC"
    printf '%b开发作者：%s%b\n' "$GREEN$BOLD" "$author" "$NC"
    [ -z "$preset_author" ] || printf '%b预设作者：%s%b\n' "$GREEN$BOLD" "$preset_author" "$NC"
    printf '\n'
    echo -e "${MAGENTA}${BOLD}© 2026 ${copyright_owner}. All rights reserved.${NC}\n"
    plugin_detail_section "许可说明" "$license_info" "$MAGENTA$BOLD" "$MAGENTA$BOLD"
}

# 空用户名表示公有范围；只接受现有用户，不跟随所选路径中的符号链接。
plugin_scope_path() {
    local user="$1" tavern="$HOME/SillyTavern" path
    local -a paths
    [[ -d "$tavern" && ! -L "$tavern" && "$user" != *[[:cntrl:]]* ]] || return 1
    if [ -z "$user" ]; then
        paths=("$tavern/public" "$tavern/public/scripts" "$tavern/public/scripts/extensions"
               "$tavern/public/scripts/extensions/third-party")
    else
        [[ "$user" != _* && "$user" != .* && "$user" != */* ]] || return 1
        [[ -d "$tavern/data" && ! -L "$tavern/data" &&
           -d "$tavern/data/$user" && ! -L "$tavern/data/$user" ]] || return 1
        paths=("$tavern/data/$user/extensions")
    fi
    for path in "${paths[@]}"; do
        [ ! -L "$path" ] || return 1
        if [ -e "$path" ] && [ ! -d "$path" ]; then return 1; fi
    done
    printf '%s\n' "${paths[-1]}"
}

# 结果写入调用菜单声明的 local selected_plugin_user。
select_plugin_scope() {
    local action="$1" tavern="$HOME/SillyTavern" idx max i user
    local -a user_dirs
    if [[ ! -d "$tavern" || -L "$tavern" ]]; then
        echo -e "${RED}${BOLD}>> 未检测到 SillyTavern 目录，请先安装酒馆。${NC}"
        press_any_key; return 1
    fi
    while true; do
        user_dirs=()
        if [[ -d "$tavern/data" && ! -L "$tavern/data" ]]; then
            mapfile -d '' -t user_dirs < <(
                find "$tavern/data" -mindepth 1 -maxdepth 1 -type d \
                    ! -name '_*' ! -name '.*' -print0 | LC_ALL=C sort -z
            )
        fi
        menu_screen
        printf '%b==== 选择插件%s范围 ====%b\n' "$CYAN$BOLD" "$action" "$NC"
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 公有目录（所有用户）${NC}"
        for i in "${!user_dirs[@]}"; do
            user="${user_dirs[$i]##*/}"
            printf '%b%s. %b用户：%s%b\n' "$BLUE$BOLD" "$((i+2))" "$GREEN$BOLD" "${user//[[:cntrl:]]/?}" "$NC"
        done
        if [[ -L "$tavern/data" || ( -e "$tavern/data" && ! -d "$tavern/data" ) ]]; then
            echo -e "${RED}${BOLD}>> 用户数据目录异常，无法列出用户。${NC}"
        elif [ "${#user_dirs[@]}" -eq 0 ]; then
            echo -e "${YELLOW}${BOLD}>> 未检测到用户目录，可选择公有目录。${NC}"
        fi
        max=$((${#user_dirs[@]}+1))
        printf '%b请选择范围（0-%s），输入序号后回车：%b' "$CYAN$BOLD" "$max" "$NC"
        IFS= read -r idx || return 1
        [ "$idx" != 0 ] || return 1
        if [[ "$idx" =~ ^[1-9][0-9]*$ && ${#idx} -le ${#max} ]] && (( idx <= max )); then
            if [ "$idx" = 1 ]; then
                selected_plugin_user=""
            else
                selected_plugin_user="${user_dirs[$((idx-2))]##*/}"
            fi
            if plugin_scope_path "$selected_plugin_user" >/dev/null; then return 0; fi
            echo -e "${RED}${BOLD}>> 所选目录不存在或包含符号链接，请检查后重试。${NC}"
            press_any_key
        else
            invalid_choice
        fi
    done
}

install_community_plugin() {
    local name="$1" repo="$2" folder="$3" user="${4-}" ans
    # 范围参数必须显式传入，防止遗漏时意外写入公有目录。
    [ "$#" -eq 4 ] || return 1
    [[ -n "$folder" && "$folder" != .* && "$folder" != */* ]] || return 1
    show_community_plugin_details "$folder" || return 1
    echo -ne "${YELLOW}${BOLD}是否安装${name}？（y/N）：${NC}"
    read_key ans || return 1
    if [[ ! "$ans" =~ ^[yY]$ ]]; then
        echo -e "${YELLOW}${BOLD}>> 已取消安装。${NC}"
        press_any_key; return
    fi
    local status=0
    clone_community_plugin "$repo" "$folder" "$user" || status=$?
    press_any_key
    return "$status"
}

clone_community_plugin() (
    local repo="$1" folder="$2" user="$3" temporary_dir plugin_root plugin_dir path identity maintenance_fd
    acquire_maintenance_lock || return 1
    plugin_root=$(plugin_scope_path "$user") || {
        echo -e "${RED}${BOLD}>> 所选目录不存在或包含符号链接，已取消安装。${NC}"
        return 1
    }
    plugin_dir="$plugin_root/$folder"
    if [ -e "$plugin_dir" ] || [ -L "$plugin_dir" ]; then
        echo -e "${YELLOW}${BOLD}>> 插件已存在，无需重复安装。${NC}"
        return 0
    fi
    # 私有范围只创建 extensions；公有范围逐级创建，均不补建酒馆或用户。
    if [ -z "$user" ]; then
        for path in "$HOME/SillyTavern/public" "$HOME/SillyTavern/public/scripts" \
                    "$HOME/SillyTavern/public/scripts/extensions" "$plugin_root"; do
            if [ ! -d "$path" ] && ! mkdir -- "$path"; then
                echo -e "${RED}${BOLD}>> 无法创建插件目录，请检查存储空间或目录权限。${NC}"
                return 1
            fi
        done
    elif [ ! -d "$plugin_root" ] && ! mkdir -- "$plugin_root"; then
        echo -e "${RED}${BOLD}>> 无法创建插件目录，请检查用户目录或目录权限。${NC}"
        return 1
    fi
    plugin_scope_path "$user" >/dev/null || {
        echo -e "${RED}${BOLD}>> 所选目录已发生变化，已取消安装。${NC}"
        return 1
    }
    identity=$(stat -c %d:%i -- "$plugin_root") || return 1
    temporary_dir=$(mktemp -d "$plugin_root/.plugin-install.XXXXXX") || {
        echo -e "${RED}${BOLD}>> 创建插件临时目录失败，请检查存储空间或目录权限。${NC}"
        return 1
    }
    # 仅清理由本次操作创建且仍在原范围内的暂存目录。
    trap 'if [[ -d "$temporary_dir" && ! -L "$temporary_dir" ]] &&
              plugin_scope_path "$user" >/dev/null && [[ "$(stat -c %d:%i -- "$plugin_root")" == "$identity" ]]; then
              rm -rf -- "$temporary_dir"
          fi' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    if github_request git clone --depth 1 "$repo" "$temporary_dir" &&
       plugin_scope_path "$user" >/dev/null &&
       [[ "$(stat -c %d:%i -- "$plugin_root")" == "$identity" &&
          ! -L "$temporary_dir" && -f "$temporary_dir/manifest.json" &&
          -s "$temporary_dir/manifest.json" && ! -L "$temporary_dir/manifest.json" &&
          ! -e "$plugin_dir" && ! -L "$plugin_dir" ]] &&
       mv -nT -- "$temporary_dir" "$plugin_dir" && [ ! -e "$temporary_dir" ]; then
        echo -e "${GREEN}${BOLD}>> 安装成功。${NC}"
    else
        echo -e "${RED}${BOLD}>> 安装失败，请检查网络、插件清单和目录权限。${NC}"
        return 1
    fi
)

plugin_option() {
    local gap
    if (( ${COLUMNS:-48} < 40 )); then
        gap=$'\n   '
    else
        # 标题为固定的七个插件名，分隔位置按显示列数对齐。
        case "$1" in
            1|2) gap='        ' ;;
            3|6) gap='      ' ;;
            4) gap='           ' ;;
            5) gap='          ' ;;
            7) gap=' ' ;;
        esac
    fi
    printf '%b%s. %s%s%b（%s）%b\n' "$3$BOLD" "$1" "$2" "$gap" "$5$BOLD" "$4" "$NC"
}

plugin_install_menu() {
    local selected_plugin_user scope_label plugin_choice
    while select_plugin_scope "安装"; do
        scope_label="公有目录（所有用户）"
        [ -z "$selected_plugin_user" ] || scope_label="用户：$selected_plugin_user"
        while true; do
            menu_screen
            menu_title "插件安装" 8
            printf '%b当前范围：%s%b\n' "$CYAN$BOLD" "$scope_label" "$NC"
            echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
            plugin_option 1 酒馆助手 "$GREEN" 脚本与交互界面 "$YELLOW"
            plugin_option 2 记忆表格 "$BLUE" 结构化长期记忆 "$GREEN"
            plugin_option 3 自定义模型 "$MAGENTA" 补充模型名称 "$CYAN"
            plugin_option 4 小白X "$CYAN" 剧情与互动工具 "$GREEN"
            plugin_option 5 柏宝书 "$BRIGHT_BLUE" 摘要与记忆召回 "$GREEN"
            plugin_option 6 提示词模板 "$BRIGHT_MAGENTA" "EJS 动态提示词" "$CYAN"
            plugin_option 7 龙血玄黄·数据库 "$GREEN" 剧情数据与世界书 "$CYAN"
            menu_rule
            echo -ne "${CYAN}${BOLD}请选择操作（0-7）：${NC}"
            read_key plugin_choice || return 0
            case "$plugin_choice" in
                0) break ;;
                1) install_community_plugin "酒馆助手" "https://github.com/N0VI028/JS-Slash-Runner" "JS-Slash-Runner" "$selected_plugin_user" ;;
                2) install_community_plugin "记忆表格" "https://github.com/muyoou/st-memory-enhancement" "st-memory-enhancement" "$selected_plugin_user" ;;
                3) install_community_plugin "自定义模型" "https://github.com/LenAnderson/SillyTavern-CustomModels" "SillyTavern-CustomModels" "$selected_plugin_user" ;;
                4) install_community_plugin "小白X" "https://github.com/RT15548/LittleWhiteBox" "LittleWhiteBox" "$selected_plugin_user" ;;
                5) install_community_plugin "柏宝书" "https://github.com/baibai-git/ST-BaiBai-Book" "ST-BaiBai-Book" "$selected_plugin_user" ;;
                6) install_community_plugin "提示词模板" "https://github.com/zonde306/ST-Prompt-Template" "ST-Prompt-Template" "$selected_plugin_user" ;;
                7) install_community_plugin "龙血玄黄·数据库" "https://github.com/AlbusKen/shujuku" "shujuku" "$selected_plugin_user" ;;
                *) invalid_choice ;;
            esac
        done
    done
    return 0
}

remove_selected_plugin() (
    local user="$1" selected="$2" identity="$3" root maintenance_fd
    acquire_maintenance_lock || return 1
    root=$(plugin_scope_path "$user") || return 1
    [[ "${selected%/*}" == "$root" && "${selected##*/}" != .* && -d "$selected" &&
       ! -L "$selected" && "$(stat -c %d:%i -- "$selected")" == "$identity" ]] || return 1
    rm -rf -- "$selected"
)

uninstall_plugins_from_scope() {
    local user="$1" scope_label="$2" plugin_root idx max i raw_name zh_name selected_dir ans identity
    local -a plugin_dirs
    local -A plugin_name_map=(
        [JS-Slash-Runner]="酒馆助手"
        [st-memory-enhancement]="记忆表格"
        [SillyTavern-CustomModels]="自定义模型"
        [LittleWhiteBox]="小白X"
        [ST-BaiBai-Book]="柏宝书"
        [ST-Prompt-Template]="提示词模板"
        [shujuku]="龙血玄黄·数据库"
    )
    while true; do
        plugin_root=$(plugin_scope_path "$user") || {
            echo -e "${RED}${BOLD}>> 所选目录不存在或包含符号链接，已取消卸载。${NC}"
            press_any_key; return
        }
        menu_screen
        menu_title "插件卸载" 8
        printf '%b当前范围：%s%b\n' "$CYAN$BOLD" "$scope_label" "$NC"
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        if [ ! -d "$plugin_root" ]; then
            echo -e "${YELLOW}${BOLD}>> 插件目录不存在，无插件可卸载。${NC}"
            press_any_key; return
        fi
        mapfile -d '' -t plugin_dirs < <(
            find "$plugin_root" -mindepth 1 -maxdepth 1 -type d ! -name '.*' -print0 | LC_ALL=C sort -z
        )
        if [ "${#plugin_dirs[@]}" -eq 0 ]; then
            echo -e "${YELLOW}${BOLD}>> 未检测到已安装插件。${NC}"
            press_any_key; return
        fi
        for i in "${!plugin_dirs[@]}"; do
            raw_name="${plugin_dirs[$i]##*/}"
            zh_name="${plugin_name_map[$raw_name]:-$raw_name}"
            zh_name=${zh_name//[[:cntrl:]]/?}
            printf '%b%s. %b%s%b\n' "$BLUE$BOLD" "$((i+1))" "$GREEN$BOLD" "$zh_name" "$NC"
        done
        echo -e "${CYAN}${BOLD}请输入要卸载的插件序号后回车（或0返回）：${NC}"
        IFS= read -r idx || return
        [ "$idx" != 0 ] || return 0
        max=${#plugin_dirs[@]}
        if [[ "$idx" =~ ^[1-9][0-9]*$ && ${#idx} -le ${#max} ]] && (( idx <= max )); then
            selected_dir="${plugin_dirs[$((idx-1))]}"
            raw_name="${selected_dir##*/}"
            zh_name="${plugin_name_map[$raw_name]:-$raw_name}"
            zh_name=${zh_name//[[:cntrl:]]/?}
            identity=$(stat -c %d:%i -- "$selected_dir") || { press_any_key; continue; }
            printf '%b是否卸载 %s？（y/N）：%b' "$YELLOW$BOLD" "$zh_name" "$NC"
            read_key ans || return
            if [[ "$ans" =~ ^[yY]$ ]]; then
                if ! plugin_scope_path "$user" >/dev/null ||
                   [[ ! -d "$selected_dir" || -L "$selected_dir" || "${selected_dir%/*}" != "$plugin_root" ]]; then
                    echo -e "${RED}${BOLD}>> 所选目录已发生变化，已取消卸载。${NC}"
                elif remove_selected_plugin "$user" "$selected_dir" "$identity"; then
                    printf '%b>> 插件 %s 已卸载。%b\n' "$GREEN$BOLD" "$zh_name" "$NC"
                else
                    echo -e "${RED}${BOLD}>> 卸载失败，请检查目录权限后重试。${NC}"
                fi
            else
                echo -e "${YELLOW}${BOLD}>> 已取消卸载。${NC}"
            fi
            press_any_key
        else
            invalid_choice
        fi
    done
}

plugin_uninstall_menu() {
    local selected_plugin_user scope_label
    while select_plugin_scope "卸载"; do
        scope_label="公有目录（所有用户）"
        [ -z "$selected_plugin_user" ] || scope_label="用户：$selected_plugin_user"
        uninstall_plugins_from_scope "$selected_plugin_user" "$scope_label"
    done
    return 0
}

plugin_menu() {
    local sub_choice
    while true; do
        menu_screen
        menu_title "酒馆插件" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 安装插件${NC}"
        echo -e "${RED}${BOLD}2. 卸载插件${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-2）：${NC}"
        read_key sub_choice || break
        case "$sub_choice" in
            0) break ;;
            1) plugin_install_menu ;;
            2) plugin_uninstall_menu ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 5. 系统维护
# =========================================================================
show_dependencies() {
    local dep color version
    menu_title "依赖版本信息" 12
    for dep in git node npm curl zip unzip flock; do
        case "$dep" in
            git) color=$BLUE ;;
            node) color=$GREEN ;;
            npm) color=$MAGENTA ;;
            *) color=$YELLOW ;;
        esac
        printf '%b%-7s%b' "$color$BOLD" "$dep" "$NC"
        if ! command -v "$dep" >/dev/null 2>&1; then
            echo -e "${RED}${BOLD}未安装${NC}"
            continue
        fi
        case "$dep" in
            zip|unzip) version=$("$dep" -v 2>/dev/null) ;;
            *) version=$("$dep" --version 2>/dev/null) ;;
        esac
        if [ "$dep" = zip ]; then version=${version#*$'\n'}; fi
        version=${version%%$'\n'*}
        case "$dep" in
            git) version=${version#git version } ;;
            curl) version=${version#curl }; version=${version%% *} ;;
            zip) version=${version#This is Zip }; version=${version%% *} ;;
            unzip) version=${version#UnZip }; version=${version%% *} ;;
            flock) version=${version#flock from util-linux } ;;
        esac
        printf '%s\n' "${version:-无法读取版本}"
    done
    menu_rule
    press_any_key
}

configure_termux_mirror() {
    local source="$PREFIX/etc/termux/mirrors/europe/packages.termux.dev"
    local target="$PREFIX/etc/termux/chosen_mirrors"
    if [ -e "$target" ] || [ -L "$target" ] || [ ! -f "$source" ]; then
        echo -e "${CYAN}${BOLD}>> 保留当前 Termux 镜像配置。${NC}"
    elif ln -sT -- "$source" "$target"; then
        echo -e "${GREEN}${BOLD}>> 已配置 Termux 官方镜像源。${NC}"
    else
        echo -e "${RED}${BOLD}>> 镜像配置失败，请检查 Termux 软件源。${NC}"
        return 1
    fi
}

ensure_termux_dependencies() {
    local dep
    local -a missing=()
    for dep in git curl zip unzip flock; do
        command -v "$dep" >/dev/null 2>&1 && continue
        if [ "$dep" = flock ]; then
            missing+=(util-linux)
        else
            missing+=("$dep")
        fi
    done
    if (( ${#missing[@]} )); then
        echo -e "${CYAN}${BOLD}>> 正在安装：${missing[*]}…${NC}"
        if ! pkg install -y "${missing[@]}"; then
            echo -e "${RED}${BOLD}>> 软件包安装失败，请检查网络和可用空间。${NC}"
            return 1
        fi
    fi
    if ! command -v node >/dev/null 2>&1; then
        echo -e "${CYAN}${BOLD}>> 正在安装 Node.js，优先使用长期支持版…${NC}"
        if ! { pkg install -y nodejs-lts || pkg install -y nodejs; }; then
            echo -e "${RED}${BOLD}>> Node.js 安装失败，请检查软件源。${NC}"
            return 1
        fi
    fi
    if ! command -v npm >/dev/null 2>&1 && ! pkg install -y npm; then
        echo -e "${RED}${BOLD}>> npm 安装失败，请检查软件源。${NC}"
        return 1
    fi
    for dep in git curl zip unzip flock node npm; do
        if ! command -v "$dep" >/dev/null 2>&1; then
            echo -e "${RED}${BOLD}>> 缺少必要命令：$dep。请检查软件包和 PATH。${NC}"
            return 1
        fi
    done
    if [[ -e "$HOME/.npmrc" && ! -f "$HOME/.npmrc" ]] \
       || ! (cd "$HOME" && NPM_CONFIG_PREFIX="$PREFIX" npm config get prefix >/dev/null); then
        echo -e "${RED}${BOLD}>> npm 配置检查失败，请检查 .npmrc 和文件权限。${NC}"
        return 1
    fi
}

# 等待用户按键前先退出执行操作的子 Shell，使维护锁和临时文件及时释放。
run_maintenance_task() {
    local status=0
    "$@" || status=$?
    (( status == 2 )) && return 0  # 用户选择返回或输入结束
    (( status >= 128 )) || press_any_key
    return "$status"
}

fix_dependencies() { run_maintenance_task repair_dependencies; }

repair_dependencies() (
    local maintenance_fd tavern="$HOME/SillyTavern"
    menu_title "修复依赖环境" 12
    if ! command -v flock >/dev/null 2>&1 && ! pkg install -y util-linux; then
        echo -e "${RED}${BOLD}>> flock 安装失败，已中止依赖修复。${NC}"
        return 1
    fi
    acquire_maintenance_lock || return 1
    if [[ -L "$tavern" || ( -e "$tavern" && ! -d "$tavern" ) || -L "$tavern/node_modules" ]]; then
        echo -e "${RED}${BOLD}>> 酒馆目录或依赖路径异常，请检查符号链接和文件类型。${NC}"
        return 1
    fi
    configure_termux_mirror || return 1
    if ! pkg update || ! pkg upgrade -y -o Dpkg::Options::="--force-confold"; then
        echo -e "${RED}${BOLD}>> 软件包更新失败，已中止依赖修复，请检查网络连接。${NC}"
        return 1
    fi
    ensure_termux_dependencies || return 1
    if [ -d "$tavern" ]; then
        if ! validate_tavern_installation "$tavern"; then
            echo -e "${RED}${BOLD}>> 酒馆本体校验失败，未安装项目依赖。请检查 server.js 和 package.json。${NC}"
            return 1
        fi
        if ! (cd "$tavern" && install_st_deps); then
            echo -e "${RED}${BOLD}>> 酒馆依赖安装失败，依赖修复尚未完成。${NC}"
            return 1
        fi
    fi
    echo -e "${GREEN}${BOLD}>> 依赖修复完成。${NC}"
)

export_tavern_data() { run_maintenance_task export_backup data; }
export_tavern_full() { run_maintenance_task export_backup full; }
import_tavern_data() { run_maintenance_task import_backup data; }
import_tavern_full() { run_maintenance_task import_backup full; }

prepare_backup_dir() {
    local directory="$1" operation="$2"
    check_storage_permission || return 1
    if [[ "$operation" = export && ! -e "$directory" && ! -L "$directory" ]]; then
        mkdir -p -- "$directory" 2>/dev/null || {
            echo -e "${RED}${BOLD}>> 无法创建备份目录，请检查共享存储权限。${NC}"
            return 1
        }
    fi
    if [[ -L "$directory" || ! -d "$directory" || ! -r "$directory" || ! -x "$directory" ||
          ( "$operation" = export && ! -w "$directory" ) ]]; then
        printf '%b>> 备份目录不存在、为符号链接或权限不足，请检查 %s%b\n' "$RED$BOLD" "$directory" "$NC"
        return 1
    fi
    if ! command -v unzip >/dev/null 2>&1 ||
       { [ "$operation" = export ] && ! command -v zip >/dev/null 2>&1; }; then
        echo -e "${RED}${BOLD}>> 缺少压缩工具，请先在「系统维护」中修复依赖环境。${NC}"
        return 1
    fi
    # 用户配置的压缩选项可能跳过文件、改变解压路径或覆盖已有内容。
    unset ZIP ZIPOPT UNZIP UNZIPOPT ZIPINFO ZIPINFOOPT
}

export_backup() (
    local kind="$1" directory="/storage/emulated/0/SillyTavern" now name maintenance_fd
    local -a parts=()
    prepare_backup_dir "$directory" export || return 1
    acquire_maintenance_lock || return 1
    now=$(date +%Y%m%d_%H%M%S) || return 1
    if [ "$kind" = full ]; then
        cd "$HOME" || return 1
        echo -e "${CYAN}${BOLD}>> 正在导出酒馆本体，已排除 node_modules…${NC}"
        create_backup full "SillyTavern_${now}.zip" "$directory" SillyTavern
    else
        if [[ -L "$HOME/SillyTavern" ]] || ! cd "$HOME/SillyTavern"; then
            echo -e "${RED}${BOLD}>> 酒馆目录不存在或为符号链接，无法导出。${NC}"
            return 1
        fi
        for name in data public; do
            if [[ -L "$name" || ( -e "$name" && ! -d "$name" ) ]]; then
                echo -e "${RED}${BOLD}>> $name 不是实体目录，已中止导出。${NC}"
                return 1
            fi
            [ -d "$name" ] && parts+=("$name")
        done
        if (( ! ${#parts[@]} )); then
            echo -e "${YELLOW}${BOLD}>> 未找到 data 或 public 目录，无数据可导出。${NC}"
            return 1
        fi
        echo -e "${CYAN}${BOLD}>> 正在导出酒馆数据（${parts[*]}）…${NC}"
        create_backup data "SillyTavern-Data_${now}.zip" "$directory" "${parts[@]}"
    fi
)

import_backup() (
    local kind="$1" directory="/storage/emulated/0/SillyTavern" pattern title i fname idx
    local -a backup_files=()
    prepare_backup_dir "$directory" import || return 1
    if [ "$kind" = full ]; then
        title="导入酒馆本体"
        pattern="SillyTavern_*.zip"
    else
        title="导入酒馆数据"
        pattern="SillyTavern-Data_*.zip"
    fi
    list_backup_files "$directory" "$pattern"
    if (( ! ${#backup_files[@]} )); then
        printf '%b>> 未找到备份，请将 %s 放入 %s。%b\n' "$YELLOW$BOLD" "$pattern" "$directory" "$NC"
        return 1
    fi
    menu_screen
    menu_title "$title" 12
    echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
    for i in "${!backup_files[@]}"; do
        fname=${backup_files[$i]##*/}
        printf '%b%d. %s%b\n' "$GREEN$BOLD" "$((i+1))" "${fname//[[:cntrl:]]/?}" "$NC"
    done
    while true; do
        echo -ne "${CYAN}${BOLD}备份序号（回车确认）：${NC}"
        IFS= read -r idx || return 2
        [ -n "$idx" ] || continue
        [ "$idx" != 0 ] || return 2
        if [[ "$idx" =~ ^[1-9][0-9]{0,8}$ ]] && (( idx <= ${#backup_files[@]} )); then
            break
        fi
        echo -e "${RED}${BOLD}>> 序号无效，请重新输入。${NC}"
    done
    restore_backup "$kind" "${backup_files[$((idx-1))]}"
)

restore_backup() (
    local kind="$1" selected="$2" maintenance_fd target_root="$HOME" copy_dir stage="" archive
    local scope name confirm preserve=0
    local -a restore_dirs=()
    acquire_restore_lock || return 1
    if [[ -L "$selected" || ! -f "$selected" || -L "${selected%/*}" ]]; then
        echo -e "${RED}${BOLD}>> 备份文件已变更或为符号链接，请重新选择。${NC}"
        return 1
    fi
    if [ "$kind" = data ]; then
        target_root="$HOME/SillyTavern"
        if [[ ! -d "$target_root" || -L "$target_root" ]]; then
            echo -e "${RED}${BOLD}>> 酒馆目录不存在或为符号链接，请先检查酒馆本体。${NC}"
            return 1
        fi
    fi

    # 共享存储中的文件可被其他应用随时改写。确认、校验和解压均使用同一份私有副本。
    copy_dir=$(mktemp -d "$HOME/.st_source.XXXXXX") || {
        echo -e "${RED}${BOLD}>> 无法创建临时目录，请检查主目录权限和剩余空间。${NC}"
        return 1
    }
    cleanup_restore() {
        rm -rf -- "$copy_dir"
        if (( ! preserve )) && [[ -n "$stage" ]]; then rm -rf -- "$stage"; fi
    }
    trap cleanup_restore EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    archive="$copy_dir/backup.zip"
    echo -e "${CYAN}${BOLD}>> 正在检查备份内容和可用空间…${NC}"
    if ! cp -P -- "$selected" "$archive" || [[ ! -f "$archive" || -L "$archive" ]]; then
        echo -e "${RED}${BOLD}>> 无法读取备份，请检查文件、权限和剩余空间。${NC}"
        return 1
    fi
    if ! scope=$(archive_scope "$archive" "$kind") || ! check_archive_entries "$archive" "$HOME"; then
        echo -e "${RED}${BOLD}>> 备份预检失败，请检查压缩包、目录结构和可用空间。${NC}"
        return 1
    fi
    read -r -a restore_dirs <<< "$scope"
    for name in "${restore_dirs[@]}"; do
        check_restore_targets "$target_root/$name" || return 1
    done
    if [ "$kind" = full ]; then
        echo -e "${YELLOW}${BOLD}>> 本体备份包含可执行脚本和配置，请仅恢复可信来源的备份。${NC}"
    fi
    if [[ "$kind" = data || -d "$HOME/SillyTavern" ]]; then
        echo -e "${YELLOW}${BOLD}>> 将整体替换 ${scope}，未备份的修改会丢失。${NC}"
        echo -ne "${YELLOW}${BOLD}>> 确认覆盖？（y/N）：${NC}"
        read_key confirm || return 2
        if [[ "$confirm" != [yY] ]]; then
            echo -e "${YELLOW}${BOLD}>> 已取消恢复，现有数据未改动。${NC}"
            return 0
        fi
    fi

    echo -e "${CYAN}${BOLD}>> 正在校验并解压备份…${NC}"
    if ! unzip -t -P '' "$archive" >/dev/null 2>&1; then
        echo -e "${RED}${BOLD}>> 备份校验失败，现有数据未改动。${NC}"
        return 1
    fi
    stage=$(mktemp -d "$HOME/.st_restore.XXXXXX") || {
        echo -e "${RED}${BOLD}>> 无法创建解压目录，请检查主目录权限和剩余空间。${NC}"
        return 1
    }
    if ! unzip -o -P '' "$archive" -d "$stage" >/dev/null 2>&1 || ! validate_restore_tree "$stage" "$scope"; then
        echo -e "${RED}${BOLD}>> 解压或目录校验失败，请检查备份、Node.js 兼容性和剩余空间。现有数据未改动。${NC}"
        return 1
    fi
    if [[ "$kind" = full && -d "$HOME/SillyTavern/data" && ! -d "$stage/SillyTavern/data" ]]; then
        echo -e "${YELLOW}${BOLD}>> 备份未包含 data 目录，继续恢复将移除现有用户数据。${NC}"
        echo -ne "${YELLOW}${BOLD}>> 仍要恢复？（y/N）：${NC}"
        if ! read_key confirm || [[ "$confirm" != [yY] ]]; then
            echo -e "${YELLOW}${BOLD}>> 已取消恢复，现有数据未改动。${NC}"
            return 1
        fi
    fi

    preserve=1
    if ! commit_restore "$stage" "$target_root" "${restore_dirs[@]}"; then
        printf '%b>> 替换失败，请检查回滚提示并保留临时副本 %s%b\n' "$RED$BOLD" "$stage" "$NC"
        return 1
    fi
    preserve=0
    echo -e "${GREEN}${BOLD}>> 恢复成功（${scope}）。${NC}"
    if [ "$kind" = full ]; then
        echo -e "${YELLOW}${BOLD}>> 首次启动可能需要联网安装依赖。${NC}"
    fi
)

# =========================================================================
# 5.7 酒馆版本切换
# =========================================================================
# 标签显示和序号选择共用同一次查询，按对象 ID 校验确认时看到的版本。
list_version_tags() {
    local current_version snapshot object tag date
    if ! current_version=$(git describe --tags --exact-match HEAD 2>/dev/null); then
        current_version=${current_ref#refs/heads/}
        [ -n "$current_version" ] || current_version="分离的提交 ${local_commit:0:12}"
    fi
    printf '%b>> 当前版本：%s%b\n' "$YELLOW$BOLD" "$current_version" "$NC"
    echo -e "${CYAN}${BOLD}>> 正在获取最新版本标签…${NC}"
    if ! github_request git fetch --tags --quiet origin; then
        echo -e "${YELLOW}${BOLD}>> 标签更新失败，以下为本地标签。${NC}"
    fi
    if ! snapshot=$(git --no-pager for-each-ref --sort=creatordate \
            --format='%(objectname)%09%(refname:strip=2)%09%(creatordate:short)' refs/tags); then
        echo -e "${RED}${BOLD}>> 无法读取版本标签，请检查本地仓库。${NC}"
        return 1
    fi
    menu_title "可用版本标签" 12
    while IFS=$'\t' read -r object tag date; do
        [[ -n "$object" && -n "$tag" && -n "$date" ]] || continue
        version_tags+=("$tag")
        version_objects+=("$object")
        printf '%b%2d%b %s %b%s%b\n' "$CYAN" "${#version_tags[@]}" "$NC" "$date" "$GREEN" "$tag" "$NC"
    done <<< "$snapshot"
    if (( ${#version_tags[@]} == 0 )); then
        echo -e "${YELLOW}${BOLD}>> 未检测到可用版本标签。${NC}"
        return 1
    fi
}

show_version_tags() (
    local maintenance_fd current_ref local_commit
    local -a version_tags=() version_objects=()
    echo -e "\n${CYAN}${BOLD}==== 查看版本标签 ====${NC}"
    acquire_maintenance_lock && enter_tavern_repository && list_version_tags || { press_any_key; return 1; }
    press_any_key
)

switch_tavern_version() (
    local maintenance_fd current_ref local_commit saved_ref input_number selected_tag selected_object target confirm
    local -a version_tags=() version_objects=()
    echo -e "\n${CYAN}${BOLD}==== 切换酒馆版本 ====${NC}"
    acquire_maintenance_lock && enter_tavern_repository node npm && prepare_version_change check ||
        { press_any_key; return 1; }

    # 离开分离的 HEAD 前，确保当前提交仍可从本地分支或标签找回。
    if [[ -z "$current_ref" ]] &&
       { ! saved_ref=$(git for-each-ref --count=1 --contains="$local_commit" --format='%(refname)' refs/heads refs/tags) ||
         [[ -z "$saved_ref" ]]; }; then
        echo -e "${YELLOW}${BOLD}>> 当前提交未保存在本地分支或标签中，请先创建分支保存。${NC}"
        press_any_key; return 1
    fi
    list_version_tags || { press_any_key; return 1; }
    while true; do
        echo -ne "${CYAN}${BOLD}请输入版本序号后回车（0 返回）：${NC}"
        IFS= read -r input_number || return 0
        [[ "$input_number" == 0 ]] && return 0
        if [[ "$input_number" =~ ^[1-9][0-9]{0,8}$ ]] && (( input_number <= ${#version_tags[@]} )); then
            break
        fi
        echo -e "${RED}${BOLD}>> 序号无效，请输入列表中的编号。${NC}"
    done
    selected_tag=${version_tags[input_number-1]}
    selected_object=${version_objects[input_number-1]}
    printf '%b>> 即将切换到版本：%s%b\n' "$YELLOW$BOLD" "$selected_tag" "$NC"
    echo -ne "${YELLOW}${BOLD}确认切换？（y/n）：${NC}"
    read_key confirm || return 0
    [[ "$confirm" == [yY] ]] || return 0

    if [[ "$(git rev-parse --verify "refs/tags/$selected_tag")" != "$selected_object" ]] ||
       ! target=$(git rev-parse --verify "$selected_object^{commit}"); then
        echo -e "${RED}${BOLD}>> 标签已变化或未指向有效提交，请重新选择。${NC}"
        press_any_key; return 1
    fi
    if ! check_version_compatibility "$target"; then
        echo -e "${RED}${BOLD}>> 目标版本的本体或运行环境检查失败，已保留现有代码和依赖。${NC}"
        press_any_key; return 1
    fi
    prepare_version_change apply || { press_any_key; return 1; }
    if ! git switch --detach --no-overwrite-ignore "$target"; then
        echo -e "${RED}${BOLD}>> 版本切换失败，请检查上方 Git 提示。${NC}"
        press_any_key; return 1
    fi
    if ! install_st_deps; then
        echo -e "${RED}${BOLD}>> 代码已切换，但依赖安装失败。请检查网络和日志，再到系统维护中修复依赖环境。${NC}"
        press_any_key; return 1
    fi
    printf '%b>> 版本切换完成，依赖已安装。当前版本：%s%b\n' "$GREEN$BOLD" "$selected_tag" "$NC"
    press_any_key
)

show_version_switch_help() {
    menu_title "酒馆版本切换指南" 16
    echo -e "${YELLOW}${BOLD}切换前请先备份${NC}"
    echo "不同版本的数据格式可能不同。请先在系统维护中导出备份，并保存代码修改。"
    echo -e "\n${CYAN}${BOLD}选择版本${NC}"
    echo "查看标签时会尝试更新列表。网络不可用时，仍可选择本地标签。"
    echo "选择「切换酒馆版本」，输入序号后回车，再按 y 确认。输入 0 可返回。"
    echo "脚本会先检查目标版本的 Node.js 要求，再切换代码并安装依赖。"
    echo -e "\n${CYAN}${BOLD}切换后${NC}"
    echo "若依赖安装失败，请检查网络和 Node.js 版本，在系统维护中选择「修复依赖环境」。"
    echo "要返回 release 分支，请在主菜单选择「更新酒馆」。"
    press_any_key
}

version_switch_menu() {
    local version_choice
    while true; do
        menu_screen
        menu_title "酒馆版本切换" 12
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 查看版本标签${NC}"
        echo -e "${BLUE}${BOLD}2. 切换酒馆版本${NC}"
        echo -e "${MAGENTA}${BOLD}3. 版本切换帮助${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-3）：${NC}"
        read_key version_choice || break

        case "$version_choice" in
            0) break ;;
            1) show_version_tags ;;
            2) switch_tavern_version ;;
            3) show_version_switch_help ;;
            *) invalid_choice ;;
        esac
    done
}

maintenance_menu() {
    local sub_choice
    while true; do
        menu_screen
        menu_title "系统维护" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${BLUE}${BOLD}1. 查看依赖版本${NC}"
        echo -e "${GREEN}${BOLD}2. 修复依赖环境${NC}"
        echo -e "${YELLOW}${BOLD}3. 导出酒馆数据${NC}"
        echo -e "${MAGENTA}${BOLD}4. 导出酒馆本体${NC}"
        echo -e "${GREEN}${BOLD}5. 导入酒馆数据${NC}"
        echo -e "${BLUE}${BOLD}6. 导入酒馆本体${NC}"
        echo -e "${CYAN}${BOLD}7. 酒馆版本切换${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-7）：${NC}"
        read_key sub_choice || break
        case "$sub_choice" in
            0) break ;;
            1) show_dependencies ;;
            2) fix_dependencies ;;
            3) export_tavern_data ;;
            4) export_tavern_full ;;
            5) import_tavern_data ;;
            6) import_tavern_full ;;
            7) version_switch_menu ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 6. 脚本管理
# =========================================================================
# 远程清单只提供版本和 HTTPS 资源。调用者声明 local -A manifest。
read_remote_manifest() {
    local tmp line key value
    local -a lines
    tmp=$(mktemp "$HOME/.env.remote.XXXXXX") || return 1
    if ! download_resource "$REMOTE_ENV_URL" "$tmp" 30 ||
       IFS= read -r -d '' line < "$tmp" || ! mapfile -t lines < "$tmp"; then
        rm -f -- "$tmp"
        return 1
    fi
    rm -f -- "$tmp"
    for line in "${lines[@]}"; do
        line=${line%$'\r'}
        [[ "$line" == *=* ]] || continue
        key=${line%%=*}
        value=${line#*=}
        case "$key" in
            INSTALL_VERSION|MENU_VERSION) valid_version "$value" || return 1 ;;
            DISCORD_DOWNLOAD|JIUGUAN_LINK|LEINAO_LINK|LVCHENG_LINK|PRISM_LINK)
                [[ "$value" =~ ^https://[[:alnum:]][[:alnum:].-]+(/[^[:space:][:cntrl:]\\]*)?$ ]] || continue ;;
            *) continue ;;
        esac
        [[ ! -v "manifest[$key]" ]] || return 1
        manifest[$key]=$value
    done
    [[ -n "${manifest[INSTALL_VERSION]:-}" && -n "${manifest[MENU_VERSION]:-}" ]]
}

# 先完整校验所有需要升级的脚本，再逐个替换。切换失败时还原已写入的脚本。
apply_script_updates() (
    local maintenance_fd stage name version key kind target status=0 committed=0
    local -A manifest=() urls=([Install]="$REMOTE_INSTALL_URL" [Menu]="$REMOTE_MENU_URL")
    local -a pending=() applied=()
    acquire_maintenance_lock || return 1
    if ! read_remote_manifest; then
        echo -e "${RED}${BOLD}>> 无法获取有效的版本清单，请检查网络或稍后重试。${NC}"
        return 1
    fi
    stage=$(mktemp -d "$HOME/.st_update.XXXXXX") || return 1
    finish_script_update() {
        local item failed=0
        trap '' INT TERM HUP
        if (( ! committed )); then
            for item in "${applied[@]}"; do
                [[ ! -e "$stage/$item.sh" ]] || continue
                if [[ -f "$stage/$item.old" ]]; then
                    mv -fT -- "$stage/$item.old" "$HOME/$item.sh" || failed=1
                else
                    rm -f -- "$HOME/$item.sh" || failed=1
                fi
            done
        fi
        if (( failed )); then
            printf '%b>> 回滚未完成，请保留并检查原文件副本 %s%b\n' "$RED$BOLD" "$stage" "$NC"
        else
            rm -rf -- "$stage"
        fi
    }
    trap finish_script_update EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    for name in Install Menu; do
        key="${name^^}_VERSION"
        target="$HOME/$name.sh"
        version=0
        if [[ "$name" = Menu || -e "$target" || -L "$target" ]]; then
            if ! version=$(get_version "$target" "$key"); then
                echo -e "${RED}${BOLD}>> 无法读取 $name.sh 的版本，请检查本地文件。${NC}"
                return 1
            fi
        fi
        printf '%b>> %s.sh 本地版本 %s，远程版本 %s%b\n' "$YELLOW$BOLD" "$name" "$version" "${manifest[$key]}" "$NC"
        if [[ "$version" -ge "${manifest[$key]}" ]]; then
            echo -e "${GREEN}${BOLD}>> $name.sh 无需更新。${NC}"
            continue
        fi
        if [[ "$version" != 0 ]]; then cp -p -- "$target" "$stage/$name.old" || return 1; fi
        kind=${name,,}
        download_validated "${urls[$name]}" "$stage/$name.sh" "$kind" "${manifest[$key]}" || return 1
        pending+=("$name")
    done
    for name in "${pending[@]}"; do
        target="$HOME/$name.sh"
        [[ ! -L "$target" ]] || return 1
        applied+=("$name")
        if [[ -f "$stage/$name.old" ]]; then
            [[ -f "$target" ]] && cmp -s -- "$target" "$stage/$name.old" &&
                mv -fT -- "$stage/$name.sh" "$target" || return 1
        else
            mv -nT -- "$stage/$name.sh" "$target" && [[ ! -e "$stage/$name.sh" ]] || return 1
        fi
    done
    committed=1
    for name in "${pending[@]}"; do
        echo -e "${GREEN}${BOLD}>> $name.sh 已更新。${NC}"
        [[ "$name" != Menu ]] || status=10
    done
    return "$status"
)

check_update() {
    local status=0
    echo -e "\n${CYAN}${BOLD}==== 检查脚本更新 ====${NC}"
    apply_script_updates || status=$?
    case "$status" in
        0) press_any_key ;;
        10)
            echo -e "${CYAN}${BOLD}>> 正在重启菜单…${NC}"
            exec bash "$HOME/Menu.sh" ;;
        *)
            echo -e "${RED}${BOLD}>> 脚本更新失败，请检查网络、本地文件和目录权限。${NC}"
            press_any_key; return "$status" ;;
    esac
}

show_update_log() {
    echo -e "\n${CYAN}${BOLD}==== 更新日志 ====${NC}"
    echo -e "${MAGENTA}${BOLD}脚本更新日期：${YELLOW}${BOLD}${UPDATE_DATE}${NC}"
    echo -e "${CYAN}${BOLD}更新内容：${NC}${UPDATE_CONTENT}"
    menu_rule
    press_any_key
}

uninstall_all_files() (
    local maintenance_fd confirm name file profile autostart
    local -a targets=()
    echo -e "\n${CYAN}${BOLD}==== 卸载警告 ====${NC}"
    echo -e "${RED}${BOLD}>> 将删除 ~/SillyTavern 及其中的聊天、配置和插件，并清理项目脚本和自启动。此操作不可撤销！${NC}"
    echo -e "${YELLOW}${BOLD}>> 请先导出备份。共享存储中的备份、字体和 ~/.env 会保留。${NC}"
    echo -ne "${YELLOW}${BOLD}确认卸载？（y/N）：${NC}"
    read_key confirm || return 2
    if [[ "$confirm" != [yY] ]]; then
        echo -e "${YELLOW}${BOLD}>> 已取消卸载。${NC}"
        return 2
    fi
    acquire_maintenance_lock || { press_any_key; return 1; }
    if [[ -e "$HOME/SillyTavern" || -L "$HOME/SillyTavern" ]]; then
        if ! validate_tavern_installation "$HOME/SillyTavern"; then
            echo -e "${RED}${BOLD}>> 无法确认 ~/SillyTavern 的归属，已中止卸载。请检查本体文件和 Node.js。${NC}"
            press_any_key; return 1
        fi
        targets+=("$HOME/SillyTavern")
    fi
    for name in Menu Install; do
        file="$HOME/$name.sh"
        [[ -e "$file" || -L "$file" ]] || continue
        if get_version "$file" "${name^^}_VERSION" >/dev/null && grep -q '^# SillyTavern-Termux ' "$file"; then
            targets+=("$file")
        else
            echo -e "${YELLOW}${BOLD}>> 未确认 $name.sh 归属，已保留。${NC}"
        fi
    done
    file="$HOME/.st-memory-limit"
    if [[ -f "$file" && ! -L "$file" ]] && memory_limit_is_valid "$(<"$file")"; then
        targets+=("$file")
    fi
    # 兼容旧版启动行，仅清理明确引用本项目菜单的命令，保留注释、别名和链接文件。
    # shellcheck disable=SC2016
    autostart='^[[:space:]]*(# SillyTavern-Termux 菜单自启动[[:space:]]*|bash[[:space:]]+(\$HOME/Menu\.sh|"\$HOME/Menu\.sh")([[:space:]]+(#.*)?)?)$'
    for profile in "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do
        [[ -f "$profile" && ! -L "$profile" ]] || continue
        if grep -qE "$autostart" "$profile"; then
            sed -i -E "\~${autostart}~d" "$profile" && continue
        elif [[ $? == 1 ]]; then
            continue
        fi
        printf '%b>> 无法清理自启动，已中止卸载。请检查 %s%b\n' "$RED$BOLD" "$profile" "$NC"
        press_any_key; return 1
    done
    if (( ${#targets[@]} )) && ! rm -rf -- "${targets[@]}"; then
        echo -e "${RED}${BOLD}>> 卸载未完成，请检查文件和目录权限。${NC}"
        press_any_key; return 1
    fi
    echo -e "${GREEN}${BOLD}>> 卸载完成，已清理项目文件。${NC}"
)

uninstall_all() {
    local status
    if uninstall_all_files; then
        exit 0
    else
        status=$?
        [ "$status" -eq 2 ] && return 0
        return "$status"
    fi
}

script_manage_menu() {
    local sub_choice
    while true; do
        menu_screen
        menu_title "脚本管理" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${BLUE}${BOLD}1. 菜单脚本更新${NC}"
        echo -e "${GREEN}${BOLD}2. 查看更新日志${NC}"
        echo -e "${RED}${BOLD}3. 一键卸载酒馆${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-3）：${NC}"
        read_key sub_choice || break
        case "$sub_choice" in
            0) break ;;
            1) check_update ;;
            2) show_update_log ;;
            3) uninstall_all ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 7. 关于脚本
# =========================================================================
about_script_menu() {
    local about_choice
    while true; do
        menu_screen
        menu_title "关于脚本" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 作者信息${NC}"
        echo -e "${BLUE}${BOLD}2. 加群交流${NC}"
        echo -e "${MAGENTA}${BOLD}3. 邮件反馈${NC}"
        echo -e "${BLUE}${BOLD}4. 资源获取${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-4）：${NC}"
        read_key about_choice || break
        case "$about_choice" in
            0) break ;;
            1)
                echo -e "\n${CYAN}${BOLD}==== 作者信息 ====${NC}"
                echo -e "${GREEN}${BOLD}作者：欤歡${NC}"
                echo -e "${MAGENTA}${BOLD}QQ一群：${QQ_GROUP_1}${NC}"
                echo -e "${MAGENTA}${BOLD}QQ二群：${QQ_GROUP_2}${NC}"
                echo -e "${BLUE}${BOLD}邮箱：$FEEDBACK_EMAIL${NC}"
                echo -e "${CYAN}${BOLD}终端字体：Maple Mono NF CN${NC}"
                echo -e "${GREEN}${BOLD}字体作者：subframe7536${NC}"
                echo -e "${CYAN}${BOLD}字体来源\nhttps://github.com/subframe7536/maple-font${NC}"
                echo -e "${MAGENTA}${BOLD}字体许可：SIL Open Font License 1.1${NC}"
                menu_rule
                press_any_key
                ;;
            2) qq_groups_menu ;;
            3)
                echo -e "\n${CYAN}${BOLD}==== 邮件反馈 ====${NC}"
                printf '%b收件人%b\n%b%s%b\n' "$CYAN$BOLD" "$NC" "$BLUE$BOLD" "$FEEDBACK_EMAIL" "$NC"
                if start_android_activity -a android.intent.action.SENDTO -d "mailto:$FEEDBACK_EMAIL"; then
                    echo -e "${GREEN}${BOLD}>> 已调用系统邮件应用。${NC}"
                else
                    echo -e "${YELLOW}${BOLD}>> 无法打开邮件应用，请复制上方地址。${NC}"
                fi
                press_any_key
                ;;
            4) resource_links_menu ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 7.2 加群交流
# =========================================================================
qq_groups_menu() {
    local group_choice
    while true; do
        menu_screen
        menu_title "加群交流" 8
        echo -e "${GREEN}${BOLD}欢迎加入 SillyTavern-Termux 用户交流群！${NC}"
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${MAGENTA}${BOLD}1. QQ一群：${QQ_GROUP_1}${NC}"
        echo -e "${BLUE}${BOLD}2. QQ二群：${QQ_GROUP_2}${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-2）：${NC}"
        read_key group_choice || break
        case "$group_choice" in
            0) break ;;
            1) open_link_menu "QQ一群（${QQ_GROUP_1}）" "$QQ_GROUP_1_LINK" ;;
            2) open_link_menu "QQ二群（${QQ_GROUP_2}）" "$QQ_GROUP_2_LINK" ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 7.4 资源获取
# =========================================================================
resource_links_menu() {
    local res_choice
    while true; do
        menu_screen
        menu_title "资源获取" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 应用安装${NC}"
        echo -e "${BLUE}${BOLD}2. 酒馆社群${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-2）：${NC}"
        read_key res_choice || break
        case "$res_choice" in
            0) break ;;
            1) install_app_menu ;;
            2) community_links_menu ;;
            *) invalid_choice ;;
        esac
    done
}

# =========================================================================
# 7.4.1 应用安装
# =========================================================================
install_app_menu() {
    local app_choice
    while true; do
        menu_screen
        menu_title "应用安装" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${MAGENTA}${BOLD}1. 安装 Discord${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择操作（0-1）：${NC}"
        read_key app_choice || break
        case "$app_choice" in
            0) break ;;
            1) install_discord_app ;;
            *) invalid_choice ;;
        esac
    done
}

install_discord_app() {
    local -A manifest=()
    local destination="/storage/emulated/0/Download/Discord.apk"
    echo -e "${CYAN}${BOLD}>> 正在获取 Discord 下载链接…${NC}"
    if ! read_remote_manifest || [ -z "${manifest[DISCORD_DOWNLOAD]:-}" ]; then
        echo -e "${RED}${BOLD}>> 无法获取有效的 Discord 下载链接，请稍后重试。${NC}"
        press_any_key; return 1
    fi
    if ! check_storage_permission || ! mkdir -p -- "${destination%/*}"; then
        echo -e "${RED}${BOLD}>> 下载目录不可用，请检查存储权限后重试。${NC}"
        press_any_key; return 1
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
        if ! validate_resource "$destination" apk; then
            echo -e "${YELLOW}${BOLD}>> 下载目录已有其他 Discord.apk，已保留。请先移动或重命名后再试。${NC}"
            press_any_key; return 1
        fi
        echo -e "${GREEN}${BOLD}>> 已校验现有安装包，跳过下载。${NC}"
    else
        echo -e "${CYAN}${BOLD}>> 正在下载 Discord 并校验 SHA-256…${NC}"
        if ! download_validated "${manifest[DISCORD_DOWNLOAD]}" "$destination" apk "" 900 progress; then
            echo -e "${RED}${BOLD}>> 下载或校验失败，请检查网络、可用空间和发布资源。${NC}"
            press_any_key; return 1
        fi
    fi
    printf '%b>> 安装包位置%b\n%s\n' "$GREEN$BOLD" "$NC" "$destination"
    if command -v termux-open >/dev/null 2>&1 &&
       termux-open --content-type application/vnd.android.package-archive "$destination"; then
        echo -e "${GREEN}${BOLD}>> 已请求系统打开安装包。如未弹出安装界面，请在文件管理器中打开。${NC}"
    elif start_android_activity -a android.intent.action.VIEW -d "file://$destination" -t application/vnd.android.package-archive; then
        echo -e "${GREEN}${BOLD}>> 已请求系统打开安装包。${NC}"
    else
        echo -e "${YELLOW}${BOLD}>> 无法打开安装界面，请使用文件管理器手动安装。${NC}"
    fi
    press_any_key
}

# =========================================================================
# 7.4.2 酒馆社群
# =========================================================================
community_links_menu() {
    local -A manifest=()
    local link_choice
    if ! read_remote_manifest; then
        echo -e "${RED}${BOLD}>> 无法获取社群链接，请检查网络或稍后重试。${NC}"
        press_any_key; return 1
    fi
    while true; do
        menu_screen
        menu_title "酒馆社群" 8
        echo -e "${YELLOW}${BOLD}0. 返回上级菜单${NC}"
        echo -e "${GREEN}${BOLD}1. 酒馆频道${NC}"
        echo -e "${BLUE}${BOLD}2. 类脑频道${NC}"
        echo -e "${MAGENTA}${BOLD}3. 旅程频道${NC}"
        echo -e "${CYAN}${BOLD}4. 棱镜频道${NC}"
        menu_rule
        echo -ne "${CYAN}${BOLD}请选择频道（0-4），输入后回车：${NC}"
        IFS= read -r link_choice || break
        case "$link_choice" in
            0) break ;;
            1) open_link_menu "酒馆频道" "${manifest[JIUGUAN_LINK]:-}" ;;
            2) open_link_menu "类脑频道" "${manifest[LEINAO_LINK]:-}" ;;
            3) open_link_menu "旅程频道" "${manifest[LVCHENG_LINK]:-}" ;;
            4) open_link_menu "棱镜频道" "${manifest[PRISM_LINK]:-}" ;;
            *) invalid_choice ;;
        esac
    done
}

# 部分 Android 版本在没有匹配应用时仍以 0 退出，应同时检查 am 的错误输出。
start_android_activity() {
    local output
    command -v am >/dev/null 2>&1 || return 1
    output=$(am start "$@" 2>&1) || return 1
    [[ "$output" != *Error* && "$output" != *Exception* && "$output" != *"unable to resolve"* ]]
}

open_link_menu() {
    local name="$1"
    local url="$2"
    if [ -z "$url" ]; then
        echo -e "${YELLOW}${BOLD}>> $name 未配置链接，请稍后重试。${NC}"
        press_any_key; return
    fi
    printf '%b>> 即将打开 %s%b\n%s\n' "$CYAN$BOLD" "$name" "$NC" "$url"
    if start_android_activity -a android.intent.action.VIEW -d "$url"; then
        echo -e "${GREEN}${BOLD}>> 已请求系统打开链接。${NC}"
    else
        echo -e "${YELLOW}${BOLD}>> 无法打开浏览器，请手动访问上方链接。${NC}"
    fi
    press_any_key
}

# =========================================================================
# 主菜单循环
# =========================================================================
choice=""
while true; do
    menu_screen
    menu_title "SillyTavern Termux 菜单" 23
    echo -e "${RED}${BOLD}0. 退出脚本${NC}"
    echo -e "${GREEN}${BOLD}1. 启动酒馆${NC}"
    echo -e "${BLUE}${BOLD}2. 更新酒馆${NC}"
    echo -e "${YELLOW}${BOLD}3. 酒馆配置${NC}"
    echo -e "${MAGENTA}${BOLD}4. 酒馆插件${NC}"
    echo -e "${CYAN}${BOLD}5. 系统维护${NC}"
    echo -e "${BRIGHT_BLUE}${BOLD}6. 脚本管理${NC}"
    echo -e "${BRIGHT_MAGENTA}${BOLD}7. 关于脚本${NC}"
    menu_rule
    echo -ne "${CYAN}${BOLD}请选择操作（0-7）：${NC}"
    read_key choice || exit 0
    case "$choice" in
        0) echo -e "${RED}${BOLD}>> 脚本已退出，欢迎再次使用。${NC}"; exit 0 ;;
        1) start_tavern; printf '\n'; press_any_key ;;
        2) update_tavern ;;
        3) tavern_config_menu ;;
        4) plugin_menu ;;
        5) maintenance_menu ;;
        6) script_manage_menu ;;
        7) about_script_menu ;;
        *) invalid_choice ;;
    esac
done
