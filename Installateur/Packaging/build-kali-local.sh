#!/bin/bash
# Local Release app only. Does not register a helper or install Linux.
set -euo pipefail
cd "$(dirname "$0")/.."
source Packaging/identity.conf
out="${1:?Supply a new absolute output directory}"
[[ "$out" == /* && ! -e "$out" ]] || exit 64
unset AURORA_DEVELOPER_BUILD AURORA_LOCAL_PAYLOAD_TEST_BUILD AURORA_KALI_NATIVE_TEST \
  AURORA_KALI_BETA AURORA_PLAYGROUND AURORA_PRIVATE_PLAIN_TEST AURORA_PRIVATE_LIMINE_TEST \
  AURORA_OFFLINE_BUILD AURORA_RECOVERY_TEMPLATE
export AURORA_KALI_RELEASE=1 AURORA_APP_VERSION=0.3.0 AURORA_APP_BUILD_NUMBER=300
export AURORA_FLAVOUR=aurora AURORA_APP_SIGNING_IDENTITY=-
Packaging/build-app.sh Release "$out"
app="$out/$INSTALLER_APP_NAME.app"
pkg="$out/$INSTALLER_FILE_STEM-local.pkg"
codesign --verify --deep --strict "$app"
if plutil -extract AuroraDeveloperBuild raw "$app/Contents/Info.plist" >/dev/null 2>&1; then
  exit 1
fi
pkgbuild --component "$app" --install-location /Applications \
  --identifier "$INSTALLER_PKG_IDENTIFIER" --version "$AURORA_APP_VERSION" "$pkg"
cd "$out"
shasum -a 256 "$(basename "$pkg")" > SHA256SUMS
shasum -a 256 -c SHA256SUMS
