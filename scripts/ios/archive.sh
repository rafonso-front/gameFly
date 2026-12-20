archive_release() {
  xcodebuild "${args[@]}" "${auth[@]}" -archivePath "$archive" \
    CODE_SIGN_STYLE=Automatic DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
    CURRENT_PROJECT_VERSION="$(cat "$work/build")" -quiet archive \
    > "$work/archive.log" 2>&1 || fail "Falha no archive assinado. Confira privilégios de certificados, perfis, equipe e a operação compilar."
  local app="$archive/Products/Applications/$target.app"
  verify_app "$app"
  codesign --verify --strict "$app" || fail "Assinatura do arquivo inválida."
}
