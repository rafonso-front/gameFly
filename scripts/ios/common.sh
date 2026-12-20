#!/bin/bash
set -euo pipefail
umask 077
: "${RUNNER_TEMP:?Execute em um runner do GitHub}"
fail() { echo "::error::$*" >&2; exit 1; }
conf() { node -p "require('./scripts/ios/config.json')['$1']"; }
target=$(conf target)
bundle=$(conf bundle)
godot=$(conf godot)
sdk=$(conf sdk)
work="$RUNNER_TEMP/vantaris-ios"
out="$work/xcode"
archive="$work/$target.xcarchive"
tool="$work/Godot.app/Contents/MacOS/Godot"
export DEVELOPER_DIR="/Applications/Xcode_$(conf xcode).app/Contents/Developer"
version=$(sed -n 's/^config\/version="\([^"]*\)"/\1/p' project.godot)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Versão comercial inválida."
args=(-project "$out/$target.xcodeproj" -scheme "$target" -configuration Release
      -sdk "$sdk" -destination generic/platform=iOS -derivedDataPath "$work/derived"
      TARGETED_DEVICE_FAMILY=1 ARCHS=arm64)
verify_app() {
  local app="$1" plist="$1/Info.plist"
  [[ -f "$plist" ]] || fail "Aplicativo ausente na saída do Xcode."
  [[ "$(plutil -extract CFBundleIdentifier raw "$plist")" == "$bundle" ]] || fail "Bundle ID divergente."
  [[ "$(plutil -extract CFBundleShortVersionString raw "$plist")" == "$version" ]] || fail "Versão comercial divergente."
  [[ "$(plutil -extract CFBundleVersion raw "$plist")" == "$(cat "$work/build")" ]] || fail "Número de build divergente."
  xcrun lipo "$app/$(plutil -extract CFBundleExecutable raw "$plist")" -verify_arch arm64 || fail "Binário arm64 ausente."
}
