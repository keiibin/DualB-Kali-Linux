#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $# == 2 && $1 == /* && $2 == /* && ! -e $2 ]] || { echo "Usage: bash build-offline.sh /delivery /new-output" >&2; exit 64; }
export AURORA_DEVELOPER_BUILD=1 AURORA_OFFLINE_BUILD=1 AURORA_KALI_RELEASE=1
export AURORA_APP_VERSION=0.7.0 AURORA_APP_BUILD_NUMBER=700 AURORA_ENABLE_OMARCHY=0
export AURORA_FLAVOUR=aurora AURORA_APP_SIGNING_IDENTITY="${DUALB_IDENTITE:--}"
# Version publique : DUALB_IDENTITE et DUALB_EQUIPE viennent de publier-dualb.sh.
equipe=()
if [[ $AURORA_APP_SIGNING_IDENTITY != - ]]; then
  export AURORA_TEAM_ID="${DUALB_EQUIPE:?}"
  equipe=(--signing-team "$AURORA_TEAM_ID")
fi
export CLANG_MODULE_CACHE_PATH="$PWD/modules"
export AURORA_RECOVERY_TEMPLATE="$PWD/../Recovery-DualB-0.7.0/Aurora Installer.app"
unset AURORA_PRIVATE_PLAIN_TEST AURORA_PRIVATE_LIMINE_TEST AURORA_LOCAL_PAYLOAD_TEST_BUILD AURORA_PLAYGROUND
python3 scripts/prepare-dualb.py --sealed --profiles "$1/Profiles" --output "$2/Release" ${equipe[@]+"${equipe[@]}"}
python3 Packaging/bundle-offline-artifacts.py "$2/Release/catalog.json" "$1/offline-artifacts" "$2/Release/offline-artifacts"
python3 - "$2/Release" <<'PY'
from pathlib import Path
import json,sys,zipfile,tempfile,shutil,subprocess
release=Path(sys.argv[1])
profiles=sorted(p.name for p in (release/'Profiles').iterdir())
if 'kali-minimal' not in profiles:
    raise SystemExit("Missing kali-minimal")
for profile in profiles:
    model=next(m for m in json.loads((release/'Profiles'/profile/'catalog.json').read_text())['models'] if m['status']=='enabled')
    def asset(role):
        return release/'offline-artifacts'/model[role+'Artifact']['fileName']
    payload=asset('payload')
    systems=json.loads(asset('metadata').read_text())['os_list']
    if len(systems)!=1 or not zipfile.is_zipfile(payload):
        raise SystemExit("Expected one native installable ZIP: "+profile)
    target=systems[0]
    if (target.get('package')!=payload.name or target.get('layout_kind')!='kali-btrfs-v1'
        or target.get('installation_profile')!=profile or target.get('laboratory_only')
        or target.get('installable') is False or target.get('bootable') is False):
        raise SystemExit("Unexpected or laboratory-only Kali profile: "+profile)
    with zipfile.ZipFile(payload) as archive:
        names=archive.namelist()
        if any(Path(name).name=='image-lab.json' for name in names) or archive.testzip() is not None:
            raise SystemExit("Rejected laboratory or corrupt archive: "+profile)
        required={'boot.img','root.img','esp/EFI/BOOT/BOOTAA64.EFI','esp/m1n1/boot.bin','aurora-volume.icns'}
        if not required.issubset(names) or len(set(names))!=len(names):
            raise SystemExit("Incomplete or ambiguous native payload: "+profile)
        if not target.get('aurora_stage1',{}).get('qualified_machines',{}).get('j813ap') or target.get('aurora_install_ids',{}).get('kind')!='install-ids-v1':
            raise SystemExit("Missing J813 qualification or unique installation IDs: "+profile)
        with tempfile.TemporaryDirectory() as work:
            boot=Path(work)/'boot.img'
            with archive.open('boot.img') as source, boot.open('xb') as out:
                shutil.copyfileobj(source,out)
            subprocess.run([sys.executable,'scripts/verify_aurora27.py',str(boot)],check=True)
    print("Profil vérifié :", profile, flush=True)
PY
Packaging/build-app.sh "$2/Release" "$2"
if [[ $AURORA_APP_SIGNING_IDENTITY == - ]]; then
  Packaging/build-developer-pkg.sh "$2/DualB-Installer.app" "$2/DualB-Installer-local.pkg"
fi
