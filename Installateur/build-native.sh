#!/bin/bash
set -eu
cd "$(dirname "$0")"
export AURORA_KALI_RELEASE=1 AURORA_APP_VERSION=0.4.0 AURORA_APP_BUILD_NUMBER=400
export AURORA_FLAVOUR=aurora AURORA_APP_SIGNING_IDENTITY=- AURORA_ENABLE_OMARCHY=0
export CLANG_MODULE_CACHE_PATH="$PWD/modules"
export AURORA_RECOVERY_TEMPLATE="$PWD/../Recovery-DualB/Aurora Installer.app"
Packaging/build-app.sh Release "$PWD/../"
