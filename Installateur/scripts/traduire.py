"""Applique traduction-fr.txt aux littéraux Swift affichés. Refuse toute interpolation modifiée."""
import re, sys
from pathlib import Path
I = Path(__file__).resolve().parents[1]; sys.path.insert(0, str(I / "scripts"))
from litteraux_swift import lits
F = ["AuroraInstallerUXCore/" + x for x in ("PlainLanguage", "DiskLayoutDisplay", "InstallerEnvironment", "InstallerSession")] + \
    ["AuroraAppleInstallerApp/" + x for x in ("OnePage/OnePageInstallerView", "OnePage/PartitionsPanel", "AuroraRemovalSheet", "Flow/SpaceSplitCard",
     "Flow/ReadyToInstallView", "Flow/DoneView", "Screens/RecoveryHandoffView", "Screens/CredentialSheet", "InstallerComponents")]
T = {}
for l in (I / "scripts/traduction-fr.txt").read_text().split("\n"):
    if not l: continue
    a, b = l.split(" => ", 1)
    if a in T and T[a] != b: raise SystemExit("doublon : " + a)
    T[a] = b
def interp(t):
    o, i = [], 0
    while (i := t.find("\\(", i)) >= 0:
        j, d = i + 2, 1
        while d: d += (t[j] == "(") - (t[j] == ")"); j += 1
        o.append(t[i:j]); i = j
    return sorted(o)
for a, b in T.items():
    if interp(a) != interp(b) or '"' in re.sub(r"\\\(.*\)", "", b) or a[:1].isspace() != b[:1].isspace() or a[-1:].isspace() != b[-1:].isspace():
        raise SystemExit("traduction incohérente : " + a)
vus = set(); n = 0
for f in F:
    p = I / "Sources" / (f + ".swift"); s = p.read_text(); o = s
    for i, j, t in reversed(lits(s)):
        ctx = s[max(0, i - 8):i]
        if t in T and not re.search(r"(case |== |!= )$", ctx): s = s[:i + 1] + T[t] + s[j - 1:]; vus.add(t); n += 1
    if s != o: p.write_text(s)
    reste = [t for _, _, t in lits(s) if t in T]
    if reste: print("laissés tels quels", f, reste)
print(n, "remplacements ;", len(vus), "sur", len(T), "textes"); print("non trouvés :", *sorted(set(T) - vus), sep="\n  ")
