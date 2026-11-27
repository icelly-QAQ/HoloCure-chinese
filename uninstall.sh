#!/usr/bin/env bash
# HoloCure 简体中文补丁 还原脚本（Linux / Steam Deck）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="${1:-}"

usage() {
    cat <<'EOF'
用法:
  ./uninstall.sh /path/to/HoloCure
  不指定目录时会尝试自动查找 Steam 游戏目录，并还原最近一次备份。
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

find_game_dir() {
    local candidates=()
    local f
    candidates+=(
        "/mnt/steam/SteamLibrary/steamapps/common/HoloCure"
        "$HOME/.steam/steam/steamapps/common/HoloCure"
        "$HOME/.local/share/Steam/steamapps/common/HoloCure"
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
        if [[ -d "$f" ]]; then
            printf '%s\n' "$f"
            return 0
        fi
    done
    return 1
}

if [[ -z "$GAME_DIR" ]]; then
    if ! GAME_DIR="$(find_game_dir)"; then
        echo "没有自动找到 HoloCure 游戏目录，请手动指定："
        echo "  ./uninstall.sh '/mnt/steam/SteamLibrary/steamapps/common/HoloCure'"
        exit 1
    fi
fi
GAME_DIR="${GAME_DIR%/}"

BACKUP_DIR=""
if [[ -d "$GAME_DIR" ]]; then
    BACKUP_DIR="$(find "$GAME_DIR" -maxdepth 1 -type d -name 'HoloCure_简中补丁_备份_*' -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -1 | cut -d' ' -f2- || true)"
fi

if [[ -z "$BACKUP_DIR" || ! -f "$BACKUP_DIR/HoloCure.exe" || ! -f "$BACKUP_DIR/data.win" ]]; then
    echo "没有找到可用的备份目录。"
    echo "推荐使用 Steam 的“验证游戏文件完整性”来还原："
    echo "  Steam 库 → 右键 HoloCure → 属性 → 已安装文件 → 验证游戏文件完整性"
    exit 1
fi

echo "正在从备份还原：$BACKUP_DIR"
cp -p "$BACKUP_DIR/HoloCure.exe" "$GAME_DIR/HoloCure.exe"
cp -p "$BACKUP_DIR/data.win" "$GAME_DIR/data.win"
chmod +x "$GAME_DIR/HoloCure.exe" 2>/dev/null || true

echo "还原完成。"
