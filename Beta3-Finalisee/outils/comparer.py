"""Compare la racine finalisée à l'original : seuls les changements voulus sont admis."""
import sys; from pathlib import Path; sys.path.insert(0,str(Path(__file__).resolve().parent))
from lecteur_btrfs import B
a,b=B(sys.argv[1]).load('root'),B(sys.argv[2]).load('root'); A={p:(i,t) for p,i,t in a.files()}; C={p:(i,t) for p,i,t in b.files()}
print('entrées',len(A),'->',len(C)); print('RETIRÉS',*sorted(set(A)-set(C)),sep='\n  '); print('AJOUTÉS',*sorted(set(C)-set(A)),sep='\n  '); print('MODIFIÉS'); n=0
for p in sorted(set(A)&set(C)):
    i,t=A[p]; j,u=C[p]; n+=1
    if t!=u or a.ino[i][2:]!=b.ino[j][2:] or (t!=2 and a.data(i)!=b.data(j)): print('  ',p,[oct(x) if k==2 else x for k,x in enumerate(a.ino[i][2:])],[oct(x) if k==2 else x for k,x in enumerate(b.ino[j][2:])])
print('comparés',n)
