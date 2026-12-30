"""Own implicit surfaces in x, forward, height. Python with numpy, scikit-image, fast-simplification."""
from pathlib import Path
import numpy as np, fast_simplification as fs, json,sys
from skimage.measure import marching_cubes
from math import *
for name in sys.argv[1:]:
 dog=name=='shepherd'
 big=name in ('shere','everest','north','bagheera','simba')
 lynx=name=='north'
 mane=name in ('north','simba')
 snow=name=='everest'
 fold=name=='luna'
 broad=fold or name=='barsik'
 z=1.006 if dog else .763 if broad else .826 if big else .798
 a=.56 if dog else .395
 if name=='sherlock':a=.442;z=.811
 if name=='kuzya':a=.412;z=.746
 if name=='smoke':a=.379;z=.799
 if big:a=.451 if not lynx else .408
 w=.169 if dog else .151 if big or broad else .127
 head=.946 if dog else a+.323
 h=z+(.31 if dog else .225)
 width=.255 if dog else .248 if broad or big else .217
 dy=.245 if dog else .211
 step=.013
 off=np.array([-.52,-2,-.08])
 vol=np.ones((81,290,161),np.float32)
 bones={'Body':[[0,0,z],None],'Chest':[[0,a*.6,z],'Body'],'Head':[[0,head,h-.04],'Chest']}
 def blob(p,r,k=.035,q=None,end=1.):
    # blended, tapered elliptical sweeps
    p=np.asarray(p);q=np.array(q if q is not None else p)
    r=np.broadcast_to(r,3)
    lo=np.maximum(0,np.floor((np.minimum(p,q)-r*max(end,1)-k-.02-off)/step).astype(int))
    hi=np.minimum(vol.shape,np.ceil((np.maximum(p,q)+r*max(end,1)+k+.02-off)/step).astype(int))
    sl=tuple(slice(x,y) for x,y in zip(lo,hi))
    X=np.ogrid[sl];d=(q-p)/r
    v=[(u*step+off[i]-p[i])/r[i] for i,u in enumerate(X)]
    t=np.clip(sum(d[i]*v[i] for i in range(3))/(d@d+1e-10),0,1)
    f=(np.sqrt(sum((v[i]-t*d[i])**2 for i in range(3)))-1+t*(1-end))*min(r)
    old=vol[sl]
    vol[sl]=np.minimum(old,f)-np.maximum(k-abs(f-old),0)**2/(4*k)
 # Deep rib cage, raised flank, lumbar arch and pelvis
 b=.225 if dog else .207 if big else .183 if broad else .161
 blob([0,-a,z-.035],[b*1.14,a*.65,b*1.1])
 # lumbar taper, steeper sternum and a soft withers ridge
 blob([0,-a*.79,z+.008],[b*.74,.22,b*.8],.065,[0,a*.57,z+.037],1.09)
 blob([0,-a*.53,z+.082],[b*.56,.129,b*.47],.05,[0,a*.86,z+.11])
 blob([0,a*.87,z-.153],[b*.77,b*1.17,b*.84],.075)
 if mane:
    for side in (-1,1):
        for j in range(4):
            blob([side*.16,head-.054,h-.05],[.093,.125,.095],.027,[side*(.29-.027*j),head-.08-j*.061,h-.129-j*.065],.12)
 blob([0,a*.6,z-.052],[b,.41 if dog else .344,.32 if dog else .241],.076)
 blob([0,a,z],[b*.88,b,b],.067,[0,head-.054,h-.04],.86)
 blob([0,head,h],[width,dy,.217 if broad or dog else .192],.049)
 blob([0,head+.104,h-.05],[.178,.161,.158] if dog else [.122,.115,.116],.042,[0,head+(.46 if dog else .196),h-(.12 if dog else .061)],.55)
 for sign,side in [(-1,'L'),(1,'R')]:
    blob([sign*.081,head+.147,h-.078],[.09 if dog else .069,.10,.079],.028)
    if broad:blob([sign*.143,head+.073,h-.038],[.113,.129,.117],.036)
    if not dog:
        blob([sign*.066,head+.196,h-.059],[.071,.068,.054],.025)
    else:
        blob([sign*.111,head+.139,h+.056],[.1,.06,.044],.026)
    # Shoulder blade and haunch
    blob([sign*w*.86,a-.082,z+.105],[.076,.155,.091],.066,[sign*w,a+.02,z-.142],.91)
    blob([sign*w*.86,-a,z-.01],[.09,.144,.123],.063,[sign*w,-a+.089,z*.69],.84)
    ex=sign*width*.69
    ez=h+.125
    bones['Ear'+side]=[[ex,head,ez],'Head']
    bones['Eye'+side]=[[sign*(.119 if dog else .094),head+dy*.88,h+.012],'Head']
    blob([ex,head,ez],[.094,.073,.085],.022,[ex*1.11,head+(.143 if fold else -.014),ez+(-.042 if fold else .299 if dog else .124 if big and not mane else .184)],.56 if fold else .62 if big and not mane else .12)
    if lynx:blob([ex*1.11,head-.01,ez+.154],.023,.008,[ex*1.23,head-.04,ez+.284],.09)
    for front in [True,False]:
        key=('Fore' if front else 'Hind')+side
        x=sign*w
        y=a if front else -a
        foot=y+(.055 if front else -.106 if dog else -.053)
        knee=y+(-.095 if front else .144)
        ankle=foot+(.006 if front else -.103)
        bones[key]=[[x,y,z],'Chest' if front else 'Body']
        bones['Shin'+key]=[[x,knee,z*.56],key]
        bones['Foot'+key]=[[x,foot,.103],'Shin'+key]
        # scapula/femur, elbow/stifle, carpus/hock and metapodials
        start=[x*.92,y-.029,z+.059 if front else z-.021]
        mid=[x,knee,z*.56]
        low=[x,ankle,z*(.18 if front else .266)]
        base=[x,foot,.081]
        R=.102 if dog or big else .079
        blob(start,[R*1.03,R*(1.42 if front else 1.94),R*1.39],.046,mid,.72)
        blob(mid,[R*.78,R*.89,R*.87],.024,low,.68)
        blob(low,R*.55,.014,base,1.08)
        blob([x,foot+.037,.057],[R*.83,R*1.18,.058],.018)
        for t in [-1,0,1]:
            blob([x+t*R*.467,foot+R*1.22-.01*abs(t),.037],[R*.295,R*.54,.037],.006)
 last=[0,-a*1.39,z+.018]
 for j in range(16):
    t=(j+1)/16
    if j%4==0:bones['Tail'+str(j//4)]=[last,'Body' if not j else 'Tail'+str(j//4-1)]
    tip=[.10*t*t,-a*1.39-t*(.91 if dog else .29 if lynx else 1.17 if snow else .97),z+.018+(-.72*sin(t*1.65) if dog else -.17*t if lynx else -.47*sin(t*2.9)+.09*t*t if big else -.157*sin(t*3.06)+.36*t*t)]
    blob(last,(.081+.047*sin(t*pi)-.051*t**4 if dog else .108-.031*t**4 if snow or mane else .081-.03*t**3 if big else .058-.031*t**2),.019,tip)
    last=tip
 v,f,_,_=marching_cubes(vol,0,gradient_direction='ascent')
 v=v*step+off
 for quality,n in [('field',4050),('detail',15000)]:
    V,F=fs.simplify(v,f,target_count=n)
    P=[];C=[];W=[]
    def add(pos,key,col):
        x,y,Z=pos
        P.append([x,-y,max(0,Z)])
        C.append([(t/255)**2.2 for t in bytes.fromhex(col)])
        W.append({key:1} if type(key)==str else key)
    def mix(l,r,t):
        t=min(1.,max(0.,t));return {l:1-t,r:t}
    for x,y,Z in V:
        side='R' if x>0 else 'L'
        X=abs(x)
        limb=('Fore' if y>0 else 'Hind')+side
        if y<-a*1.39-.035 and (Z>z*.7 or y< -a-.36):
            t=(-y-a*1.39)*4/(.29 if lynx else 1.17 if snow else .97)
            i=min(2,int(t))
            K=mix('Tail'+str(i),'Tail'+str(i+1),t-i)
        elif y>head-.197 and Z>h-.24:
            K=mix('Head','Ear'+side,(Z-h-.094)*12) if X>.07 else 'Head'
        elif X>.054 and abs(abs(y)-a)<.266 and Z<z+.019:
            if Z<z*.37:K=mix('Foot'+limb,'Shin'+limb,(Z-.088)/.126)
            elif Z<z*.63:K=mix('Shin'+limb,limb,(Z/z-.43)*5)
            else:K=mix(limb,'Chest' if y>0 else 'Body',(Z/z-.65)*2.76)
        elif y>a:K=mix('Chest','Head',(y-a)*3.1+(Z-z)*1.75)
        else:K=mix('Body','Chest',(y+.11)*1.87)
        shade=sin(y*35+sin(Z*8)*1.87+X*6)>.59
        if big:
            c,d={'shere':('f6e8d8','382e32'),'north':('c69360','513728'),'everest':('b8bdc7','454857'),'bagheera':('343244','1e1b28'),'simba':('b2a292','524136')}[name]
            wave=cos(31*y+3*sin(Z*7)+X*7)
            rosette=sin(26*y+sin(21*Z))*cos(31*Z+sin(13*X))+sin(32*X)*.27
            if (wave>.55 if name in ('shere','simba') else .28<abs(rosette)<.67):c=d
            if y<-a-.24 and (cos(32*y)>.1 or lynx):c=d
            if y>head+.122 and Z<h-.025 or X<.107 and Z<z-.09 and y>.46:c='4b4254' if name=='bagheera' else 'fff6e5'
        elif dog:
            c='c28a4d'
            if Z>z+.03+.18*sin(y*5) and y<.38 or y>head+.184 or Z>h+.14:c='302b2a'
            if y>head and Z<h-.035:c='39322f'
            if Z<.21:c='d7ae75'
        elif broad:c='8090a7' if fold else '6b7380'
        elif name=='smoke':c='35323c'
        else:
            c,d=('e28b40','9e4921') if name=='ginger' else ('ba874e','472812') if name=='sherlock' else ('948c83','49423d')
            if y<-.63:shade=sin(y*32)>.25
            elif y>.54:shade=Z>h+.083 and cos(X*78+Z*6)>.58
            elif name=='sherlock':shade=sin(y*32)*cos(Z*34)> .31
            if shade:c=d
            if Z<.125 or y>.489 and Z<h-.11 and X<.107 or y>head+.18 and Z<h-.026:c='fff3de'
        if broad and (y>head+.15 and Z<h-.028 or .5<y<head and Z<h-.13 and X<.105):c='b6c4d6'
        if dog and y>head+.138 and h+.042<Z<h+.092 and .075<X<.164:c='ebbb78'
        if name=='ginger' and Z>h+.06 and y>head and cos(X*91-Z*14)>.64:c='823c20'
        if name=='luna' and y>head and Z>h+.101:c='6d819d'
        if Z<.023 and y>-a-.24:c='5c4045'
        add([x,y,Z],K,c)
    faces=F.tolist()
    def oval(p,r,c,key,tilt=0):
        m=len(P);N=12 if quality=='field' else 20
        for j in range(9):
            u=(j-4)*pi/8
            for i in range(N):
                t=i*2*pi/N
                A,B,D=r[0]*cos(t)*cos(u),r[1]*sin(t)*cos(u),r[2]*sin(u)
                add([p[0]+A,p[1]+B+D*tilt,p[2]+D],key,c)
                if j:
                    q=m+(j-1)*N+i;r0=m+(j-1)*N+(i+1)%N
                    faces.extend([[q,r0,q+N],[r0,r0+N,q+N]])
    for sign,side in [(-1,'L'),(1,'R')]:
        k='Eye'+side
        X,Y,Z=bones[k][0]
        oval([X,Y-.018,Z+.031],[.057,.026,.016],'665449' if dog else '554444' if not fold else '6b7b90','Head')
        oval([X,Y,Z],[.048,.025,.039],'211b21',k)
        oval([X,Y+.009,Z],[.038,.023,.032],'97ba63' if name=='ginger' else '8ebfdf' if snow or name=='shere' else 'b37532',k)
        oval([X,Y+.023,Z],[.019,.011,.029],'150f17',k)
        oval([X-.009,Y+.034,Z+.012],[.009,.004,.009],'fffcf0',k)
        if fold:oval([sign*width*.73,head+.109,h+.123],[.06,.051,.041],'67768e','Ear'+side,-.51)
        if not dog:
            for j in range(3):
                # tapered whisker ribbons
                startWhisker=len(P)
                for k in range(5):
                    t=k/4
                    for e in [-1,1]:
                        add([sign*(.061+t*.213),head+.245-.045*t*t,h-.069+j*.014+t*(j-1)*.056-.016*t*t+e*.0029*(1-.82*t)],'Head','f5eddf')
                    if k:
                        a0=startWhisker+k*2
                        faces.extend([[a0-2,a0-1,a0],[a0,a0-1,a0+1]])
        if not fold and (not big or mane):oval([sign*width*.72,head+.043,h+.202 if not dog else h+.258],[.045,.014,.073 if not dog else .119],'b97869' if not dog else '64403c','Ear'+side,-.22)
    oval([0,head+(.538 if dog else .272),h-(.11 if dog else .047)],[.071,.041,.046] if dog else [.033,.021,.022],'211b23' if dog or broad else 'a4564b','Head')
    if dog:oval([0,head+.33,h-.164],[.081,.159,.048],'393032','Head')
    else:oval([0,head+.194,h-.117],[.083,.058,.035],'f3dfc5' if name not in ('bagheera','smoke') else '413c47','Head')
    Path('build/'+name+quality+'.json').write_text(json.dumps([P,faces,C,W,bones]))
