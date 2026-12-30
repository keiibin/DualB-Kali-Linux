#!/bin/bash
# DualB : construit la version publique, signée et notarisée par Apple, prête à télécharger (.dmg).
# Préparation, une seule fois :
#   1. Compte Apple Developer, puis Xcode > Réglages > Comptes > Gérer les certificats > « Developer ID Application ».
#   2. xcrun notarytool store-credentials dualb-notary
set -euo pipefail
cd "$(dirname "$0")"
D="$PWD"; V=0.7.0; S="$D/Public-$V"; J="$D/publication-$V.log"; N="${DUALB_NOTAIRE:-dualb-notary}"
stop() { echo; echo "ARRÊT : $*" >&2; exit 1; }
trap 'c=$?; [[ $c == 0 ]] || echo "Échec (code $c). Journal : $J" >&2' EXIT
[[ $(uname -s) == Darwin ]] || stop "à lancer dans le Terminal de macOS"
[[ ! -e $S ]] || stop "$S existe déjà. Renomme ce dossier avant de relancer."
(( $(df -k "$D" | awk 'NR==2{print $4}') / 1048576 >= 40 )) || stop "il faut 40 Go libres"

lignes=$(security find-identity -v -p codesigning | grep '"Developer ID Application:' || true)
[[ -n $lignes ]] || stop "aucun certificat « Developer ID Application » sur ce Mac (préparation, point 1)."
[[ $(wc -l <<<"$lignes") -eq 1 || -n ${DUALB_CERTIFICAT:-} ]] || { echo "$lignes"; stop "plusieurs certificats : relance avec DUALB_CERTIFICAT=<empreinte de 40 caractères>"; }
[[ -z ${DUALB_CERTIFICAT:-} ]] || lignes=$(grep -i "$DUALB_CERTIFICAT" <<<"$lignes") || stop "certificat introuvable"
export DUALB_IDENTITE=$(awk '{print $2}' <<<"$lignes")
export DUALB_EQUIPE=$(sed -n 's/.*(\([A-Z0-9]\{10\}\))".*/\1/p' <<<"$lignes")
[[ $DUALB_IDENTITE =~ ^[0-9A-Fa-f]{40}$ && $DUALB_EQUIPE =~ ^[A-Z0-9]{10}$ ]] || stop "certificat illisible"
xcrun notarytool history --keychain-profile "$N" >/dev/null 2>&1 || stop "accès à la notarisation absent (préparation, point 2)."
for o in openssl /opt/homebrew/opt/openssl@3/bin/openssl "$HOME/.homebrew/opt/openssl@3/bin/openssl"; do
  if command -v "$o" >/dev/null && "$o" version | grep -q '^OpenSSL [3-9]'; then export PATH="$(dirname "$(command -v "$o")"):$PATH"; break; fi
done
openssl version | grep -q '^OpenSSL [3-9]' || stop "OpenSSL 3 est introuvable"

echo "1/3  Construction et signature"
bash Installateur/build-offline.sh "$D/Livraison-$V" "$S" > "$J" 2>&1 || { tail -25 "$J"; stop "construction en échec"; }
A="$S/DualB-Installer.app"
echo "2/3  Notarisation de l'application (envoi d'environ 4 Go)"
AURORA_NOTARY_PROFILE="$N" bash Installateur/Packaging/notarize-app.sh "$A" >> "$J" 2>&1 || { tail -25 "$J"; stop "application refusée"; }
echo "3/3  Image disque"
mkdir "$S/contenu"
ditto "$A" "$S/contenu/DualB-Installer.app"
ln -s /Applications "$S/contenu/Applications"
cp "$D/Livrable-$V/README.txt" "$D/Livrable-$V/LISEZ-MOI.txt" "$D/Livrable-$V/CREDITS.md" "$S/contenu/"
G="$S/DualB-$V.dmg"
hdiutil create -quiet -fs HFS+ -format UDZO -volname DualB -srcfolder "$S/contenu" "$G"
codesign --sign "$DUALB_IDENTITE" --timestamp "$G"
xcrun notarytool submit "$G" --keychain-profile "$N" --wait >> "$J" 2>&1 || { tail -25 "$J"; stop "image disque refusée"; }
xcrun stapler staple "$G" >> "$J" 2>&1
spctl --assess --type open --context context:primary-signature "$G" || stop "macOS refuse l'image disque"
(cd "$S" && shasum -a 256 "DualB-$V.dmg" | tee SHA256SUMS)
echo "TERMINÉ. À publier : $G"
