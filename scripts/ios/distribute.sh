#!/bin/bash
set -euo pipefail
# Remover a chave do ambiente antes de iniciar subprocessos.
private_material="${ASC_PRIVATE_KEY:?Falta ASC_PRIVATE_KEY}"
unset ASC_PRIVATE_KEY
source scripts/ios/common.sh
source scripts/ios/signing.sh
source scripts/ios/archive.sh
source scripts/ios/upload.sh

run_signed_xcode() {
  local stage="$1"
  shift
  # Nunca persistir a saída bruta nem imprimi-la em caso de falha do filtro.
  if xcodebuild "$@" 2>&1 | node scripts/ios/diagnostics.mjs; then
    return 0
  else
    local codes=("${PIPESTATUS[@]}")
    if [[ "${codes[1]}" != 0 ]]; then
      fail "Falha no filtro de diagnóstico de $stage. Saída bruta omitida."
    fi
    fail "Falha em $stage (xcodebuild ${codes[0]}). Confira o diagnóstico acima."
  fi
}

trap clear_signing EXIT
trap 'exit 1' INT TERM
echo 'Preparando assinatura automática'
prepare_signing
echo 'Gerando archive Release'
archive_release
echo 'Enviando ao App Store Connect'
upload_archive
