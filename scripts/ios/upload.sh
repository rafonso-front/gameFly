upload_archive() {
  local options="$work/ExportOptions.plist"
  plutil -create xml1 "$options"
  plutil -insert method -string app-store-connect "$options"
  plutil -insert destination -string upload "$options"
  plutil -insert teamID -string "$APPLE_TEAM_ID" "$options"
  plutil -insert signingStyle -string automatic "$options"
  plutil -insert manageAppVersionAndBuildNumber -bool NO "$options"
  xcodebuild -exportArchive -archivePath "$archive" -exportPath "$work/export" \
    -exportOptionsPlist "$options" "${auth[@]}" > "$work/export-signed.log" 2>&1 || \
    fail "Exportação ou upload recusado. Confira contratos, permissões de distribuição, versão, ícone e cadastro do app."
  echo "Upload concluído para $target $version ($(cat "$work/build")). Confira o processamento no TestFlight."
}
