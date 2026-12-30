"""Extrait la racine Beta 3 V3 LAB et applique les étapes de finalisation manquantes.
À lancer sous fakeroot. L'image source est ouverte en lecture seule.
usage: finaliser_arbre.py root.img DOSSIER_ARBRE"""
import os, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from lecteur_btrfs import B

APT = ("deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://archive.kali.org/kali kali-rolling main\n\n"
       "deb [signed-by=/usr/share/keyrings/aurora-archive-keyring.gpg] https://aurorasilicon.org/debian-aurora/testing/ aurora main\n")

def extraire(img, sub, dst):
    b = B(img).load(sub); vus = {}
    def date(q, i): os.utime(q, ns=(b.mt[i], b.mt[i]), follow_symlinks=False)
    os.makedirs(dst); dossiers = [(dst, 256)]
    for p, i, t in b.files():
        q = dst + p; size, _, uid, gid, mode = b.ino[i]
        if t == 2: os.mkdir(q); dossiers.append((q, i)); continue
        if t == 7: os.symlink(b.data(i), q); os.lchown(q, uid, gid); date(q, i); continue
        if t != 1: raise SystemExit("type inattendu " + p)
        if i in vus: os.link(vus[i], q); continue
        with open(q, "xb") as f: f.write(b.data(i))
        os.chown(q, uid, gid); os.chmod(q, mode & 0o7777); date(q, i); vus[i] = q
    for q, i in reversed(dossiers):
        _, _, uid, gid, mode = b.ino[i]
        os.chown(q, uid, gid); os.chmod(q, mode & 0o7777); date(q, i)

def ecrire(r, p, texte, mode=0o644):
    q = r + p
    if os.path.lexists(q): os.unlink(q)
    with open(q, "x") as f: f.write(texte)
    os.chown(q, 0, 0); os.chmod(q, mode)

def dossier(r, p, mode):
    if not os.path.isdir(r + p): os.mkdir(r + p)
    os.chown(r + p, 0, 0); os.chmod(r + p, mode)

def finaliser(r):
    for p in ('/dev', '/proc', '/sys', '/run'): dossier(r, p, 0o755)
    # 1. Marqueurs lus par aurora-initrd-root et aurora-firstboot
    ecrire(r, "/usr/lib/aurora/image-format", "aurora-btrfs-v1\n")
    dossier(r, "/var/lib/aurora", 0o755); dossier(r, "/var/lib/aurora/firstboot", 0o700)
    ecrire(r, "/var/lib/aurora/firstboot/pending", "")
    # 2. Aucune identité partagée entre installations
    for n in sorted(os.listdir(r + "/etc/ssh")):
        if n.startswith("ssh_host_"): os.unlink(r + "/etc/ssh/" + n)
    ecrire(r, "/etc/machine-id", "uninitialized\n", 0o444)
    q = r + "/var/lib/dbus/machine-id"
    if os.path.lexists(q): os.unlink(q)
    os.symlink("/etc/machine-id", q)
    # 3. Réglages de construction retirés, dépôts réels
    os.unlink(r + "/etc/default/update-aura")
    ecrire(r, "/etc/apt/sources.list", APT)
    # 4. Réseau et assistant de premier démarrage, comme la Beta 2
    dossier(r, "/etc/NetworkManager/conf.d", 0o755)
    ecrire(r, "/etc/NetworkManager/conf.d/20-aurora-dns.conf", "[main]\ndns=systemd-resolved\n")
    os.symlink("/dev/null", r + "/etc/systemd/system/systemd-firstboot.service")

if __name__ == "__main__":
    img, out = sys.argv[1:]
    os.makedirs(out); os.chmod(out, 0o755)
    extraire(img, 'root', out + "/root"); extraire(img, 'home', out + "/home")
    finaliser(out + "/root")
