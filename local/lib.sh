# 安装和还原共用
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${ROOT:-/Library/Input Methods}"; CONF="${CONF:-$HOME/Library/Rime/squirrel.custom.yaml}"; BUILD="$(dirname "$CONF")/build/squirrel.yaml"
SUDO="${SUDO-sudo}"; HOLD="${HOLD:-/Library/squirrel-swap}"
die() { echo "✗ $*"; exit 1; }
swap_in() {  # $1 = 要装上的 Squirrel.app，$2 = 主程序校验值文件
  codesign --verify --deep --strict "$1" || die "新程序不完整，没有做任何改动"
  [ "$(shasum -a 256 < "$1/Contents/MacOS/Squirrel")" = "$(cat "$2")" ] || die "程序文件不对，没有做任何改动"
  $SUDO mkdir -p "$HOLD" || die "没有拿到权限，没有做任何改动"
  [ -e "$HOLD/old.app" ] && die "$HOLD/old.app 已存在，上次可能中断了，先找 Claude 看一下"
  $SUDO rm -rf "$HOLD/new.app"; $SUDO ditto "$1" "$HOLD/new.app" || die "复制失败，没有做任何改动"
  [ -n "$SUDO" ] && $SUDO chown -R root:wheel "$HOLD/new.app"
  $SUDO mv "$ROOT/Squirrel.app" "$HOLD/old.app" || die "移走旧版失败，没有做任何改动"
  if ! $SUDO mv "$HOLD/new.app" "$ROOT/Squirrel.app"; then $SUDO mv "$HOLD/old.app" "$ROOT/Squirrel.app"; die "替换失败，已放回原来的版本"; fi
  if ! "$ROOT/Squirrel.app/Contents/MacOS/Squirrel" --help >/dev/null 2>&1; then   # 换上后先试跑，不行就换回
    $SUDO mv "$ROOT/Squirrel.app" "$HOLD/new.app" && $SUDO mv "$HOLD/old.app" "$ROOT/Squirrel.app" && $SUDO rm -rf "$HOLD"
    die "新程序跑不起来，已自动换回原来的版本"
  fi
  $SUDO rm -rf "$HOLD"
}
restart() {
  [ -n "$DRY" ] && return
  local s="$ROOT/Squirrel.app/Contents/MacOS/Squirrel"
  killall Squirrel 2>/dev/null; sleep 2.5   # 两次启动间隔太短，鼠须管会误报“异常启动”
  "$s" --register-input-source >/dev/null; "$s" --enable-input-source >/dev/null; "$s" --select-input-source >/dev/null
  for _ in $(seq 20); do pgrep -f "$s" >/dev/null && { echo "✓ 输入法已启动"; return; }; sleep 0.5; done
  open "$ROOT/Squirrel.app"; sleep 2
  pgrep -f "$s" >/dev/null && echo "✓ 输入法已启动" || echo "! 还没启动：点菜单栏的输入法图标，切到别的再切回鼠须管"
}
