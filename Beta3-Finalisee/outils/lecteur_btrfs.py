"""Lecteur Btrfs minimal, lecture seule, mono-disque, profil SINGLE/DUP."""
import struct, subprocess, sys, stat
class B:
    def __init__(s,p):
        s.f=open(p,'rb'); sb=s.rd(65536,4096); assert sb[64:72]==b'_BHRfS_M'
        s.root,s.chunk=struct.unpack_from('<QQ',sb,80); s.node=struct.unpack_from('<I',sb,148)[0]
        n=struct.unpack_from('<I',sb,160)[0]; s.map=[]; a=sb[811:811+n]; o=0
        while o<n:
            _,_,off=struct.unpack_from('<QBQ',a,o); o+=17; o+=s.addchunk(off,a[o:])
        for k,d in s.walk(s.chunk):
            if k[1]==228: s.addchunk(k[2],d)
        s.c={}
    def rd(s,o,n): s.f.seek(o); return s.f.read(n)
    def addchunk(s,off,d):
        ln=struct.unpack_from('<Q',d,0)[0]; ns=struct.unpack_from('<H',d,44)[0]
        ph=struct.unpack_from('<Q',d,48+8)[0]
        if (off,ln,ph) not in s.map: s.map.append((off,ln,ph))
        return 48+32*ns
    def phys(s,l):
        for o,n,p in s.map:
            if o<=l<o+n: return p+l-o
        raise KeyError(l)
    def walk(s,l):
        d=s.rd(s.phys(l),s.node); n,lv=struct.unpack_from('<IB',d,96)
        for i in range(n):
            if lv: yield from s.walk(struct.unpack_from('<Q',d,101+33*i+17)[0])
            else:
                a,t,b,o,z=struct.unpack_from('<QBQII',d,101+25*i); yield (a,t,b),d[101+o:101+o+z]
    def subs(s):
        # ROOT_REF (type 156) : nom -> identifiant de sous-volume
        return {d[18:].decode():k[2] for k,d in s.walk(s.root) if k[1]==156}
    def load(s,sub):
        if isinstance(sub,str): sub=s.subs()[sub]
        r=[d for k,d in s.walk(s.root) if k[0]==sub and k[1]==132][-1]
        s.ino={};s.dir={};s.ext={};s.mt={}
        for k,d in s.walk(struct.unpack_from('<Q',r,176)[0]):
            if k[1]==1: s.ino[k[0]]=(struct.unpack_from('<Q',d,16)[0],)+struct.unpack_from('<IIII',d,40); ts=struct.unpack_from('<QI',d,136); s.mt[k[0]]=ts[0]*10**9+ts[1]
            elif k[1]==96:
                t=struct.unpack_from('<Q',d,0)[0]; dl,nl,ty=struct.unpack_from('<HHB',d,25); s.dir.setdefault(k[0],{})[d[30:30+nl].decode()]=(t,ty)
            elif k[1]==108: s.ext.setdefault(k[0],[]).append((k[2],d))
        return s
    def look(s,p):
        i=256
        for x in p.strip('/').split('/'):
            if x: i=s.dir[i][x][0]
        return i
    def data(s,i):
        size=s.ino[i][0]; out=bytearray(size)
        for off,d in sorted(s.ext.get(i,[]),key=lambda x:x[0]):
            ram=struct.unpack_from('<Q',d,8)[0]; comp,ty=d[16],d[20]
            if ty==0: raw=d[21:]; po,n=0,ram
            elif ty==1:
                db,dn,po,n=struct.unpack_from('<QQQQ',d,21)
                if db==0: continue
                raw=s.rd(s.phys(db),dn)
            else: continue
            if comp==3: raw=subprocess.run(['zstd','-dcq'],input=raw,capture_output=True).stdout
            elif comp: raise ValueError(comp)
            raw=raw[po:po+n]; raw=raw[:max(0,size-off)]; out[off:off+len(raw)]=raw
        return bytes(out)
    def files(s,i=256,p=''):
        for n,(j,t) in sorted(s.dir.get(i,{}).items()):
            yield p+'/'+n,j,t
            if t==2 and j in s.dir: yield from s.files(j,p+'/'+n)
