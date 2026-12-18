"""Exhaustive first-layer screening and exact rational construction tests."""
from itertools import product,combinations
from fractions import Fraction
from collections import Counter
I=range(4)
gates=[(i,j) for i in range(5) for j in range(5) if i!=j]
def relu(x):return max(x,0)
def value(x,g):
    y=(*x,0)
    return relu(y[g[0]]-y[g[1]])
def pool(x):
    p,q,r,s,u,v=[value(x,g) for g in [(1,4),(4,1),(3,4),(4,3),(0,1),(2,3)]]
    left,right=p-q+u,r-s+v
    return relu(left-right)+relu(right)-relu(-right)
def screens():
    probes=[((-2,)*4,(-1,)*4)]
    for i in I:
        probes.append(tuple(tuple(t if j==i else 0 for j in I) for t in [1,2]))
        probes.append(tuple(tuple(t if j==i else t-3 for j in I) for t in [1,2]))
        for d in I:
            if d!=i:probes.append(tuple(tuple(0 if j==d else t if j==i else t-3 for j in I) for t in [1,2]))
    for x,y in probes:
        assert max(x)!=max(y)
        yield {g for g in gates if value(x,g)!=value(y,g)}
tests=list(screens())
for k in range(6):
    alive=[gs for gs in combinations(gates,k) if all(t.intersection(gs) for t in tests)]
    print('width',k,'tested',sum(1 for _ in combinations(gates,k)),'survived collision probes',len(alive))
    for gs in alive:
        d,=[b for a,b in gs if a==4]
        assert all(b in [4,d] for a,b in gs)
    assert len(alive)==(32 if k==5 else 0)
for x in product([Fraction(i,3) for i in range(-6,7)],repeat=4):assert pool(x)==max(x)
print('Construction agrees on 28,561 rational inputs. The universal claim is checked in Lean.')
