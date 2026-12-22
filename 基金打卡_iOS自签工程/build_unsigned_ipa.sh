#!/bin/bash
# 在 macOS（或 GitHub Actions 的 macOS runner）上编译未签名 IPA
# 不需要 Xcode 工程文件，直接用 swiftc 编译 arm64 可执行文件并手工组装 .app
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="Fund50App"
MIN_IOS="15.0"
BUILD="$ROOT/build"
APP="$BUILD/Payload/$APP_NAME.app"

rm -rf "$BUILD"
mkdir -p "$APP"

cp "$ROOT/App/index.html" "$APP/index.html"
cp "$ROOT/App/Info.plist" "$APP/Info.plist"
cp "$ROOT"/App/*.png "$APP/"

SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
echo "Building $APP_NAME for arm64-apple-ios$MIN_IOS ..."
xcrun --sdk iphoneos swiftc \
  -target "arm64-apple-ios${MIN_IOS}" \
  -sdk "$SDK" \
  -O \
  -framework UIKit -framework WebKit \
  "$ROOT/App/main.swift" \
  -o "$APP/$APP_NAME"
chmod +x "$APP/$APP_NAME"

cd "$BUILD"
rm -f "$ROOT/$APP_NAME-unsigned.ipa"
zip -qry "$ROOT/$APP_NAME-unsigned.ipa" Payload
echo "OK: $ROOT/$APP_NAME-unsigned.ipa"
ls -lh "$ROOT/$APP_NAME-unsigned.ipa"