#!/bin/bash
source scripts/ios/common.sh
xcodebuild "${args[@]}" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  CONFIGURATION_BUILD_DIR="$work/products" -quiet build
verify_app "$work/products/$target.app"
echo "Release iPhone arm64 verificada."
