archive_release() {
  run_signed_xcode "archive Release" "${args[@]}" "${auth[@]}" -archivePath "$archive" \
    CODE_SIGN_STYLE=Automatic DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
    CURRENT_PROJECT_VERSION="$(cat "$work/build")" -quiet archive
  local app="$archive/Products/Applications/$target.app"
  verify_app "$app"
  codesign --verify --strict "$app" || fail "Assinatura do arquivo inválida."
}
