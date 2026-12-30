"""mkfs.btrfs --rootdir contourne fakeroot : rétablit UID/GID dans l'image NEUVE
d'après l'image source (0:0 pour les fichiers ajoutés), sur les deux copies DUP des
métadonnées, avec recalcul du CRC32C de chaque feuille. À faire suivre de btrfs check.
usage: proprietaires.py source.img neuve.img"""
import struct, sys; from pathlib import Path; sys.path.insert(0,str(Path(__file__).resolve().parent))
from lecteur_btrfs import B
T=[]
for n in range(256):
    c=n
    for _ in range(8): c=c>>1^(0x82F63B78 if c&1 else 0)
    T.append(c)
def crc(d):
    c=0xffffffff
    for x in d: c=T[(c^x)&255]^(c>>8)
    return c^0xffffffff
a=B(sys.argv[1]).load('root'); A={p:a.ino[i][2:5] for p,i,_ in a.files()}
b=B(sys.argv[2]); s=b.subs(); b.load('root'); W={}
for p,i,_ in b.files():
    u,g,m=A.get(p,(0,0,b.ino[i][4])); W[i]=(u,g,b.ino[i][4] if p in ('/dev','/proc','/run','/sys') else m)  # fakeroot ajoute u+rw
W[256]=(0,0,0o40755)
copies=[]
for k,d in b.walk(b.chunk):
    if k[1]==228:
        ln=struct.unpack_from('<Q',d,0)[0]; ns=struct.unpack_from('<H',d,44)[0]
        copies.append((k[2],ln,[struct.unpack_from('<Q',d,48+32*j+8)[0] for j in range(ns)]))
out=open(sys.argv[2],'r+b'); nb=0
def feuilles(l,want):
    global nb
    d=bytearray(b.rd(b.phys(l),b.node)); assert crc(d[32:])==struct.unpack_from('<I',d)[0]
    n,lv=struct.unpack_from('<IB',d,96); ch=False
    for i in range(n):
        if lv: feuilles(struct.unpack_from('<Q',d,101+33*i+17)[0],want); continue
        ino,t,_,o,_=struct.unpack_from('<QBQII',d,101+25*i)
        if t==1:
            p=101+o+44; w=want(ino); w=w if len(w)==3 else w+struct.unpack_from('<I',d,p+8)
            if struct.unpack_from('<III',d,p)!=w: struct.pack_into('<III',d,p,*w); ch=True; nb+=1
    if ch:
        struct.pack_into('<I',d,0,crc(d[32:]))
        for off,ln,st in copies:
            if off<=l<off+ln:
                for x in st: out.seek(x+l-off); out.write(d)
R={k[0]:struct.unpack_from('<Q',d,176)[0] for k,d in b.walk(b.root) if k[1]==132}
feuilles(R[5],lambda i:(0,0)); feuilles(R[s['home']],lambda i:(0,0)); feuilles(R[s['root']],lambda i:W[i])
out.close(); print('inodes corrigés',nb)
