"""Lecteur FAT32 minimal, lecture seule."""
import struct
class Fat:
    def __init__(s, chemin):
        s.f = open(chemin, "rb"); b = s.f.read(4096)
        bps, spc, res, nf = struct.unpack_from("<HBHB", b, 11)
        taille, = struct.unpack_from("<I", b, 36); s.racine, = struct.unpack_from("<I", b, 44)
        s.f.seek(res * bps); s.fat = s.f.read(taille * bps); s.debut = (res + nf * taille) * bps; s.cl = spc * bps
    def chaine(s, c):
        o = bytearray()
        while 2 <= c < 0x0ffffff8:
            s.f.seek(s.debut + (c - 2) * s.cl); o += s.f.read(s.cl); c = struct.unpack_from("<I", s.fat, 4 * c)[0] & 0x0fffffff
        return bytes(o)
    def fichiers(s, c=None, p=""):
        lfn, d = {}, s.chaine(s.racine if c is None else c)
        for i in range(0, len(d), 32):
            e = d[i:i + 32]
            if e[0] == 0: break
            if e[0] == 0xe5: lfn = {}; continue
            if e[11] == 15: lfn[e[0] & 31] = (e[1:11] + e[14:26] + e[28:32]).decode("utf-16le", "replace"); continue
            n = "".join(lfn[k] for k in sorted(lfn)).split("\0")[0] or (e[:8].decode("latin1").strip() + "." + e[8:11].decode("latin1").strip()).rstrip("."); lfn = {}
            if e[11] & 8 or e[0] == 0x2e: lfn = {}; continue
            cl = struct.unpack_from("<H", e, 20)[0] << 16 | struct.unpack_from("<H", e, 26)[0]
            if e[11] & 16: yield from s.fichiers(cl, p + n + "/")
            else: yield (p + n).lower(), cl, struct.unpack_from("<I", e, 28)[0]
    def lire(s, nom):
        for n, c, z in s.fichiers():
            if n == nom.lower(): return s.chaine(c)[:z]
        raise FileNotFoundError(nom)
