#!/bin/bash
# 备份官方版。官方版装好后会往自己包里加词库文件，签名随之失效，直接复制会被 macOS 当成“已损坏”，
# 所以先去掉这些文件，恢复成出厂状态再压缩
. "$(dirname "$0")/lib.sh"
Z="$HERE/backup/Squirrel-official-1.1.2.zip"; [ -f "$Z" ] && [ -f "$HERE/backup/sha256" ] && exit 0
S="$ROOT/Squirrel.app"; codesign -dv "$S" 2>&1 | grep -q TeamIdentifier=28HU5A7B46 || die "现在装的不是官方版，没法备份"
T="$(mktemp -d)"; ditto "$S" "$T/Squirrel.app"
codesign --verify --deep --strict -vvvv "$T/Squirrel.app" 2>&1 | sed -n 's/^file added: //p' | while read -r f; do
  case "$f" in */Squirrel.app/Contents/SharedSupport/*) rm "$f";; esac; done
find "$T/Squirrel.app/Contents/SharedSupport" -type d -empty -delete
codesign --verify --deep --strict "$T/Squirrel.app" || die "官方版恢复不到出厂状态，没有备份"
mkdir -p "$HERE/backup"; ditto -c -k --keepParent "$T/Squirrel.app" "$Z"
shasum -a 256 < "$T/Squirrel.app/Contents/MacOS/Squirrel" > "$HERE/backup/sha256"; rm -rf "$T"; echo "✓ 官方版已备份"
