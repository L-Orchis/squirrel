#!/bin/bash
# 换回官方版 1.1.2（要开机密码）。配置不用改：官方版会忽略新选项，样子和以前一样
. "$(dirname "$0")/lib.sh"
[ -f "$HERE/backup/sha256" ] || die "没有备份，请到 https://github.com/rime/squirrel/releases 下载官方安装包重装"
T="$(mktemp -d)"; ditto -x -k "$HERE/backup/Squirrel-official-1.1.2.zip" "$T" || die "备份解不开，没有做任何改动"
echo "要换回官方版，请输入开机密码（输入时不显示）："
swap_in "$T/Squirrel.app" "$HERE/backup/sha256"; rm -rf "$T"; restart
echo "✓ 已换回官方版"
