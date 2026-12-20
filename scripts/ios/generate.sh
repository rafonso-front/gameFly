#!/bin/bash
source scripts/ios/common.sh
build=1
if [[ "$1" == enviar-testflight ]]; then
  # Janela UTC de dez segundos. O job exclusivo mantém a janela reservada.
  slot=$(( ($(date -u +%s) - 1767225600) / 10 ))
  ((slot >= 0 && slot < 99990000)) || fail "Revisar a época da numeração iOS."
  build="$((1+slot/10000)).$((slot/100%100)).$((slot%100))"
  sleep 10
fi
echo "$build" > "$work/build"
project="$work/project"
cp -R project.godot assets config scenes src "$project/"
# A equipe real só é injetada na assinatura. A exportação exige um valor.
# O archive automático usa Apple Development mesmo em Release.
# A identidade de distribuição é escolhida pelo Xcode em -exportArchive.
cat > "$project/export_presets.cfg" <<EOF
[preset.0]
name="iOS"
platform="iOS"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter=""
export_path=""
script_export_mode=2
[preset.0.options]
application/app_store_team_id="0000000000"
application/bundle_identifier="$bundle"
application/code_sign_identity_release="Apple Development"
application/export_project_only=true
application/short_version="$version"
application/version="$build"
application/min_ios_version="$(conf minimum)"
application/targeted_device_family=0
architectures/arm64=true
EOF
# No macOS, o Godot 4.6 rejeita o preset iOS sem explicar a falta de ETC2/ASTC.
grep -Eq '^[[:space:]]*textures/vram_compression/import_etc2_astc[[:space:]]*=[[:space:]]*true[[:space:]]*$' "$project/project.godot" ||
  fail "Habilite textures/vram_compression/import_etc2_astc=true em [rendering] no project.godot antes de importar."
if ! "$tool" --headless --path "$project" --import 2>&1 | tee "$work/import.log"; then
  fail "O Godot falhou ao importar os recursos. Confira o primeiro erro acima."
fi
if grep -Eq 'SCRIPT ERROR:|Parse Error:|^ERROR:' "$work/import.log"; then
  fail "O Godot relatou erros durante a importação. Exportação interrompida."
fi
if ! "$tool" --headless --path "$project" --export-release iOS "$out/$target.ipa" 2>&1 | tee "$work/export.log"; then
  fail "O Godot falhou ao exportar o projeto Xcode. Confira as mensagens do preset iOS acima."
fi
if grep -Eq 'SCRIPT ERROR:|Parse Error:|^ERROR:' "$work/export.log"; then
  fail "O Godot relatou erros durante a exportação para iOS."
fi
[[ -d "$out/$target.xcodeproj" ]] || fail "Projeto Xcode não gerado."
plist=$(find "$out/$target" -maxdepth 1 -type f -name '*Info.plist' -print)
[[ -f "$plist" ]] || fail "Info.plist não encontrado. Verifique o template iOS."
# Omitir a declaração até a revisão de criptografia do binário exportado.
if plutil -extract ITSAppUsesNonExemptEncryption raw "$plist" >/dev/null 2>&1; then
  plutil -remove ITSAppUsesNonExemptEncryption "$plist"
fi
plutil -lint "$plist"
echo "Projeto Xcode gerado para $bundle · $version ($build)"
