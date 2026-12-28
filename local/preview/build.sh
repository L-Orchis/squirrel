#!/bin/bash
# 编译预览程序，用真实的面板代码画图。用法见 main.swift；tool.swift 用来拼图和量像素
cd "$(dirname "$0")/.." || exit 1
. ./env.sh
T=out/psrc; rm -rf "$T"; mkdir -p "$T"; cp ../sources/*.swift "$T/"; sed 's/^@main$//' ../sources/Main.swift > "$T/SquirrelMain.swift"; rm "$T/Main.swift"; cp preview/main.swift "$T/main.swift"
compile -Onone -Xlinker -rpath -Xlinker "$A/Frameworks" "$T"/*.swift -o out/preview 2>&1 | grep 'error:'
swiftc -O preview/tool.swift -o out/tool 2>&1 | grep 'error:'; ls out/preview out/tool
