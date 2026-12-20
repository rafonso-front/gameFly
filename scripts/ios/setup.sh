#!/bin/bash
source scripts/ios/common.sh
[[ -d "$DEVELOPER_DIR" ]] || fail "Versão do Xcode indisponível na imagem macOS."
xcodebuild -version
xcrun --sdk "$sdk" --show-sdk-version || fail "SDK $sdk indisponível."
mkdir -p "$out" "$work/project"
node scripts/ios/dependencies.mjs
prefix="$RUNNER_TEMP/vantaris-download/Godot_v$godot-stable"
ditto -x -k "${prefix}_macos.universal.zip" "$work"
templates="$HOME/Library/Application Support/Godot/export_templates/$godot.stable"
mkdir -p "$templates"
unzip -jo "${prefix}_export_templates.tpz" templates/ios.zip -d "$templates"
"$tool" --version | grep -F "$godot.stable" || fail "Versão do editor incompatível."
