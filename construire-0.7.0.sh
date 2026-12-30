#!/bin/bash
# DualB 0.7.0 : logo DB + dragon, fond noir et bleu, aperçus. Docker n'est pas utilisé.
# N'installe rien sur le disque et ne demande pas sudo.
set -euo pipefail
cd "$(dirname "$0")"
D="$PWD"; V=0.7.0; L="$D/Livraison-$V"; S="$D/Sortie-$V"; R="$D/Recovery-DualB-$V"; J="$D/construction-$V.log"; T="$D/tests-$V.log"
AURORA="$D/aurora-scripts"; [[ -d $AURORA ]] || AURORA="$HOME/Aurora-Dev/aurora-kali-beta3/macOS/scripts"
stop() { echo; echo "ARRÊT : $*" >&2; exit 1; }
W=$(mktemp -d); trap 'c=$?; rm -rf "$W"; [[ $c == 0 ]] || echo "Échec (code $c). Journaux : $J et $T" >&2' EXIT
[[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] || stop "à lancer dans le Terminal de macOS"
command -v 7zz >/dev/null || stop "7zz est introuvable"
libre=$(( $(df -k "$D" | awk 'NR==2{print $4}') / 1048576 ))
(( libre >= 20 )) || stop "il faut au moins 20 Go libres (actuellement $libre Go)"
OSSL=""
for o in openssl /opt/homebrew/opt/openssl@3/bin/openssl "$HOME/.homebrew/opt/openssl@3/bin/openssl"; do
  if command -v "$o" >/dev/null && "$o" version | grep -q '^OpenSSL [3-9]'; then OSSL=$(command -v "$o"); break; fi
done
[[ -n $OSSL ]] || stop "OpenSSL 3 est introuvable"
export PATH="$(dirname "$OSSL"):$PATH"
[[ ! -e $S ]] || stop "$S existe déjà. Renomme ce dossier avant de relancer."
: > "$J"

echo "1/4  Assistant de fin d'installation (logo DB + dragon)"
if [[ ! -f $R/termine ]]; then
  [[ ! -e $R ]] || mv "$R" "$R-incomplet-$(date +%s)"
  bash Installateur/Recovery/build-recovery.sh "$R" >> "$J" 2>&1 || { tail -25 "$J"; stop "assistant : construction ou tests en échec"; }
  touch "$R/termine"
fi

echo "2/4  Signature des trois catalogues (macOS peut demander ton accord pour la clé)"
cp "$AURORA/catalog-signing.swift" "$W/main.swift"; xcrun swiftc -o "$W/signer" "$W/main.swift"
SERVICE=""
for s in keiibin-kali-beta2-signing keiibin-kali-beta3-signing keiibin-kali-private-signing; do
  if "$W/signer" public-key-keychain "$s" "$W/pub" >/dev/null 2>&1 && cmp -s "$W/pub" Installateur/Release/trust-root.ed25519.pub; then SERVICE=$s; break; fi
done
[[ -n $SERVICE ]] || stop "aucune clé du trousseau ne correspond à la racine de confiance. Rien n'a été signé."
for b in minimal xfce gnome; do
  P="$L/Profiles/kali-$b"; rm -f "$P/catalog.json.sig"
  "$W/signer" sign-keychain "$SERVICE" "$P/catalog.json" "$P/catalog.json.sig"
  "$W/signer" verify "$P/trust-root.ed25519.pub" "$P/catalog.json" "$P/catalog.json.sig"
done

echo "3/4  Tests ciblés"
(cd Installateur; export CLANG_MODULE_CACHE_PATH="$PWD/modules"
 AURORA_KALI_RELEASE=1 xcrun swift test --filter 'KaliReleaseTests|KaliNativeRegistryTests') > "$T" 2>&1 || { grep -E 'error:|failed' "$T" | head -20; stop "tests en échec"; }
for t in testSealedDeliveryMatchesItsCatalog testBrandAndPreviewImagesAreBundled; do grep -q "$t.*passed" "$T" || stop "test absent : $t"; done

echo "4/4  Construction de DualB $V"
bash Installateur/build-offline.sh "$L" "$S" >> "$J" 2>&1 || { tail -25 "$J"; stop "construction en échec"; }
codesign --verify --deep --strict "$S/DualB-Installer.app"
(cd "$S" && shasum -a 256 DualB-Installer-local.pkg | tee SHA256SUMS)
X="$D/Livrable-$V"; cp -c "$S/DualB-Installer-local.pkg" "$X/DualB-$V-test.pkg"
(cd "$X" && shasum -a 256 README.txt LISEZ-MOI.txt CREDITS.md "DualB-$V-test.pkg" > SHA256SUMS)
echo "TERMINÉ. Paquet : $X/DualB-$V-test.pkg"
