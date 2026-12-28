#!/bin/bash
# 切换候选框高度，不用密码。用法: height.sh 33
. "$(dirname "$0")/lib.sh"
[ -n "$1" ] || die "要写高度，比如 33 或 35"
grep -q 1.1.2-local "$ROOT/Squirrel.app/Contents/Info.plist" 2>/dev/null || die "还没装自改版，先运行 install.sh"
python3 "$HERE/set_height.py" "$CONF" "$1" || exit 1
[ -n "$DRY" ] && exit
"$ROOT/Squirrel.app/Contents/MacOS/Squirrel" --reload
want="$(grep -m1 padding_y: "$CONF" | tr -d ' ')"
for _ in $(seq 60); do sleep 0.5; [ "$(grep -m1 padding_y: "$BUILD" | tr -d ' ')" = "$want" ] && { echo "✓ 现在是 $1"; exit; }; done
echo "! 没等到生效，过几秒再打字看看"
