"""Generate orthographic profile from RC1 silhouettes at three angles, 619x401."""
import re,sys
boxes=[[] for i in range(30)]
for line in open(sys.argv[1]):
    if line.startswith("FIT "):
        i=int(line.split()[1])
        x,y,w,h=map(int,re.findall(r'\d+',line.split('[')[1]))
        boxes[i].append((x,y,w,h))
for i, group in enumerate(boxes):
    group=[b for b in group if b[2] and b[3]]
    assert len(group)>=2
    height=max(y+h for x,y,w,h in group)-min(y for x,y,w,h in group)
    center_y=min(y for x,y,w,h in group)+height/2
    width=max(2*max(abs(x-309.5),abs(x+w-309.5)) for x,y,w,h in group)
    print("Vector2(%.5f,%.5f),"%(3.24*max(height/401,width/619)/.74*({10:.85,27:.90}.get(i,1)),(200.5-center_y)*3.24/401-({10:.055}.get(i,0))))
