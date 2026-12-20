# Carregado apenas no job de distribuição.
prepare_signing() {
  : "${ASC_KEY_ID:?Falta ASC_KEY_ID}" "${ASC_ISSUER_ID:?Falta ASC_ISSUER_ID}"
  : "${APPLE_TEAM_ID:?Falta APPLE_TEAM_ID}"
  [[ "$APPLE_TEAM_ID" =~ ^[A-Z0-9]{10}$ && "$ASC_KEY_ID" =~ ^[A-Z0-9]{10}$ ]] || fail "Confira os IDs de equipe e chave."
  [[ "$ASC_ISSUER_ID" =~ ^[A-Fa-f0-9-]{36}$ ]] || fail "Issuer ID inválido."
  key="$work/AuthKey_$ASC_KEY_ID.p8"
  printf '%s\n' "$private_material" > "$key"
  unset private_material
  openssl pkey -in "$key" -noout </dev/null >/dev/null 2>&1 || fail "Confira a chave .p8 integral."
  auth=(-allowProvisioningUpdates -authenticationKeyPath "$key"
        -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
  # Evitar que certificados gerados fiquem no chaveiro de login do runner.
  keychain="$work/signing.keychain-db"
  previous=$(security default-keychain -d user | tr -d '"\n' | sed 's/^ *//')
  local password
  password=$(openssl rand -hex 32)
  security create-keychain -p "$password" "$keychain"
  security set-keychain-settings -lut 3600 "$keychain"
  security unlock-keychain -p "$password" "$keychain"
  security default-keychain -d user -s "$keychain"
  touch "$work/before-signing"
}

clear_signing() {
  set +e
  [[ -z "${previous:-}" ]] || security default-keychain -d user -s "$previous"
  [[ -z "${keychain:-}" ]] || security delete-keychain "$keychain"
  if [[ -f "$work/before-signing" ]]; then
    for profiles in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" "$HOME/Library/MobileDevice/Provisioning Profiles"; do
      if [[ -d "$profiles" ]]; then
        find "$profiles" -type f -name '*.mobileprovision' -newer "$work/before-signing" -delete
      fi
    done
  fi
  bash scripts/ios/cleanup.sh
}
