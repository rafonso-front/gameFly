#!/bin/bash
set -eu
: "${RUNNER_TEMP:?}"
rm -rf -- "$RUNNER_TEMP/vantaris-ios"
