# 编译环境：不需要 Xcode，只要命令行工具，并且已装好鼠须管（链接它自带的 librime 和 Sparkle）
A="/Library/Input Methods/Squirrel.app/Contents"
mkdir -p out/fw/Sparkle.framework
for f in Headers Modules; do ln -sfn "$PWD/headers/Sparkle.framework/$f" "out/fw/Sparkle.framework/$f"; done
ln -sfn "$A/Frameworks/Sparkle.framework/Sparkle" out/fw/Sparkle.framework/Sparkle
compile() {
  swiftc -swift-version 5 -enable-bare-slash-regex -module-name Squirrel -target arm64-apple-macosx13.0 -sdk "$(xcrun --show-sdk-path)" \
    -import-objc-header ../sources/Squirrel-Bridging-Header.h -Xcc -Iheaders -F out/fw -L "$A/Frameworks" -lrime.1 -framework Sparkle \
    -Xlinker -rpath -Xlinker @executable_path/../Frameworks "$@"
}
