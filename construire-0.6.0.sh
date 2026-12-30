#!/bin/bash
# DualB 0.6.0 : fabrique les images XFCE et GNOME dans Docker, signe les catalogues et construit l'application.
# N'installe rien sur le disque et ne demande pas sudo. Relançable : les étapes réussies sont conservées.
set -euo pipefail
cd "$(dirname "$0")"
D="$PWD"; B="$D/Bureaux"; L="$D/Livraison-0.6.0"; S="$D/Sortie-0.6.0"; J="$D/construction-0.6.0.log"
AURORA="$D/aurora-scripts"; [[ -d $AURORA ]] || AURORA="$HOME/Aurora-Dev/aurora-kali-beta3/macOS/scripts"
stop() { echo; echo "ARRÊT : $*" >&2; exit 1; }
trap 'code=$?; [[ $code == 0 ]] || echo "Échec (code $code). Journaux : $B/*.log et $J" >&2' EXIT
[[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] || stop "à lancer dans le Terminal de macOS"
command -v 7zz >/dev/null || stop "7zz est introuvable"
libre=$(( $(df -k "$D" | awk 'NR==2{print $4}') / 1048576 ))
(( libre >= 70 )) || stop "il faut au moins 70 Go libres sur le Mac (actuellement $libre Go)"
OSSL=""
for o in openssl /opt/homebrew/opt/openssl@3/bin/openssl "$HOME/.homebrew/opt/openssl@3/bin/openssl"; do
  if command -v "$o" >/dev/null && "$o" version | grep -q '^OpenSSL [3-9]'; then OSSL=$(command -v "$o"); break; fi
done
[[ -n $OSSL ]] || stop "OpenSSL 3 est introuvable"
export PATH="$(dirname "$OSSL"):/Applications/Docker.app/Contents/Resources/bin:$PATH"
[[ ! -e $S ]] || stop "$S existe déjà. Renomme ce dossier avant de relancer."

echo "1/5  Docker"
if ! docker info >/dev/null 2>&1; then
  open -a Docker; for _ in $(seq 1 60); do docker info >/dev/null 2>&1 && break; sleep 3; done
  docker info >/dev/null 2>&1 || stop "Docker Desktop ne démarre pas. Ouvre-le puis relance ce script."
fi
echo "5a97b01c9c2b4a922e9ffa2b1968402252c94fe12e7295cce7e3d1c150fb5ba8  $B/base-minimal.tar.gz" | shasum -a 256 -c -
docker image inspect dualb-base:27 >/dev/null 2>&1 || docker import --platform linux/arm64 "$B/base-minimal.tar.gz" dualb-base:27 >/dev/null

echo "2/5  Images des bureaux (longue étape, laisse le Mac branché et connecté)"
for b in xfce gnome; do
  if [[ -f $B/$b/termine ]]; then echo "     $b : déjà fabriqué"; continue; fi
  mkdir -p "$B/$b"
  R=$(uuidgen | tr 'A-Z' 'a-z'); O=$(uuidgen | tr 'A-Z' 'a-z'); E=$(openssl rand -hex 4 | tr 'a-z' 'A-Z'); E="${E:0:4}-${E:4:4}"
  echo "     $b : installation des paquets (journal : Bureaux/$b.log)"
  docker rm -f "dualb-$b" >/dev/null 2>&1 || true
  docker run --platform linux/arm64 --name "dualb-$b" -v "$B/outils:/outils:ro" dualb-base:27 \
    /bin/bash /outils/1-installer-bureau.sh "$b" "$R" "$O" "$E" > "$B/$b.log" 2>&1 || { tail -25 "$B/$b.log"; stop "$b : échec de l'installation des paquets"; }
  echo "     $b : fabrication des images"
  docker export "dualb-$b" | docker run --rm -i --platform linux/arm64 -v "$D:/projet" -v "$HOME/Aurora-Dev/aurora-kali-beta3/macOS:/aurora-macos:ro" -v "$B/outils:/outils:ro" dualb-base:27 \
    /bin/bash /outils/2-fabriquer-images.sh "$b" "$R" "$O" "$E" >> "$B/$b.log" 2>&1 || { tail -25 "$B/$b.log"; stop "$b : échec de la fabrication"; }
  docker rm -f "dualb-$b" >/dev/null
  touch "$B/$b/termine"; echo "     $b : terminé"
done

echo "3/5  Livraison et signature (macOS peut demander ton accord pour la clé)"
W=$(mktemp -d)
rm -rf "$L"

for b in minimal xfce gnome; do
  src="$B/$b/livraison"; [[ $b != minimal ]] || src="$D/Beta3-Finalisee/livraison"
  python3 -B Installateur/scripts/preparer-livraison.py "$src" "$D/Natif27/Lecture/efi.img" "$D/Beta3-Finalisee/outils" "$L" "kali-$b"
done
cp "$AURORA/catalog-signing.swift" "$W/main.swift"; xcrun swiftc -o "$W/signer" "$W/main.swift"
SERVICE=""
for s in keiibin-kali-beta2-signing keiibin-kali-beta3-signing keiibin-kali-private-signing; do
  if "$W/signer" public-key-keychain "$s" "$W/pub" >/dev/null 2>&1 && cmp -s "$W/pub" Installateur/Release/trust-root.ed25519.pub; then SERVICE=$s; break; fi
done
[[ -n $SERVICE ]] || stop "aucune clé du trousseau ne correspond à la racine de confiance. Rien n'a été signé."
for b in minimal xfce gnome; do
  P="$L/Profiles/kali-$b"
  "$W/signer" sign-keychain "$SERVICE" "$P/catalog.json" "$P/catalog.json.sig"
  "$W/signer" verify "$P/trust-root.ed25519.pub" "$P/catalog.json" "$P/catalog.json.sig"
done
rm -rf "$W"

echo "4/5  Tests ciblés"
cd Installateur; export CLANG_MODULE_CACHE_PATH="$PWD/modules"
AURORA_KALI_RELEASE=1 xcrun swift test --filter 'KaliReleaseTests|KaliNativeRegistryTests' > "$D/tests-0.6.0.log" 2>&1 || { grep -E 'error:|failed' "$D/tests-0.6.0.log" | head -20; stop "tests en échec (tests-0.6.0.log)"; }
grep -q "testSealedDeliveryMatchesItsCatalog.*passed" "$D/tests-0.6.0.log" || stop "test attendu absent"

echo "5/5  Construction de DualB 0.6.0"
bash build-offline.sh "$L" "$S" > "$J" 2>&1 || { tail -25 "$J"; stop "construction en échec"; }
codesign --verify --deep --strict "$S/DualB-Installer.app"
(cd "$S" && shasum -a 256 DualB-Installer-local.pkg | tee SHA256SUMS)
ls "$S/DualB-Installer.app/Contents/Resources/Release/Profiles"
echo "TERMINÉ. Paquet : $S/DualB-Installer-local.pkg"
