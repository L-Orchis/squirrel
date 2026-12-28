#!/bin/bash
# 装上自改版（替换系统里的鼠须管，要开机密码），候选框高度默认 33
. "$(dirname "$0")/lib.sh"
[ -f "$HERE/trial/sha256" ] || die "还没有编译好的程序，先运行 build.sh"
"$HERE/backup.sh" || exit 1
unzip -tq "$HERE/backup/Squirrel-official-1.1.2.zip" >/dev/null || die "官方版备份有问题，没有做任何改动"
grep -q 'padding_y' "$CONF" || cp "$CONF" "$HERE/backup/squirrel.custom.yaml.before-trial"
echo "要替换系统里的鼠须管，请输入开机密码（输入时不显示）："
swap_in "$HERE/trial/Squirrel.app" "$HERE/trial/sha256"
python3 "$HERE/set_height.py" "$CONF" "${1:-33}" || echo "! 高度没写进去"
restart
echo "✓ 自改版已装好"
[ -n "$DRY" ] && exit
sleep 3; "$HERE/height.sh" "${1:-33}"   # 强制重新部署，并确认高度生效
