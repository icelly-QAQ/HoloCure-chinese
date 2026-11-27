#!/usr/bin/env bash
# HoloCure 简体中文补丁 一键安装脚本（Linux / Steam Deck）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH_DIR="$SCRIPT_DIR/patch"
GAME_DIR=""
FORCE=0

ORIG_EXE="8c9eb4c6042dfbe2e136fc9f96e3fcaddf9bdcf7cc6b59327ee9ac24fe315b36"
ORIG_DATA="0e40d7d70d835ff9786500c0d345da481fdac34aee6efd95142108ccc6d876c3"
PATCH_EXE="22f870ff3e9ee6507bfe227c32c9eaf870b3cac0b7360314489b8fd31558232e"
PATCH_DATA="f8860e9a629dbeb7ec154deedfe04590389f078428442834598c95c18a941fe0"

usage() {
    cat <<'EOF'
用法:
  ./install.sh                 自动查找 Steam 游戏目录并安装
  ./install.sh /path/to/HoloCure
  ./install.sh --game /path/to/HoloCure
  ./install.sh --force         即使版本校验不一致也继续安装
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --game|-g)
            GAME_DIR="${2:-}"
            [[ -n "$GAME_DIR" ]] || { usage; exit 1; }
            shift 2
            ;;
        --force|-f)
            FORCE=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            GAME_DIR="$1"
            shift
            ;;
    esac
done

find_game_dir() {
    local candidates=()
    local f

    candidates+=(
        "/mnt/steam/SteamLibrary/steamapps/common/HoloCure"
        "$HOME/.steam/steam/steamapps/common/HoloCure"
        "$HOME/.local/share/Steam/steamapps/common/HoloCure"
        "/mnt/steam/SteamLibrary/steamapps/common/HoloCure - Save the Fans!"
    )

    for f in \
        "$HOME/.steam/steam/steamapps/libraryfolders.vdf" \
        "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"; do
        [[ -f "$f" ]] || continue
        while IFS= read -r lib; do
            [[ -n "$lib" ]] && candidates+=("$lib/steamapps/common/HoloCure")
        done < <(sed -nE 's/.*"path"[[:space:]]*"([^"]+)".*/\1/p' "$f")
    done

    for f in "${candidates[@]}"; do
        if [[ -f "$f/HoloCure.exe" && -f "$f/data.win" ]]; then
            printf '%s\n' "$f"
            return 0
        fi
    done
    return 1
}

if [[ -z "$GAME_DIR" ]]; then
    if ! GAME_DIR="$(find_game_dir)"; then
        echo "没有自动找到 HoloCure 游戏目录。"
        echo "请先确认游戏已安装，然后手动指定目录，例如："
        echo "  ./install.sh '/mnt/steam/SteamLibrary/steamapps/common/HoloCure'"
        exit 1
    fi
fi
GAME_DIR="${GAME_DIR%/}"

if [[ ! -f "$GAME_DIR/HoloCure.exe" || ! -f "$GAME_DIR/data.win" ]]; then
    echo "错误：$GAME_DIR 不像是 HoloCure 游戏目录（缺少 HoloCure.exe 或 data.win）。"
    exit 1
fi
if [[ ! -f "$PATCH_DIR/HoloCure.exe" || ! -f "$PATCH_DIR/data.win" ]]; then
    echo "错误：补丁文件不完整，缺少 patch/HoloCure.exe 或 patch/data.win。"
    exit 1
fi

hash_of() {
    sha256sum "$1" | awk '{print $1}'
}

CUR_EXE="$(hash_of "$GAME_DIR/HoloCure.exe")"
CUR_DATA="$(hash_of "$GAME_DIR/data.win")"
NEW_EXE="$(hash_of "$PATCH_DIR/HoloCure.exe")"
NEW_DATA="$(hash_of "$PATCH_DIR/data.win")"

if [[ "$CUR_EXE" == "$NEW_EXE" && "$CUR_DATA" == "$NEW_DATA" ]]; then
    echo "检测到简体中文补丁已经安装，无需重复安装。"
    echo "如果游戏内语言不是中文，请进入 Settings → Language 选择“中文”。"
    exit 0
fi

if [[ "$CUR_EXE" != "$ORIG_EXE" || "$CUR_DATA" != "$ORIG_DATA" ]]; then
    echo "警告：当前游戏文件与已知的 0.7.1746645739 原版不一致。"
    echo "      游戏可能已经更新，补丁不保证兼容。"
    if [[ "$FORCE" -ne 1 ]]; then
        read -r -p "仍要继续安装吗？[y/N] " ans
        case "$ans" in
            y|Y|yes|YES) ;;
            *) echo "已取消。"; exit 1 ;;
        esac
    fi
fi

TS="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="$GAME_DIR/HoloCure_简中补丁_备份_$TS"
mkdir -p "$BACKUP_DIR"
cp -p "$GAME_DIR/HoloCure.exe" "$BACKUP_DIR/HoloCure.exe"
cp -p "$GAME_DIR/data.win" "$BACKUP_DIR/data.win"

echo "正在安装简体中文补丁..."
cp -f "$PATCH_DIR/HoloCure.exe" "$GAME_DIR/HoloCure.exe"
cp -f "$PATCH_DIR/data.win" "$GAME_DIR/data.win"
chmod +x "$GAME_DIR/HoloCure.exe" 2>/dev/null || true

# 尽量自动切换语言（游戏内部把中文放在 jp 槽位）。
SETTINGS="$GAME_DIR/settings.json"
if [[ -f "$SETTINGS" ]]; then
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$SETTINGS" <<'PY'
import json, sys
p = sys.argv[1]
try:
    with open(p, 'r', encoding='utf-8') as f:
        d = json.load(f)
    d['CurrentLanguage'] = 'jp'
    with open(p, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, separators=(',', ':'))
except Exception:
    pass
PY
    else
        sed -i -E 's/"CurrentLanguage"[[:space:]]*:[[:space:]]*"[^"]*"/"CurrentLanguage":"jp"/' "$SETTINGS" || true
    fi
fi

echo
echo "安装完成！"
echo "游戏目录：$GAME_DIR"
echo "备份目录：$BACKUP_DIR"
echo
echo "启动游戏后，如果界面不是中文："
echo "  进入 Settings → Language，选择“中文”。"
echo
echo "还原原版："
echo "  ./uninstall.sh '$GAME_DIR'"
echo "或者在 Steam 中右键游戏 → 属性 → 已安装文件 → 验证游戏文件完整性。"
