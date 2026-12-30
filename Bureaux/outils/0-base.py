"""Écrit la racine et le /boot de Minimal finalisé dans une archive importable par Docker.
usage: 0-base.py root.img DOSSIER_BOOT sortie.tar.gz"""
import io, os, subprocess, sys, tarfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Beta3-Finalisee/outils")); from lecteur_btrfs import B
b = B(sys.argv[1]).load("root"); vus = {}
z = subprocess.Popen(["gzip", "-1"], stdin=subprocess.PIPE, stdout=open(sys.argv[3], "xb"))
with tarfile.open(fileobj=z.stdin, mode="w|", format=tarfile.PAX_FORMAT) as t:
    for p, i, k in b.files():
        n, _, uid, gid, mode = b.ino[i]; e = tarfile.TarInfo(p[1:]); e.uid, e.gid, e.mode, e.mtime = uid, gid, mode & 0o7777, b.mt[i] / 1e9
        if k == 2: e.type = tarfile.DIRTYPE; t.addfile(e)
        elif k == 7: e.type = tarfile.SYMTYPE; e.linkname = b.data(i).decode(); t.addfile(e)
        elif i in vus: e.type = tarfile.LNKTYPE; e.linkname = vus[i]; t.addfile(e)
        else: vus[i] = p[1:]; d = b.data(i); e.size = len(d); t.addfile(e, io.BytesIO(d))
    for r, ds, fs in os.walk(sys.argv[2]):
        for f in sorted(ds) + sorted(fs):
            q = os.path.join(r, f); e = t.gettarinfo(q, "boot/" + os.path.relpath(q, sys.argv[2])); e.uid = e.gid = 0; e.uname = e.gname = ""
            if e.isreg():
                with open(q, "rb") as h: t.addfile(e, h)
            else: t.addfile(e)
z.stdin.close(); assert z.wait() == 0
