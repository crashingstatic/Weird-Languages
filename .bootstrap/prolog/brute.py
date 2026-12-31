"""An independent attack finder, to check the capstone's reference solution: see compare.pl.

    python3 .bootstrap/prolog/brute.py SEED COUNT

It makes COUNT random protocols of two or three steps, and prints for each whether it's broken. It
shares no code or idea with the reference: it fills each hole at once, with every concrete message
from a list. The list has all parts of what Eve has heard, and all parts of what the players will
still send or accept (with eve in the holes). An attack that needs another message is missed. If there are more
than 6,000 ways to fill the holes of one message, the protocol is skipped.
"""
import random, sys, itertools
sys.setrecursionlimit(5000)
AG=['alice','bob','eve']
def gen(rng):
    def atom(s): return rng.choice(['A','B','Na','Nb'])
    def key(): return rng.choice([('pk','A'),('pk','B'),('k','A','B'),'Na','Nb'])
    def msg(d):
        r=rng.random()
        if d==0 or r<.35: return atom(0)
        if r<.7: return ('pair',msg(d-1),msg(d-1))
        return ('enc',msg(d-1),key())
    n=rng.choice([2,3,3]); ms=[]
    for i in range(n):
        m=msg(3)
        if rng.random()<.6 and m[0]!='enc': m=('enc',m,key())
        ms.append(('A','B',m) if i%2==0 else ('B','A',m))
    return ms
def show(m):
    if isinstance(m,str): return m
    if m[0]=='pair':
        l=show(m[1])
        return None if (l is None or (not isinstance(m[1],str) and m[1][0]=='pair') or show(m[2]) is None) else l+', '+show(m[2])
    if m[0]=='enc': 
        i=show(m[1]); return None if i is None else '{'+i+'}'+show(m[2])
    return m[0]+'('+','.join(m[1:])+')'
def names(m): 
    if isinstance(m,str): return {m}
    return set().union(*[names(x) for x in m[1:]])
class V:
    n=0
    def __init__(s): V.n+=1; s.i=V.n
def role(ms,R,run,env):
    env=dict(env); steps=[]
    def view(m,d):
        if isinstance(m,str):
            if m not in env: env[m]=('n',m,run) if d=='send' else V()
            return env[m]
        if m[0]=='enc':
            if m in env: return env[m]
            if d=='recv' and not isinstance(m[2],str) and m[2]!=('k','A','B') and m[2]!=('pk',R):
                env[m]=V(); return env[m]
        return (m[0],)+tuple(view(x,d) for x in m[1:])
    for a,b,m in ms:
        if a==R: steps.append(('send',view(m,'send')))
        else: steps.append(('recv',view(m,'recv')))
    return steps,env
def sub(t,s):
    if isinstance(t,V): return sub(s[t],s) if t in s else t
    if isinstance(t,str) or t[0]=='n': return t
    return (t[0],)+tuple(sub(x,s) for x in t[1:])
def vs(t):
    if isinstance(t,V): return [t]
    if isinstance(t,str) or t[0]=='n': return []
    out=[]
    for x in t[1:]:
        for v in vs(x):
            if v not in out: out.append(v)
    return out
def makes(t,K):
    if t in K: return True
    if isinstance(t,str): return True
    if t[0]=='n': return False
    if t[0]=='pk': return True
    if t[0]=='k': return 'eve' in t[1:]
    return all(makes(x,K) for x in t[1:])
def close(K):
    K=set(K)
    while True:
        new=set()
        for m in K:
            if isinstance(m,str) or m[0]=='n': continue
            if m[0]=='pair': new|={m[1],m[2]}
            if m[0]=='enc':
                k=m[2]
                if (k==('pk','eve')) or (k[0]!='pk' and makes(k,K)): new.add(m[1])
        if new<=K: return K
        K|=new
def parts(t,o):
    o.add(t)
    if not isinstance(t,str) and t[0]!='n':
        for x in t[1:]: parts(x,o)
def filled(t):
    if isinstance(t,V): return 'eve'
    if isinstance(t,str) or t[0]=='n': return t
    return (t[0],)+tuple(filled(x) for x in t[1:])
def attack(ms,sec,owner):
    for partner in ['bob','eve']:
        ra=role(ms,'A',1,{'A':'alice','B':partner}); rb=role(ms,'B',2,{'A':'alice','B':'bob'})
        runs=[ra,rb]; oi=0 if owner=='A' else 1
        if owner=='A' and partner=='eve': continue
        seen=set()
        def flush(pos,K,s):
            pos=list(pos); K=set(K)
            for i in (0,1):
                st=runs[i][0]
                while pos[i]<len(st) and st[pos[i]][0]=='send': K.add(sub(st[pos[i]][1],s)); pos[i]+=1
            return tuple(pos),K
        def go(pos,K,s):
            pos,K=flush(pos,K,s); K=close(K)
            v=sub(runs[oi][1].get(sec,'none'),s) if sec in runs[oi][1] else None
            done=pos[oi]==len(runs[oi][0])
            if v is not None and (vs(v) and done or not vs(v) and makes(v,K) and (done or v==('n',sec,oi+1))): return True
            for i in (0,1):
                st=runs[i][0]
                if pos[i]<len(st):
                    m=sub(st[pos[i]][1],s); xs=vs(m)
                    U=set()
                    for k in K: parts(k,U)
                    for j,(steps,_) in enumerate(runs):
                        for _,t in steps[pos[j]:]: parts(filled(sub(t,s)),U)
                    U|=set(AG)
                    if len(U)**len(xs)>6000: raise OverflowError
                    p2=tuple(p+1 if j==i else p for j,p in enumerate(pos))
                    for c in itertools.product(sorted(U,key=repr),repeat=len(xs)):
                        s2=dict(s); s2.update(zip(xs,c))
                        if makes(sub(m,s2),K):
                            if go(p2,K,s2): return True
            return False
        if go((0,0),set(AG)|{'server'},{}): return True
    return False
if __name__=='__main__':
    seed,n=int(sys.argv[1]),int(sys.argv[2]); rng=random.Random(seed); i=0
    while i<n:
        ms=gen(rng); txt=[show(m) for _,_,m in ms]
        if None in txt: continue
        who='A' if rng.random()<.5 else 'B'; sec='Na' if who=='A' else 'Nb'
        if not any(sec in names(m) for _,_,m in ms): continue
        try: r=attack(ms,sec,who)
        except OverflowError: continue
        i+=1
        body='; '.join(f"{a} -> {b}: {t}" for (a,b,_),t in zip(ms,txt))
        print(f"{'broken' if r else 'none'}|{body}; secret {sec} of {who}")
