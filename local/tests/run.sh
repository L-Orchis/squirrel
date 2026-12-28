#!/bin/bash
# 用法: tests/run.sh unit | e2e <词库副本目录>（要用副本，别用 ~/Library/Rime 本身），然后 tests/cases.sh 'haiyou{down}' …
cd "$(dirname "$0")/.." || exit 1
. ./env.sh
T="out/t_$1"; rm -rf "$T"; mkdir -p "$T"; cp ../sources/*.swift "$T/"
sed 's/^@main$//' ../sources/Main.swift > "$T/SquirrelMain.swift"; rm "$T/Main.swift"
if [ "$1" = unit ]; then
  cp tests/shim.swift "$T/"; for f in ../tests/*.swift; do sed -E 's/^import XCTest$/import AppKit/; s/^@testable import Squirrel$//' "$f" > "$T/$(basename "$f")"; done
  python3 - "$T" <<'P'
import re,glob,sys
o=["import AppKit","_ = NSApplication.shared"]; n=0
for f in sorted(glob.glob("../tests/*.swift")):
    s=open(f).read(); c=re.search(r"class (\w+)\s*:\s*XCTestCase",s).group(1)
    for m,t in re.findall(r"func (test\w+)\(\)\s*(throws)?",s): o.append(f"do {{ let c = {c}(); c.setUp(); {'try! ' if t else ''}c.{m}(); c.tearDown() }}"); n+=1
o.append(f'print("tests {n}, checks \\(checks), failures \\(failures)")'); open(sys.argv[1]+"/main.swift","w").write("\n".join(o))
P
else
  cp tests/e2e.swift "$T/main.swift"; python3 - "$T/SquirrelMain.swift" "$2" <<'P'
import sys,re
p,u=sys.argv[1:]; s=open(p).read(); i=s.index("  static let userDir = "); j=s.index("  static let appDir")
d=p.replace("SquirrelMain","SquirrelApplicationDelegate"); q=open(d).read(); k="static func showMessage(msgText: String?) {"; assert k in q; open(d,"w").write(q.replace(k,k+"\n    return;"))
d=p.replace("SquirrelMain","SquirrelInputController"); q=open(d).read(); k="super.init(server: server, delegate: delegate, client: client)"; assert k in q; q=q.replace(k,"super.init()")
q=re.sub(r"mark\(forStyle: [^\n]*?\)! as! \[NSAttributedString.Key: Any\]","[NSAttributedString.Key: Any]()",q); open(d,"w").write(q)
s=s[:i]+f'  static let userDir = URL(fileURLWithPath: "{u}", isDirectory: true)\n'+s[j:]; open(p,"w").write(s)
P
fi
compile ${OPT:--Onone} -Xlinker -rpath -Xlinker "$A/Frameworks" "$T"/*.swift -o "out/test_$1" 2>&1 | grep -E ' error' | grep -v -e requestAuth -e 'if let error' | head -20
if [ "$1" = unit ]; then out/test_unit; else   # 按键测试要有程序包外壳才能运行
  B=out/e2e.app/Contents; mkdir -p "$B/MacOS"; ln -sfn "$A/SharedSupport" "$B/SharedSupport"; ln -sfn "$A/Frameworks" "$B/Frameworks"; cp out/test_e2e "$B/MacOS/"
  plutil -convert xml1 -o "$B/Info.plist" "$A/Info.plist"; plutil -replace CFBundleIdentifier -string local.squirrel.e2etest "$B/Info.plist"; plutil -replace CFBundleExecutable -string test_e2e "$B/Info.plist"
fi
