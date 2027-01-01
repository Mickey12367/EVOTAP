"""Rebuild the EVOTAP deposits. Coordinates Y up. Units metres before framing."""
import struct, json, math, random
import numpy as np
from pathlib import Path
from scipy.spatial import ConvexHull
out=Path(__file__).resolve().parents[1]/'assets/quarry'
out.mkdir(exist_ok=True)
rnd=random.uniform
S=math.sin
C=math.cos
PI=math.pi

def rgb(code):
    return np.power(np.array(list(bytes.fromhex(code)),float)/255,2.2)

def patch(P,F,base,gloss,soft=.19):
    P=np.array(P)
    F=np.array(F)
    tri=P[F]
    n=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])
    flip=(n*(tri.mean(1)-P.mean(0))).sum(1)<0
    F[flip]=F[flip,::-1]
    n[flip]*=-1
    def unit(a):return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-8)
    avg=np.zeros_like(P)
    for i in range(3):np.add.at(avg,F[:,i],unit(n))
    norm=unit((1-soft)*unit(n)[:,None,:]+soft*unit(avg)[F])
    colors=np.empty((len(F),3,4))
    colors[:,:,:3]=rgb(base)[None,None,:]*np.random.uniform(.77,1.15,(len(F),1,1))
    colors[:,:,3]=gloss
    parts.append((P[F].reshape(-1,3),norm.reshape(-1,3),colors.clip(0,1).reshape(-1,4)))

def turn(t,k=0):
    return np.array([[C(t),-S(t),0],[S(t)*C(k),C(t)*C(k),-S(k)],[S(t)*S(k),C(t)*S(k),C(k)]])

def stone(p,r,col,g=.08,t=0,k=0,a=1,b=1,num=10,shear=.12):
    pts=[]
    for y,scale in [(-.98,.67),(-.67,.96),(.04,1),(.72,.91),(.96,.62)]:
        off=rnd(0,.29)
        for i in range(num):
            q=2*PI*i/num+off
            x=C(q);z=S(q)
            pts.append([math.copysign(abs(x)**.72,x)*scale*rnd(.86,1.12)*(1+(a-1)*y)+shear*y,y+rnd(-.07,.07)+.11*x, math.copysign(abs(z)**.76,z)*scale*rnd(.9,1.11)*(1+(b-1)*y)])
    P=np.array(pts)*r@turn(t,k).T+p
    patch(P,ConvexHull(P).simplices,col,g)

def prism(p,r,col,t,k,facets=6,g=.88,tip=.2):
    pts=[]; offset=rnd(.1,2)
    for level,scale in [(0,.72),(.13,1),(.82,1),(.97,.84),(1,tip)]:
        for i in range(facets):
            q=2*PI*i/facets+offset
            pts.append([scale*C(q),level+max(0,level-.65)*.39*C(q),scale*S(q)])
    P=np.array(pts)*r@turn(t,k).T+p
    patch(P,ConvexHull(P).simplices,col,g,.065)

def cluster(x,y,z,n,sz,col,lean=0,kind='xtal'):
    for j in range(n):
        rad=sz*rnd(.42,1.05)
        p=[x+rnd(-sz,sz),y+rnd(-sz,sz)*.65,z+rnd(-.16,.16)]
        if kind=='grain':stone(p,[rad,rad*rnd(.48,1.2),rad*.7],col,.94,rnd(-1,1),.2,num=6)
        elif kind=='plate':prism(p,[rad*1.35,rad*2.9,rad*.28],col,lean+rnd(-.6,.6),rnd(.1,.8),5,.83,.68)
        else:prism(p,[rad*.61,rad*rnd(1.7,3.8),rad*.62],col,lean+rnd(-.67,.67),rnd(.25,1.45),random.choice([4,5,6]),.87)

def export(index):
    P,N,A=[np.vstack(r).astype('<f4') for r in zip(*parts)]
    P[:,1]=np.maximum(P[:,1],.04)
    P-=np.array([P[:,0].mean()*0+(P[:,0].max()+P[:,0].min())*.5,P[:,1].min(),(P[:,2].max()+P[:,2].min())*.5])
    P*=np.array([5.67,heights[index-1],4.15])/np.ptp(P,axis=0)
    A[:,:3]*=np.clip(.6+P[:,1:2]*.16,.52,1)
    # Cut the large convex rocks along oblique cleavage planes. Keep small
    # embedded crystals whole. Store rigid pivots and spin seeds per vertex.
    rng=np.random.default_rng(998+index)
    shards=[]
    def split(pts,color,depth=0):
        hull=ConvexHull(pts)
        if depth<4 and hull.volume>1.55:
            axis=rng.normal(size=3)*.33
            axis[np.argmax(np.ptp(pts,axis=0))]+=1.
            d=(pts-pts.mean(0))@axis
            edges=set()
            for a,b,c in hull.simplices:
                for x,y in [(a,b),(b,c),(c,a)]:
                    if d[x]*d[y]<0:edges.add(tuple(sorted((x,y))))
            cut=np.array([pts[x]+d[x]/(d[x]-d[y])*(pts[y]-pts[x]) for x,y in sorted(edges)])
            for side in [d<=0,d>0]:
                cloud=np.vstack([pts[side],cut])
                split(cloud[ConvexHull(cloud).vertices],color,depth+1)
            return
        pivot=pts.mean(0)
        tri=pts[hull.simplices]
        normal=hull.equations[:,:3]
        flip=(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])*normal).sum(1)<0
        tri[flip]=tri[flip,::-1]
        flat=tri.reshape(-1,3)
        shards.append((flat,np.repeat(normal,3,axis=0),np.tile(color,(len(flat),1)),
            np.tile([pivot[0],pivot[1]],(len(flat),1)),np.tile([pivot[2],rng.random()],(len(flat),1))))
    begin=0
    for pos,_,colors in parts:
        end=begin+len(pos)
        points=np.unique(P[begin:end],axis=0).astype(float)
        if np.ptp(points[:,1])>.001:
            split(points,A[begin:end].mean(0))
        begin=end
    raw=b'';v=[];ac=[];meshes=[]
    for arrays in [[P,N,A], [np.vstack(a) for a in zip(*shards)]]:
        attrs={}
        for attr,ar in zip(['POSITION','NORMAL','COLOR_0','TEXCOORD_0','TEXCOORD_1'],arrays):
            ar=ar.astype('<f4')
            attrs[attr]=len(ac)
            v.append(dict(buffer=0,byteOffset=len(raw),byteLength=ar.nbytes,target=34962))
            ac.append(dict(bufferView=len(ac),componentType=5126,count=len(ar),type='VEC%d'%ar.shape[1],min=ar.min(0).tolist(),max=ar.max(0).tolist()))
            raw+=ar.tobytes()
        meshes.append(dict(primitives=[dict(attributes=attrs)]))
    gl=dict(asset=dict(version='2.0',generator='EVOTAP strata'),scene=0,scenes=[dict(nodes=[0,1])],nodes=[dict(mesh=0,name='Outcrop'),dict(mesh=1,name='Fracture')],meshes=meshes,buffers=[dict(byteLength=len(raw))],bufferViews=v,accessors=ac)
    j=json.dumps(gl,separators=(',',':')).encode();j+=b' '*(-len(j)%4)
    (out/f'ore{index:02}.glb').write_bytes(struct.pack('<4s4I4s',b'glTF',2,len(j)+len(raw)+28,len(j),0,b'JSON')[:16]+b'JSON'+j+struct.pack('<I4s',len(raw),b'BIN\0')+raw)
    print(index,len(P)//3)

heights=[4.12,3.84,4.35,4.1,4.6,3.88,4.12,4.57,4.05,4.35,4.72,3.83,4.32,4.55,4.83]
for i in range(1,16):
    random.seed(200+i);np.random.seed(500+i);parts=[]
    host=['868997','21202a','dad1b7','665248','612e2c','bd6530','516455','495055','65677a','eddec4','4d505d','494356','453a33','324057','354c68'][i-1]
    def base(x,y,z,w,h,d,t=0,a=.83,c=host,g=.05):
        stone([x,y,z],[w,h,d],c,g,t,.04,a,1,random.randint(7,11))
    if i==1:
        base(-.54,1.85,.05,2.07,2.05,1.85,.14,.87)
        base(1.40,1.12,.08,1.21,1.37,1.36,-.23,.86,'676d7b')
        base(-1.85,.55,1.1,.76,.7,.7,.2,.61,'72737a')
        base(.94,.52,1.48,.96,.58,.52,.1,.79,'747987')
    if i==2:
        for j in range(6):
            base(.22*j-.54,.27+.61*j,0,2.7-.16*j,.61,1.86-j*.07,.22,1.,random.choice(['242538','373744','121422']),.55)
        cluster(-1.62,.12,1,7,.54,'272739',.5,'plate')
    if i==3:
        base(-.3,1.22,0,2.55,1.46,1.97,-.07)
        cluster(.86,2.,.13,8,.74,'353649',-.2)
        cluster(-1.12,1.38,1.4,11,.48,'45435a',.28)
    if i==4:
        base(.14,1.49,0,2.42,1.63,1.78,-.32)
        base(-1.38,1.2,.58,1.26,1.42,1.1,.25,.71,'30675a')
        for j in range(10):
            cluster(1.65-j*.38,.43+j*.29,1.77-.033*(j-4)**2,3,.29,'dd7337',0,'grain')
        cluster(1.2,.8,1.52,5,.28,'4aaaa2',.1,'grain')
    if i==5:
        for j in range(3):
            base(j*1.45-1.42,[1.22,2,1.58][j],.05,1.28,[1.45,2.12,1.78][j],1.61,-.3,.81,['843831','683536','98462b'][j])
        cluster(0,1.41,1.55,14,.62,'753933',-.63,'plate')
        cluster(1.26,.53,1.45,9,.31,'c05626',0,'grain')
    if i==6:
        base(-.7,1.58,0,2,1.87,1.96,.29,.88)
        base(1.25,1,0,1.6,1.28,1.72,-.2,1,'cd8141')
        for j in range(50):
            x=rnd(-2,2);y=rnd(.27,2.5-.32*x)
            stone([x,y,1.75-.16*x*x],[.28,.21,.23],random.choice(['f4c989','e59137','913d20']),.04,num=5)
    if i==7:
        base(.62,1.6,0,2.01,2.03,1.71,-.21,.65)
        base(-1.33,1.1,.05,1.28,1.34,1.3,.28,.7,'435755')
        for x,y,z in [(1.02,2.4,1.12),(-1.1,1.2,1.28),(.42,.43,1.59)]:
            cluster(x,y,z,9,.51,'91b28a',.15,'grain')
    if i==8:
        base(0,.61,0,2.5,.9,1.83)
        for x,h in [(-1.7,2.4),(-.92,3.28),(.3,4.72),(1.6,2.6)]:
            prism([x,.48,0],[.85,h,1.08],'352f48',-x*.21,.1,5,.94,.62)
        cluster(-.15,.22,1.4,10,.63,'554968',-.21)
    if i==9:
        base(0,1.49,0,2.49,1.78,1.61,-.17,1.04)
        base(.93,1.72,.61,1.21,1.91,1.22,-.16,.9,'81889b')
        for j in range(14):cluster(-2+j*.25,1.17+.59*S(j*.49),1.53,2,.15,'d9edff',0,'grain')
    if i==10:
        base(-.43,1.58,0,2.09,1.89,1.7,.16,.71)
        base(1.32,.93,.12,1.44,1.2,1.5,-.4,.74,'c7a984')
        for j in range(9):cluster(-1.7+j*.39,.43+j*.33,1.72-.038*(j-4)**2,4,.34,'ffa51e',0,'grain')
        cluster(-1.22,2.71,.42,7,.42,'ffb226',0,'grain')
    if i==11:
        base(.21,.97,0,2.39,1.13,1.91)
        for j in range(16):
            prism([rnd(-1.6,1.2),.9,rnd(-1.,1.)],[.4,rnd(2,4.57),.47],random.choice(['a0bbdc','5f789b','43445b']),rnd(-.78,.42),rnd(-.1,.35),5,.9,.42)
        cluster(-1,.52,1.51,7,.42,'7591a1',.58,'plate')
    if i==12:
        base(.15,1.26,0,2.68,1.56,1.91,.02,1.03)
        for x,y,z in [(1,2.73,.45),(-1.,1.4,1.44),(.75,.72,1.68),(-1.42,2.32,.51)]:
            cluster(x,y,z,8,.66,'ddd9cb',0,'grain')
    if i==13:
        base(-.23,.88,0,2.12,1.03,1.88)
        for j in range(14):
            prism([-1.9+j*.28,.37,rnd(-.6,1.21)],[.18,rnd(2.6,4.67),.9],'434352',.38,.03,6,.86,.89)
        cluster(1.37,.68,1.62,6,.44,'64564f',-.1,'plate')
    if i==14:
        base(.06,1.42,0,1.92,1.9,1.85,.21,.99)
        for x,y,z in [(-1,2.5,0),(1.48,1.08,.22),(.27,.97,1.42),(-1.5,.24,1.1)]:
            prism([x,y,z],[1.13,2.67,1.06],random.choice(['93b8c6','867bba','6377ac']),-.32*x,.15,5,.94,.21)
    if i==15:
        base(0,.68,0,2.51,.97,2.03)
        for j in range(12):
            q=j*2*PI/12
            prism([1.37*C(q),.48,1.32*S(q)],[.62,2.95-.85*S(q),.66],random.choice(['3e76a2','39649e','6799c9']),-.69*C(q),.62*S(q),6,.89,.76)
        prism([0,.6,0],[1.06,5.04,1.02],'719cc7',-.09,.06,6,.93,.62)
    export(i)

# Fracture map. Black core, wider chipped rim, branch tips.
random.seed(1251)
segs=[]
def crack(x,y,a,n,w):
    for i in range(n):
        d=rnd(13,47)
        t=a+rnd(-.64,.64)
        xx=x+C(t)*d; yy=y+S(t)*d
        segs.append((x,y,xx,yy,w*(1.-.84*i/n)))
        if i%3==1 and w>4:crack(xx,yy,a+random.choice([-1,1])*rnd(.62,1.31),6,w*.44)
        x,y=xx,yy
for j in range(8):crack(512,512,j*.785+rnd(-.27,.27),23,rnd(6.,12.))
with open(out/'crack.svg','w') as f:
    print('<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024">',file=f)
    for col,w in [('white',1.73),('black',1)]:
        print(f'<g stroke="{col}" stroke-linecap="round">',file=f)
        for x,y,u,v,r in segs:print('<path d="M%.1f %.1fL%.1f %.1f" stroke-width="%.1f"/>'%(x,y,u,v,w*r),file=f)
        print('</g>',file=f)
    print('</svg>',file=f)
