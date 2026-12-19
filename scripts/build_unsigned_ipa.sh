#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "错误：未找到 xcodebuild。请在装有 Xcode 的 macOS 上运行此脚本。" >&2
  exit 1
fi

DERIVED_DATA="${DERIVED_DATA:-$ROOT_DIR/build}"
DIST_DIR="$ROOT_DIR/dist"
IPA_NAME="Xinyu-unsigned.ipa"

echo "==> 清理旧构建并准备目录"
rm -rf "$DERIVED_DATA" "$DIST_DIR/Payload" "$DIST_DIR/$IPA_NAME"
mkdir -p "$DIST_DIR"

echo "==> 编译 Release（无签名，iphoneos）"
xcodebuild \
  -project Xinyu.xcodeproj \
  -scheme Xinyu \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  clean build

APP_PATH="$(find "$DERIVED_DATA/Build/Products/Release-iphoneos" -maxdepth 1 -name 'Xinyu.app' -type d | head -n 1)"
if [[ -z "$APP_PATH" || ! -d "$APP_PATH" ]]; then
  echo "错误：未找到编译产物 Xinyu.app。" >&2
  exit 1
fi

echo "==> 打包 unsigned IPA"
cd "$DIST_DIR"
rm -rf Payload
mkdir Payload
cp -R "$APP_PATH" Payload/
zip -qry "$IPA_NAME" Payload
rm -rf Payload

echo "完成：$DIST_DIR/$IPA_NAME"
echo "SHA-256: $(shasum -a 256 "$IPA_NAME" | awk '{print $1}')"