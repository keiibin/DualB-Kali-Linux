#!/usr/bin/env python3
"""Prépare la livraison locale DualB à partir du paquet assemblé, SANS la signer.

La qualification Stage 1 J813/27.2 n'est inscrite que si les composants de démarrage
du paquet sont identiques, octet pour octet, à ceux de l'EFI qui démarre déjà ce Mac.
La qualification physique d'Aurora 27 reste « pending » dans la preuve.
usage: preparer-livraison.py ASSEMBLAGE EFI.img OUTILS SORTIE [PROFIL]"""
import datetime, hashlib, json, os, shutil, sys, zipfile
from pathlib import Path
RACINE = Path(__file__).resolve().parents[1]
src, efi, outils, out = map(Path, sys.argv[1:5])
profil = sys.argv[5] if len(sys.argv) > 5 else "kali-minimal"
if profil not in ("kali-minimal", "kali-xfce", "kali-gnome", "kali-kde"): raise SystemExit("profil inconnu")
sys.path.insert(0, str(outils)); from lecteur_fat32 import Fat
def sha(d): return hashlib.sha256(d).hexdigest()
def shaf(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        while c := f.read(1 << 20): h.update(c)
    return h.hexdigest()
revue = json.loads((src / "kali-review.json").read_text())
for n, a in revue["artifacts"].items():
    if (src / n).stat().st_size != a["bytes"] or shaf(src / n) != a["sha256"]: raise SystemExit("artefact modifié : " + n)
zipn = next(n for n in revue["artifacts"] if n.endswith(".zip"))
m = f"installer-data-{profil}.json"
meta = json.loads((src / m).read_text())
fat = Fat(efi); preuve = {}
with zipfile.ZipFile(src / zipn) as z:
    for membre, installe in (("esp/aurora/stage1.bin", "aurora/stage1.bin"), ("esp/aurora/stage1.macho", "aurora/stage1.macho"),
                             ("esp/m1n1/boot-ctxr-j813.bin", "m1n1/boot.bin"), ("esp/EFI/BOOT/BOOTAA64.EFI", "EFI/BOOT/BOOTAA64.EFI")):
        a, b = sha(z.read(membre)), sha(fat.lire(installe))
        if a != b: raise SystemExit("composant différent de celui qui démarre ce Mac : " + membre)
        preuve[membre] = a
t = meta["os_list"][0]
if t["aurora_stage1"]["qualified_machines"] or t["installation_profile"] != profil: raise SystemExit("métadonnées inattendues")
t["aurora_stage1"]["qualified_machines"] = {"j813ap": ["27.2"]}
prof, art = out / "Profiles" / profil, out / "offline-artifacts"
prof.mkdir(parents=True); art.mkdir(exist_ok=True)
(art / m).write_text(json.dumps({"os_list": [t]}, indent=2) + "\n")
try: os.link(src / zipn, art / zipn)
except OSError: shutil.copyfile(src / zipn, art / zipn)
ident = dict(l.split("=", 1) for l in (RACINE / "Packaging/identity.conf").read_text().splitlines() if l.startswith("INSTALLER_"))
ident = {k: v.strip('"') for k, v in ident.items()}
url = ident["INSTALLER_PUBLIC_BASE"] + "/" + ident["INSTALLER_STREAM_PATH"]
def artefact(n): return {"sourceURL": f"{url}/{n}", "fileName": n, "sizeBytes": (art / n).stat().st_size}
ref = json.loads((RACINE.parents[0] / "Beta3-Finalisee/reference-revisions.json").read_text())
maintenant = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
cat = {"schemaVersion": 5, "channel": "testing", "sequence": int(maintenant.timestamp()), "issuedAt": maintenant.strftime("%Y-%m-%dT%H:%M:%SZ"),
  "models": [{"deviceIdentifier": "apple,j813", "status": "enabled", "operation": "install", "installationProfile": profil, **ref,
    "evidenceRevision": "beta3-j813-installed-chain-27.2", "metadataDigest": "sha256:" + shaf(art / m), "payloadDigest": "sha256:" + shaf(art / zipn),
    "metadataArtifact": artefact(m), "payloadArtifact": artefact(zipn)}]}
(prof / "catalog.json").write_text(json.dumps(cat, indent=2) + "\n")
desc = json.loads((RACINE / "Release/release.json").read_text())
for canal, v in desc["channels"].items():
    v["catalog_url"] = f"{url}/Profiles/{profil}/channels/{'edge-alpha' if canal == 'edge' else canal}/catalog.signed.json"
(prof / "release.json").write_text(json.dumps(desc, indent=2) + "\n")
shutil.copyfile(RACINE / "Release/trust-root.ed25519.pub", prof / "trust-root.ed25519.pub")
(out / f"preuve-stage1-{profil}.json").write_text(json.dumps({"board": "j813ap", "firmware": "27.2",
  "method": "composants identiques à ceux de l'EFI installée qui démarre ce Mac", "payload": cat["models"][0]["payloadDigest"],
  "identical_members": preuve, "beta3_physical_qualification": "pending"}, indent=2, ensure_ascii=False) + "\n")
print("Livraison prête, NON SIGNÉE :", out)
