#!/bin/bash
set -euo pipefail
# Remover a chave do ambiente antes de iniciar subprocessos.
private_material="${ASC_PRIVATE_KEY:?Falta ASC_PRIVATE_KEY}"
unset ASC_PRIVATE_KEY
source scripts/ios/common.sh
source scripts/ios/signing.sh
source scripts/ios/archive.sh
source scripts/ios/upload.sh
trap clear_signing EXIT
trap 'exit 1' INT TERM
echo 'Preparando assinatura automática'
prepare_signing
echo 'Gerando archive Release'
archive_release
echo 'Enviando ao App Store Connect'
upload_archive
