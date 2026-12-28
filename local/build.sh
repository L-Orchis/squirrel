#!/bin/bash
# 编译并打包到 trial/Squirrel.app（以已安装的鼠须管为底，只换主程序）
cd "$(dirname "$0")" || exit 1
. ./env.sh
compile -O -wmo ../sources/*.swift -o out/Squirrel 2>&1 | grep -E 'error:'; [ "${PIPESTATUS[0]}" = 0 ] || { echo "✗ 编译失败"; exit 1; }
rm -rf trial; mkdir trial; ditto "${A%/Contents}" trial/Squirrel.app; cp out/Squirrel trial/Squirrel.app/Contents/MacOS/Squirrel
P=trial/Squirrel.app/Contents/Info.plist
plutil -replace SUEnableAutomaticChecks -bool false $P; plutil -replace CFBundleShortVersionString -string "1.1.2-local" $P
codesign -f -s - --entitlements ../resources/Squirrel.entitlements trial/Squirrel.app 2>/dev/null
codesign --verify --deep --strict trial/Squirrel.app || { echo "✗ 签名失败"; exit 1; }
shasum -a 256 < trial/Squirrel.app/Contents/MacOS/Squirrel > trial/sha256
echo "✓ 已打包，运行 install.sh 安装"
