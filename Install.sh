#!/data/data/com.termux/files/usr/bin/bash
# =========================================================================
# SillyTavern-Termux 安装脚本（GitHub）
# =========================================================================

# ==== 彩色输出定义 ====
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
BOLD='\033[1m'
NC='\033[0m'

# ==== 版本号 ====
INSTALL_VERSION=2026122702
# 重装时复用符合最低版本要求的菜单。
MIN_MENU_VERSION=2026122702

# ==== 下载与文件校验（与菜单脚本保持一致）====
# 部署期间连续访问 GitHub 和下载重试的间隔（秒）。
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

# 安装与菜单共用同一个运行锁，避免重装与运行或恢复同时修改文件。
acquire_install_lock() {
    local lock="$HOME/.st_run.flock"
    if [ -L "$lock" ] || { [ -e "$lock" ] && [ ! -f "$lock" ]; }; then
        echo -e "${RED}${BOLD}>> 运行锁路径异常，已中止安装。${NC}"
        return 1
    fi
    if ! { exec {install_fd}>>"$lock"; } 2>/dev/null || ! flock -n "$install_fd"; then
        echo -e "${RED}${BOLD}>> 无法获取运行锁，请停止酒馆及其他安装或维护操作后重试。${NC}"
        return 1
    fi
}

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

file_is_unchanged() {
    local current
    [[ -f "$1" && ! -L "$1" ]] && current=$(sha256sum -- "$1") && [[ "$current" = "$2" ]]
}

# 先校验下载内容，只有确实需要替换时才保留一份旧文件。
install_resource() (
    local url="$1" target="$2" original="" backup="" stage
    shift 2
    if [ -e "$target" ] || [ -L "$target" ]; then
        [[ -f "$target" && ! -L "$target" ]] && original=$(sha256sum -- "$target") || return 1
    fi
    stage=$(mktemp -d "$target.install.XXXXXX") || return 1
    trap 'rm -rf -- "$stage"; if [ -n "$backup" ]; then rm -f -- "$backup"; fi' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    trap 'exit 129' HUP
    download_validated "$url" "$stage/resource" "$@" || return 1
    if [ -z "$original" ]; then
        mv -nT -- "$stage/resource" "$target" && [ ! -e "$stage/resource" ]
        return
    fi
    file_is_unchanged "$target" "$original" || return 1
    backup=$(mktemp "$target.bak.XXXXXX") || return 1
    cp -p -- "$target" "$backup" || return 1
    printf '%b>> 原文件已备份到 %s%b\n' "$YELLOW$BOLD" "$backup" "$NC"
    backup=""
    file_is_unchanged "$target" "$original" && mv -fT -- "$stage/resource" "$target"
)

publish_profile() {
    file_is_unchanged "$profile_tmp" "$staged_hash" || return 1
    if [ -n "$profile_hash" ]; then
        file_is_unchanged "$profile_file" "$profile_hash" && mv -fT -- "$profile_tmp" "$profile_file"
    else
        mv -nT -- "$profile_tmp" "$profile_file" && [ ! -e "$profile_tmp" ]
    fi
}

# 只清理由本次安装创建的临时路径，退出时由系统释放运行锁。
cleanup_install() {
    if [ -n "$clone_tmp" ]; then rm -rf -- "$clone_tmp"; fi
    if [ -n "$profile_stage" ]; then rm -rf -- "$profile_stage"; fi
}

# =========================================================================
# 步骤 1/8：环境检测
# =========================================================================
echo -e "${CYAN}${BOLD}SillyTavern-Termux 安装脚本 · $INSTALL_VERSION${NC}"
echo -e "\n${CYAN}${BOLD}==== 步骤 1/8：环境检测 ====${NC}"
if [ -z "$PREFIX" ] || [[ "$PREFIX" != "/data/data/com.termux/files/usr" ]]; then
    echo -e "${RED}${BOLD}>> 请在 Termux 中运行安装脚本。${NC}"
    exit 1
fi
if [[ "$HOME" != /* || "$HOME" = / || ! -d "$HOME" || ! -w "$HOME" ]] || ! command -v pkg >/dev/null 2>&1; then
    echo -e "${RED}${BOLD}>> 主目录不可写或缺少 pkg，请检查 Termux 环境。${NC}"
    exit 1
fi

install_fd=""
clone_tmp=""
profile_stage=""
trap cleanup_install EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
if command -v flock >/dev/null 2>&1; then
    acquire_install_lock || exit 1
fi
if [ -d "$HOME/SillyTavern" ] && running_pid=$(find_running_st_service); then
    echo -e "${RED}${BOLD}>> 酒馆正在运行（PID $running_pid），请停止后再安装。${NC}"
    exit 1
fi
if request_storage_access; then
    echo -e "${GREEN}${BOLD}>> 共享存储可用。${NC}"
else
    echo -e "${YELLOW}${BOLD}>> 共享存储暂不可用，安装将继续。导入或导出前请授权。${NC}"
fi

# =========================================================================
# 步骤 2/8：更新包管理器
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 2/8：更新软件包 ====${NC}"
configure_termux_mirror || exit 1
if ! pkg update; then
    echo -e "${RED}${BOLD}>> 软件包索引更新失败，请检查网络和软件源。${NC}"
    exit 1
fi
if ! pkg upgrade -y -o Dpkg::Options::="--force-confold"; then
    echo -e "${RED}${BOLD}>> 软件包升级失败，请检查网络和可用空间。${NC}"
    exit 1
fi

# =========================================================================
# 步骤 3/8：安装依赖
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 3/8：安装依赖 ====${NC}"
ensure_termux_dependencies || exit 1
if [ -z "$install_fd" ]; then
    acquire_install_lock || exit 1
fi
echo -e "${GREEN}${BOLD}>> Termux 依赖已就绪。${NC}"

# =========================================================================
# 步骤 4/8：下载并配置终端字体
# 字体：Maple Mono NF CN，作者：subframe7536
# 来源：https://github.com/subframe7536/maple-font
# 许可证：SIL Open Font License 1.1，原文见仓库 MapleMono-OFL.txt
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 4/8：下载并配置终端字体 ====${NC}"
FONT_DIR="$HOME/.termux"
FONT_PATH="$FONT_DIR/font.ttf"
if [ -L "$FONT_DIR" ] || [ -L "$FONT_PATH" ] || { [ -e "$FONT_PATH" ] && [ ! -f "$FONT_PATH" ]; }; then
    echo -e "${YELLOW}${BOLD}>> 字体路径是符号链接或特殊文件，保留原配置。${NC}"
elif ! mkdir -p -- "$FONT_DIR"; then
    echo -e "${YELLOW}${BOLD}>> 无法创建字体目录，跳过字体配置。${NC}"
elif validate_resource "$FONT_PATH" font; then
    echo -e "${GREEN}${BOLD}>> 已有可用字体，保留原配置。${NC}"
elif install_resource "https://github.com/print-yuhuan/SillyTavern-Termux/raw/refs/heads/main/MapleMono.ttf" "$FONT_PATH" font "" 300 progress; then
    if command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings; then
        echo -e "${GREEN}${BOLD}>> Maple Mono 已配置，已刷新 Termux 设置。${NC}"
    else
        echo -e "${YELLOW}${BOLD}>> Maple Mono 已保存，请重启 Termux 使字体生效。${NC}"
    fi
else
    echo -e "${YELLOW}${BOLD}>> 字体下载或校验失败，保留原配置并继续安装。${NC}"
fi

# =========================================================================
# 步骤 5/8：克隆或复用 SillyTavern
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 5/8：准备酒馆本体 ====${NC}"
tavern_dir="$HOME/SillyTavern"
if [ -e "$tavern_dir" ] || [ -L "$tavern_dir" ]; then
    if [[ -L "$tavern_dir" || -L "$tavern_dir/.git" || ! -e "$tavern_dir/.git" ]] \
       || ! git -C "$tavern_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo -e "${RED}${BOLD}>> 现有酒馆目录未通过 Git 仓库检查，已保留原文件。${NC}"
        echo -e "${YELLOW}${BOLD}>> 请先备份数据，检查目录、符号链接和安装来源。${NC}"
        exit 1
    fi
    if ! validate_tavern_installation "$tavern_dir"; then
        echo -e "${RED}${BOLD}>> SillyTavern 本体校验失败，请检查 server.js 和 package.json。${NC}"
        exit 1
    fi
    echo -e "${GREEN}${BOLD}>> 已验证现有酒馆，跳过克隆。${NC}"
else
    # 在同一文件系统中克隆和校验，避免中断后留下不完整的安装目录。
    clone_tmp=$(mktemp -d "$HOME/.st_clone.XXXXXX") || {
        echo -e "${RED}${BOLD}>> 无法创建临时目录，请检查主目录权限和可用空间。${NC}"
        exit 1
    }
    if ! github_request git clone --branch release https://github.com/SillyTavern/SillyTavern "$clone_tmp"; then
        echo -e "${RED}${BOLD}>> 仓库克隆失败，请检查网络和可用空间。${NC}"
        exit 1
    fi
    if [ ! -d "$clone_tmp/.git" ] || [ -L "$clone_tmp/.git" ] || ! validate_tavern_installation "$clone_tmp"; then
        echo -e "${RED}${BOLD}>> 新下载的酒馆本体校验失败，已中止安装。${NC}"
        exit 1
    fi
    # mv -n 在目标已经存在时也可能返回成功，须同时检查源路径。
    if ! mv -nT -- "$clone_tmp" "$tavern_dir" || [ -e "$clone_tmp" ]; then
        echo -e "${RED}${BOLD}>> 无法写入酒馆目录，请检查权限或是否已有同名文件。${NC}"
        exit 1
    fi
    clone_tmp=""
    echo -e "${GREEN}${BOLD}>> 已克隆并验证酒馆 release 分支。${NC}"
fi

# =========================================================================
# 步骤 6/8：安装管理菜单
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 6/8：安装管理菜单 ====${NC}"
MENU_PATH="$HOME/Menu.sh"
MENU_URL="https://raw.githubusercontent.com/print-yuhuan/SillyTavern-Termux/refs/heads/main/Menu.sh"

if [ -L "$MENU_PATH" ] || { [ -e "$MENU_PATH" ] && [ ! -f "$MENU_PATH" ]; }; then
    echo -e "${RED}${BOLD}>> Menu.sh 是符号链接或特殊文件，已中止安装。${NC}"
    exit 1
elif validate_resource "$MENU_PATH" menu; then
    echo -e "${GREEN}${BOLD}>> 已有兼容的 Menu.sh，跳过下载。${NC}"
elif [ -s "$MENU_PATH" ] && ! grep -q '^MENU_VERSION=' "$MENU_PATH" && bash -n "$MENU_PATH" 2>/dev/null; then
    echo -e "${RED}${BOLD}>> 无法确认现有 Menu.sh 属于本项目，请先备份并移走该文件。${NC}"
    exit 1
elif ! install_resource "$MENU_URL" "$MENU_PATH" menu; then
    echo -e "${RED}${BOLD}>> Menu.sh 下载、版本校验或替换失败，已中止安装。${NC}"
    exit 1
else
    echo -e "${GREEN}${BOLD}>> 已下载并验证 Menu.sh。${NC}"
fi
if [[ ! -f "$MENU_PATH" || -L "$MENU_PATH" ]] || ! menu_hash=$(sha256sum -- "$MENU_PATH"); then
    echo -e "${RED}${BOLD}>> 无法读取 Menu.sh，请检查文件和权限。${NC}"
    exit 1
fi

# =========================================================================
# 步骤 7/8：配置菜单自启动
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 7/8：配置菜单自启动 ====${NC}"
# 检查所有候选文件，避免用户后来创建 .bashrc 时重复添加自启动。
# shellcheck disable=SC2016
autostart='^[[:space:]]*bash[[:space:]]+(\$HOME/Menu\.sh|"\$HOME/Menu\.sh")([[:space:]]+(#.*)?)?$'
profile_file=""
autostart_found=0
for profile in "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do
    if [ -L "$profile" ] || { [ -e "$profile" ] && [ ! -f "$profile" ]; }; then
        echo -e "${RED}${BOLD}>> 启动配置是符号链接或特殊文件，未修改：$profile${NC}"
        exit 1
    fi
    [ -f "$profile" ] || continue
    [ -n "$profile_file" ] || profile_file="$profile"
    if grep -qE "$autostart" "$profile"; then
        autostart_found=1
        break
    elif [ "$?" -ne 1 ]; then
        echo -e "${RED}${BOLD}>> 无法读取启动配置文件：$profile${NC}"
        exit 1
    fi
done
if (( autostart_found )); then
    echo -e "${GREEN}${BOLD}>> 已配置菜单自启动，跳过写入。${NC}"
else
    [ -n "$profile_file" ] || profile_file="$HOME/.bashrc"
    profile_hash=""
    if ! profile_stage=$(mktemp -d "$profile_file.st.XXXXXX"); then
        echo -e "${RED}${BOLD}>> 无法创建或访问启动配置文件：$profile_file${NC}"
        exit 1
    fi
    # 先准备完整的新配置。依赖安装期间若原文件被编辑，保留用户的改动。
    profile_tmp="$profile_stage/profile"
    if [ -e "$profile_file" ]; then
        if [[ -L "$profile_file" || ! -f "$profile_file" || ! -w "$profile_file" ]] \
           || ! profile_hash=$(sha256sum -- "$profile_file") || ! cp -p -- "$profile_file" "$profile_tmp"; then
            echo -e "${RED}${BOLD}>> 无法复制启动配置文件：$profile_file${NC}"
            exit 1
        fi
    elif ! touch "$profile_tmp"; then
        echo -e "${RED}${BOLD}>> 无法创建或访问启动配置文件：$profile_file${NC}"
        exit 1
    fi
    if ! printf '\n# SillyTavern-Termux 菜单自启动\n%s\n' "bash \$HOME/Menu.sh" >> "$profile_tmp" \
       || ! staged_hash=$(sha256sum -- "$profile_tmp"); then
        echo -e "${RED}${BOLD}>> 写入菜单自启动失败，请检查权限和可用空间。${NC}"
        exit 1
    fi
    echo -e "${CYAN}${BOLD}>> 依赖安装成功后将启用菜单自启动。${NC}"
fi

# =========================================================================
# 步骤 8/8：安装 SillyTavern 依赖
# =========================================================================
echo -e "\n${CYAN}${BOLD}==== 步骤 8/8：安装 SillyTavern 依赖 ====${NC}"
if [ -L "$tavern_dir" ] || ! cd "$tavern_dir" || ! install_st_deps; then
    echo -e "${RED}${BOLD}>> 酒馆依赖安装失败，请检查上方日志、可用空间和网络。${NC}"
    exit 1
fi
if ! file_is_unchanged "$MENU_PATH" "$menu_hash"; then
    echo -e "${RED}${BOLD}>> 安装期间 Menu.sh 已变化，未启用自启动，请检查后重试。${NC}"
    exit 1
fi
if [ -n "$profile_stage" ]; then
    if ! publish_profile; then
        echo -e "${RED}${BOLD}>> 启动配置已变化或无法替换，原文件已保留。请检查后重新安装。${NC}"
        exit 1
    fi
    rmdir -- "$profile_stage" || exit 1
    profile_stage=""
    echo -e "${GREEN}${BOLD}>> 已配置菜单自启动。${NC}"
fi
exec {install_fd}>&-
echo -e "\n${GREEN}${BOLD}==== 安装完成！ ====${NC}"
echo -e "${CYAN}${BOLD}>> 按任意键进入主菜单…${NC}"
if ! IFS= read -r -n1 -s; then
    echo -e "${CYAN}${BOLD}>> 输入已结束。可运行 bash ~/Menu.sh 进入主菜单。${NC}"
    exit 0
fi
if ! file_is_unchanged "$MENU_PATH" "$menu_hash"; then
    echo -e "${RED}${BOLD}>> Menu.sh 已变化，已取消启动。请检查文件后手动启动。${NC}"
    exit 1
fi
exec bash "$MENU_PATH"
