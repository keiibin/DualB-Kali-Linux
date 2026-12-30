import re,sys
def lits(s):
    # littéraux simples "..." en respectant \( ... ) ; ignore commentaires et """
    out=[];i=0;n=len(s)
    while i<n:
        if s.startswith('//',i): i=s.find('\n',i); i=n if i<0 else i; continue
        if s.startswith('"""',i): i=s.find('"""',i+3)+3; continue
        if s[i]=='#' and s[i+1:i+2]=='"': i=s.find('"#',i+2)+2; continue
        if s[i]=='"':
            j=i+1
            while s[j]!='"':
                if s[j]=='\\':
                    if s[j+1]=='(':
                        d=1;j+=2
                        while d:
                            c=s[j]
                            if c=='"':
                                j+=1
                                while s[j]!='"': j+=2 if s[j]=='\\' else 1
                            d+=(c=='(')-(c==')'); j+=1
                        continue
                    j+=1
                j+=1
            out.append((i,j+1,s[i+1:j])); i=j+1; continue
        i+=1
    return out
