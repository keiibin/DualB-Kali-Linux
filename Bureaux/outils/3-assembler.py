"""Produit image.json (même calcul de install_ids que finalize-image) puis appelle
l'assembleur Aurora d'origine en mode --kali-beta (catalogue désactivé, non signé).
Exécuté par 2-fabriquer-images.sh dans le conteneur."""
import hashlib, json, re, runpy, sys
from pathlib import Path
sys.path.insert(0, "/projet/Beta3-Finalisee/outils")
from lecteur_btrfs import B
if not hasattr(hashlib, "file_digest"):  # Python < 3.11
    def file_digest(f, n):
        h = hashlib.new(n)
        while c := f.read(1 << 20): h.update(c)
        return h
    hashlib.file_digest = file_digest
img, rec, out, scripts, tune, bureau, RACINE, BOOT, EFI = sys.argv[1:]; img = Path(img)
b = B(str(img / "root.img")).load("root")
lit = lambda p: b.data(b.look(p)).decode()
noms = {p for p, _, _ in b.files()}
exige = {
 "graine ext4 independante": "metadata_csum_seed" in Path(tune).read_text(),
 "initramfs capable d'appliquer les identifiants": "# BEGIN Aurora per-install IDs" in lit("/usr/lib/aurora/aurora-initrd-root").splitlines(),
 "outils presents dans l'initramfs": all(re.search(rf"(^|[ /]){t}( -> .*)?$", (img / "initramfs-inventory.txt").read_text(), re.M)
    for t in ("aurora-initrd-root", "tune2fs", "e2fsck", "btrfstune", "find", "rm")),
 "image neuve reconnue": lit("/usr/lib/aurora/image-format") == "aurora-btrfs-v1\n" and "/var/lib/aurora/firstboot/pending" in noms,
 "aucune cle d'hote SSH": not any(p.startswith("/etc/ssh/ssh_host_") for p in noms),
 "machine-id vierge": lit("/etc/machine-id") == "uninitialized\n",
 "UUID coherents": lit("/etc/fstab") == (img / "fstab").read_text() and lit("/etc/aurora/image-layout") == (img / "image-layout").read_text(),
 "gestionnaire de session": "/etc/systemd/system/display-manager.service" in noms,
 "root verrouille": all(l.split(":")[1][:1] in "*!" for l in lit("/etc/shadow").splitlines()),
 "premier demarrage active": "/etc/systemd/system/multi-user.target.wants/aurora-firstboot.service" in noms}
for k, v in exige.items(): print("OK   " if v else "ECHEC", k)
if not all(exige.values()): raise SystemExit("image refusee")
images = {}
for n in ("boot.img", "root.img"):
    with (img / n).open("rb") as f: images[n] = {"bytes": (img / n).stat().st_size, "sha256": hashlib.file_digest(f, "sha256").hexdigest()}
doc = {"schema": 1, "installation_profile": "kali-" + bureau, "layout_kind": "kali-btrfs-v1", "root_uuid": RACINE, "boot_uuid": BOOT, "efi_uuid": EFI, "efi_volume_id": EFI.replace("-", ""), "efi_bytes": 536870912, "root_subvolume": "root", "home_subvolume": "home"}
doc.update(images=images, install_ids=1)
(img / "image.json").write_text(json.dumps(doc, indent=2) + "\n")
sys.path.insert(0, scripts); m = runpy.run_path(scripts + "/assemble-distribution-payload.py")
m["assemble"](img, Path(rec), Path(out), release_id="beta3-aurora27", kali_beta=True)
