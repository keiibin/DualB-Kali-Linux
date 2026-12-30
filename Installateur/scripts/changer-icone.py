#!/usr/bin/env python3
"""Remplace aurora-volume.icns dans un paquet Kali sans recompresser le reste, puis vérifie tout.
usage: changer-icone.py SOURCE(dossier livraison) ICONE.icns SORTIE"""
import hashlib, json, struct, sys, zipfile, zlib
from pathlib import Path
src, ico, out = map(Path, sys.argv[1:]); N = b"aurora-volume.icns"
revue = json.loads((src / "kali-review.json").read_text()); out.mkdir(parents=True)
zipn = next(n for n in revue["artifacts"] if n.endswith(".zip")); data = ico.read_bytes()
def sha(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        while c := f.read(1 << 20): h.update(c)
    return h.hexdigest()
if sha(src / zipn) != revue["artifacts"][zipn]["sha256"]: raise SystemExit("paquet source modifié")
with zipfile.ZipFile(src / zipn) as z:
    infos = z.infolist(); t = z.getinfo(N.decode()); cd0 = z.start_dir
    if z.comment or t.flag_bits & 0x9 or t.compress_type != 8: raise SystemExit("format inattendu")
c = zlib.compressobj(9, 8, -15); comp = c.compress(data) + c.flush(); crc = zlib.crc32(data)
delta = len(comp) - t.compress_size
with (src / zipn).open("rb") as f, (out / zipn).open("xb") as o:
    def copie(n):
        while n:
            b = f.read(min(n, 4 << 20)); assert b; o.write(b); n -= len(b)
    copie(t.header_offset); h = bytearray(f.read(30)); nl, xl = struct.unpack_from("<HH", h, 26)
    struct.pack_into("<III", h, 14, crc, len(comp), len(data)); o.write(h); copie(nl + xl)
    f.seek(t.compress_size, 1); o.write(comp); copie(cd0 - f.tell())
    cd = bytearray(f.read()); p = 0
    for _ in infos:
        assert cd[p:p+4] == b"PK\1\2"; nl, xl, kl = struct.unpack_from("<HHH", cd, p + 28); off = struct.unpack_from("<I", cd, p + 42)[0]
        assert off != 0xFFFFFFFF
        if cd[p+46:p+46+nl] == N: struct.pack_into("<III", cd, p + 16, crc, len(comp), len(data))
        elif off > t.header_offset: struct.pack_into("<I", cd, p + 42, off + delta)
        p += 46 + nl + xl + kl
    if cd[p:p+4] != b"PK\5\6": raise SystemExit("fin de paquet inattendue")
    struct.pack_into("<I", cd, p + 16, cd0 + delta); o.write(cd)
with zipfile.ZipFile(src / zipn) as a, zipfile.ZipFile(out / zipn) as b:
    if b.testzip(): raise SystemExit("paquet corrompu")
    A = [(i.filename, i.file_size, i.CRC, i.external_attr) for i in a.infolist() if i.filename != N.decode()]
    B = [(i.filename, i.file_size, i.CRC, i.external_attr) for i in b.infolist() if i.filename != N.decode()]
    if A != B or b.read(N.decode()) != data: raise SystemExit("contenu inattendu")
for n in revue["artifacts"]:
    if n != zipn: (out / n).write_bytes((src / n).read_bytes())
revue["artifacts"][zipn].update(bytes=(out / zipn).stat().st_size, sha256=sha(out / zipn))
(out / "kali-review.json").write_text(json.dumps(revue, indent=2) + "\n")
print("OK", zipn, len(A), "autres fichiers identiques")
