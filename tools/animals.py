"""Generate skinned pets, working in metres, Blender forward -Y and Z up.
Lofted contours carry a vertex-colour coat. The runtime gait uses these pivots.
"""

import bpy as b, os
from math import *
from mathutils import Vector
from pathlib import Path

out = Path.cwd()


def bone(key, pos, parent=None):
    rig[key] = (pos, parent)


def weight(a, b, t):
    t = min(1.0, max(0.0, t))
    return {a: 1 - t, b: t}


def loft(rings, c, key, along="y", sides=16):
    sides = max(6, round(sides * 0.62)) if field else sides + 4
    start = len(verts)
    for i, (axis, u, v, rx, ry) in enumerate(rings):
        for j in range(sides):
            a = tau * j / sides
            x = u + rx * cos(a)
            y = v + ry * sin(a)
            p = (x, axis, y) if along == "y" else (x, y, axis)
            verts.append(p)
            paint = c(p, i, a) if callable(c) else c
            colors.append(
                tuple((k / 255) ** 2.2 for k in bytes.fromhex(paint)) + (1.0,)
            )
            uv.append((j / sides * 2, i / len(rings) * 2))
            weights.append(key(p) if callable(key) else {key: 1.0})
            if i:
                k = start + i * sides + j
                l = start + i * sides + (j + 1) % sides
                face = [k - sides, l - sides, l, k]
                faces.append(face if along == "z" else face[::-1])
    end = len(verts) - sides
    for start_id, reverse in [(start, along == "z"), (end, along != "z")]:
        face = list(range(start_id, start_id + sides))
        faces.append(face[::-1] if reverse else face)


def egg(x, y, z, w, d, h, c, key="Head", n=12, r=8, shape=1):
    if field:
        r = max(4, r // 2 + 1)
    rows = []
    for i in range(r + 1):
        a = (i / r - 0.5) * 3.11
        f = cos(a) ** shape
        rows.append((z + h * sin(a), x, y, w * f, d * f))
    loft(rows, c, key, "z", n)


def strand(path, r, c, key="Head", sides=6):
    start = len(verts)
    for i, pos in enumerate(path):
        p = Vector(pos)
        dr = Vector(path[min(i + 1, len(path) - 1)]) - Vector(path[max(0, i - 1)])
        d = dr.normalized()
        a = d.cross(
            Vector((0, 0, 1)) if abs(d.z) < 0.87 else Vector((0, 1, 0))
        ).normalized()
        v = d.cross(a)
        for j in range(sides):
            t = tau * j / sides
            pt = p + (a * cos(t) + v * sin(t)) * r * (1 - 0.74 * i / (len(path) - 1))
            verts.append(tuple(pt))
            colors.append(tuple((k / 255) ** 2.2 for k in bytes.fromhex(c)) + (1.0,))
            uv.append((0.0, 0.0))
            weights.append({key: 1.0})
            if i:
                k = start + i * sides + j
                l = start + i * sides + (j + 1) % sides
                faces.append([k - sides, l - sides, l, k])


# rig, three coat pigments, width, axial length, withers, skull, muzzle, tail length and girth
variants={}
for row in """bobik 4 bd8252 ffe6bf 70503f .87 .91 .83 .92 .22 .68 .065
snowball 2 f7f5ea ffffff dbd1cc .87 1.10 1.28 .93 .02 .11 .10
kuzya 0 999798 fcf4ec 454450 1.08 1.05 1.04 1.02 .01 1 .09
semyon 2 be663d fff1cf 492b2b 1.04 1.18 .91 .92 .02 .04 .02
tosha 2 0e9cbf fbd348 183688 .87 1.05 1.15 .90 .01 .36 .05
mouse 2 b4a7a5 fff6ea 604e55 .58 .91 .78 .75 .03 .7 .017
smoke 0 30313e 514852 1b1b25 .89 1.06 1.01 .93 .01 1.11 .067
barsik 3 768698 b1bdc6 4f5964 1.12 1.02 1.06 1.08 .02 .78 .117
bonya 1 de8236 fff2cc 96532c 1.04 .76 1.1 .97 .105 .53 .18
archie 4 dea453 ffd897 c98941 1.06 1.02 .96 1.02 .265 .93 .138
busya 1 723923 c17c4d 3e241e .86 1.24 .86 .88 .315 .58 .046
phil 0 976c4d fff5d3 382b24 .81 1.28 .58 .81 .01 .77 .076
tyson 4 727983 ffffff 343844 .98 .96 1 1 .242 .94 .159
simba 0 b7845b fff3d9 4a362c 1.31 1.08 1.09 1.1 .015 1.13 .171
bandit 3 858483 f0eadd 23242a .98 1.13 1.01 .93 .018 .94 .153
oscar 4 fff7eb fffdf9 231f25 .86 1.05 1.08 .95 .3 .79 .055
bambi 4 c48655 fff1d6 814735 .67 .91 1.29 .83 .192 .17 .08
alice 4 d35820 fff3da 9d361b .74 .96 .89 .92 .269 1.08 .181
rex 4 242329 a9582a 201e22 .78 1 1.14 .84 .38 .26 .045
sherlock 0 d5954c ffd994 4b2d1f .99 1.04 1.08 .94 .01 1.02 .089
thunder 4 89877d eae5d7 484645 1.03 1.09 1.1 1.07 .334 1.02 .142
north 0 c89561 f9eee0 563e2a 1.23 .96 1.16 1.08 .018 .23 .112
bagheera 0 292734 443b44 131721 1.28 1.14 1 1.01 .022 1.15 .083
shere 0 f3ede4 fffaf5 24252d 1.49 1.16 1.06 1.17 .029 1 .099
everest 0 c7c6c1 fffbf4 484752 1.35 1.08 .98 1.05 .026 1.29 .16""".splitlines():
    name, base, *values=row.split()
    variants[name]=(int(base),values[:3],list(map(float,values[3:])))

def animal(id, name):
    global verts, faces, colors, uv, weights, rig
    b.ops.wm.read_factory_settings(use_empty=True)
    verts = []
    faces = []
    colors = []
    uv = []
    weights = []
    rig = {}
    tabby = id == 0
    fold = id == 3
    cat = fold or tabby
    ham = id == 2
    dog = id == 4
    corgi = id == 1
    fur = ["e38336", "e59143", "d9964d", "8898ae", "bb7340"][id]
    pale = ["fff0d6", "fff3db", "fff6e6", "c8d2db", "edb876"][id]
    shadow = ["a94a1e", "ab5728", "995233", "516077", "302930"][id]
    dark = "231925"
    iris = ["8ec652", "83491c", "653b2a", "eea12c", "985525"][id]
    shoulder, rump, length, w = [
        (0.74, 0.717, 1.14, 0.21),
        (0.51, 0.505, 1.32, 0.258),
        (0.34, 0.36, 0.63, 0.304),
        (0.618, 0.623, 1.07, 0.293),
        (0.945, 0.844, 1.4, 0.327),
    ][id]
    neck = -length * 0.42
    hy, hz, hw, hd, hh = [
        (-0.694, 0.984, 0.257, 0.269, 0.235),
        (-0.789, 0.785, 0.246, 0.284, 0.239),
        (-0.327, 0.437, 0.243, 0.233, 0.193),
        (-0.649, 0.906, 0.338, 0.31, 0.283),
        (-0.85, 1.257, 0.276, 0.323, 0.298),
    ][id]
    variant = name in variants
    sx=sy=sz=head=1
    if variant:
        _,(fur,pale,shadow),(sx,sy,sz,head,snout,tail,girth)=variants[name]
        iris={"tyson":"82d3fc","shere":"66c6ec","smoke":"f1b420","bagheera":"b2dd60","everest":"9dc9af"}.get(name,iris)
    # Fit the muzzle plane to the orbit, keep the fold low and wide.
    feline = cat and name not in ("phil","bandit")
    canine = (dog or corgi) and name!="bambi"
    if feline:
        hw *= .932 if fold else .94
        hd *= 1.06
        hh *= .94
        hy -= .027
        hz -= .018
    if canine:
        hw *= 1.045
        hd *= 1.045
        hz -= .045 if dog else .018
    bone("Root", (0, 0, 0))
    bone("Body", (0, 0, shoulder), "Root")
    bone("Chest", (0, neck * 0.5, shoulder), "Body")
    bone("Head", (0, hy + 0.117, hz - hh * 0.48), "Chest")
    bone("Nose", (0, hy - hd, hz - 0.05), "Head")

    def coat(p, i, a):
        x, y, z = p
        if name in ("sherlock","north","everest","bagheera","oscar","bambi") and z>shoulder-.105:
            fleck=sin(29*x+sin(11*y))*cos(y*26+sin(z*22))*cos(17*z+sin(21*x))
            return (pale if name=="bambi" else shadow) if abs(fleck)>.43 else fur
        if name=="shere" and abs(sin(y*21+z*4+sin(z*10)))<.43:return shadow
        if name=="mouse":
            return pale if z<.31 or abs(y+.165+.046*sin(20*x))<.075 else fur
        if name=="oscar":return shadow if cos(y*28+sin(25*z))*cos(x*21+sin(z*16))>.6 else fur
        if name=="archie":return pale if z<shoulder-.19 else fur
        if name=="corgi" and y>.07 and z>shoulder:return "563124"
        if name=="semyon":return shadow if y<-.10 else pale if y<.07 else fur
        if dog and (z > shoulder - 0.06 and y > neck - 0.035 or z > shoulder + 0.15):
            return shadow
        if tabby and i % 3 == 2 and z > shoulder - 0.08 + 0.09 * sin(i * 3):
            return shadow
        if fold and z > shoulder + 0.19:
            return "73869e"
        if z < shoulder - (0.16 if ham else 0.217) or y < neck - 0.139 and not dog:
            return pale
        if ham and i in (4, 5):
            return pale
        return fur

    if ham:
        rows = [
            (-0.438, 0, 0.33, 0.111, 0.149),
            (-0.325, 0, 0.32, 0.27, 0.218),
            (-0.21, 0, 0.327, 0.301, 0.252),
            (-0.11, 0, 0.34, 0.31, 0.262),
            (0, 0, 0.36, 0.312, 0.303),
            (0.096, 0, 0.364, 0.326, 0.319),
            (0.185, 0, 0.361, 0.31, 0.31),
            (0.292, 0, 0.34, 0.259, 0.26),
            (0.377, 0, 0.35, 0.129, 0.15),
            (0.415, 0, 0.35, 0.015, 0.037),
        ]
    else:
        rows = []
        for i in range(19):
            u = i / 18
            a = (u - 0.5) * pi
            y = length * (u * 1.48 - 0.74)
            bulge = (1 - abs(u * 2 - 1) ** 3) ** 0.48 + 0.017
            radius = (
                w
                * bulge
                * (
                    1.01
                    - 0.21 * exp(-(((u - 0.61) / 0.135) ** 2))
                    + 0.13 * exp(-(((u - 0.28) / 0.12) ** 2))
                )
            )
            spine = shoulder * (1 - u) + rump * u
            rows.append(
                (
                    y,
                    0,
                    spine + 0.046 * cos(a * 2.7) + 0.035 * sin(u * 7),
                    radius,
                    bulge
                    * (
                        (0.389 - 0.118 * u)
                        if dog
                        else 0.269 if fold else 0.207 if tabby else 0.234
                    )
                    + 0.055 * cos(a * 2) ** 2,
                )
            )
    if feline or canine:
        # Rib envelope and a rising flank ahead of the pelvis.
        for j,(y,x,z,rx,rz) in enumerate(rows):
            t=y/length
            rib=exp(-((t+.18)/.21)**2)
            flank=exp(-((t-.155)/.121)**2)
            rows[j]=(y,x,z+.032*flank-.021*rib,rx*(1+.075*rib-.048*flank),
                     rz+.033*rib-(.021 if fold else .039)*flank)
    # Rib cage, a vaulted back and a tucked flank. Keep the rodent belly off the floor.
    tuck={"busya":.061,"rex":.126,"alice":.105,"bambi":.11,"oscar":.097,"phil":.072,"bonya":.034}.get(name,.062)
    revised=[]
    for y,x,z,rx,rz in rows:
        loin=exp(-((y-.17)/.23)**2)
        shoulder_bulge=exp(-((y+.34)/.22)**2)
        if ham:
            rz=min(z-.139,rz*.84)
            z+=.032*loin
            rx*=.87 if name=="mouse" else .93
        else:
            rx*=1-.168*loin+.081*shoulder_bulge
            rz+=.019*shoulder_bulge-tuck*.5*loin
            z+=tuck*.5*loin
        revised.append((y,x,z,rx,rz))
    rows=revised
    loft(rows, coat, lambda p: weight("Body", "Chest", 0.45 - p[1] * 1.17), sides=20)
    if not ham:
        loft(
            [
                (shoulder - 0.22, 0, neck, 0.143, 0.163),
                (shoulder - 0.092, 0, neck, w * 0.931, 0.28),
                (shoulder + 0.065, 0, neck, w * 1.064, 0.258),
                (hz - 0.178, 0, hy + 0.111, w * 0.895, 0.217),
                (hz - 0.039, 0, hy + 0.059, w * 0.77, 0.195),
            ],
            lambda p, i, a: (
                pale if sin(a) < -0.45 else shadow if dog and sin(a) > 0.27 else fur
            ),
            "Chest",
            "z",
            20,
        )
        egg(0, neck - 0.184, shoulder + 0.024, w * 0.725, 0.118, 0.24, pale, "Chest")

    def face(p, i, a):
        x, y, z = p
        if name in ("bandit","phil") and hz-.06<z<hz+.09 and abs(x)>.045:return shadow
        if name=="tyson" and y<hy and (abs(x)>.046 or z<hz):return pale
        if name in ("oscar","bambi","archie"):return pale if z<hz-.085 else fur
        if name=="rex" and z<hz-.11:return pale
        if name=="everest" and abs(cos(27*x)*sin(39*z))>.68:return shadow
        if dog and z > hz + 0.135:
            return shadow
        if tabby and i >= 7 and (abs(x) < 0.03 or abs(abs(x) - 0.098) < 0.026):
            return shadow
        if (corgi and abs(x) < 0.057) or z < hz - hh * 0.58:
            return pale
        return fur

    # Jaw, cheeks, orbit, brow and crown. Offset jaw towards the muzzle.
    skull = []
    for z, breadth, depth, offset in [
        (-1, 0.16, 0.29, -0.28),
        (-0.86, 0.52, 0.67, -0.23),
        (-0.64, 0.76, 0.88, -0.11),
        (-0.43, 0.95, 0.97, -0.04),
        (-0.18, 1, 1, 0),
        (0.04, 0.97, 0.99, 0.02),
        (0.22, 0.945, 0.98, 0.04),
        (0.37, 0.95, 0.99, 0.05),
        (0.58, 0.88, 0.92, 0.07),
        (0.78, 0.69, 0.76, 0.07),
        (0.93, 0.44, 0.49, 0.09),
        (1, 0.09, 0.13, 0.09),
    ]:
        cheek = 1 + (0.09 if fold or ham else -0.115 if dog or corgi else -0.045) * exp(
            -(((z + 0.39) / 0.33) ** 2)
        )
        skull.append(
            (hz + hh * z, 0, hy + hd * offset, hw * breadth * cheek, hd * depth)
        )
    if ham:
        skull=[(z,x,y-.045*max(0.,(hz-z)/hh),rx*.88,ry*.944) for z,x,y,rx,ry in skull]
    if canine:
        skull=[(z,x,y,rx*(.91 if name in ("rex","alice","busya") else .97),ry) for z,x,y,rx,ry in skull]
    start_skull=len(verts)
    loft(skull, face, "Head", "z", 30 if feline or canine else 24)
    if feline or canine:
        # Local orbital hollows, masseter, forward brow and a continuous nasal bridge.
        for j in range(start_skull,len(verts)):
            x,y,z=verts[j]
            a,brow=abs(x)/hw,(z-hz)/hh
            forward=max(0,(hy-y)/hd)
            socket=exp(-((a-.47)/.242)**2-((brow-.063)/.22)**2)
            ridge=exp(-((a-.46)/.34)**2-((brow-.305)/.17)**2)
            bridge=exp(-(a/.255)**2-((brow+.19)/.38)**2)
            cheek=exp(-((brow+.285)/.28)**2)
            verts[j]=(x*(1+.057*cheek),y+forward*(.018*socket-.025*ridge-.047*bridge),z)

    # Shoulder volume now follows the scapula loft instead of a fixed cap.
    muzzle = 0.335 if dog else 0.196 if corgi else 0.011
    if variant:muzzle=snout
    if canine: muzzle*=.965 if dog else 1.1
    if name=="bambi":muzzle=.128
    nose_y = hy - hd - muzzle - 0.076
    nz = hz - hh * (0.258 if ham else 0.215)
    for sign, side in [(-1, "L"), (1, "R")]:
        ear = "Ear" + side
        x = sign * hw * 0.672
        bone(ear, (x, hy, hz + hh * 0.549), "Head")
        if name=="bambi":
            for inner in [False, True]:
                loft([(hz+.11+.30*t,x*(.81+1.6*t),hy+.07*t-(.038 if inner else 0),(.085 if inner else .116)*f,(.021 if inner else .061)*f) for t,f in [(0,.25),(.4,1),(.67,.92),(.9,.48),(1,.05)]],pale if inner else fur,ear,"z")
        elif name in ("bobik","archie","oscar","busya"):
            drop=.48 if name=="busya" else .384 if name=="archie" else .28
            loft([(hz-drop,x*1.52,hy,.016,.027),(hz-drop*.78,x*1.64,hy,.06,.134),(hz,x*1.55,hy,.089,.147),(hz+.16,x*1.26,hy,.059,.11),(hz+.185,x,hy,.014,.026)],shadow,ear,"z")
        elif name=="snowball":
            for inner in [False,True]:
                loft([(hz+.11+.67*t,x*(.81+t),hy+.23*t-(.038 if inner else 0),(.059 if inner else .092)*f,(.022 if inner else .056)*f) for t,f in [(0,.45),(.4,1),(.72,.93),(.9,.6),(1,.025)]],"f5b2b4" if inner else fur,ear,"z")
        elif name in ("shere","bagheera","everest","bandit","phil","mouse"):
            egg(x,hy,hz+.184,.114,.051,.121,shadow,ear)
            egg(x,hy-.022,hz+.185,.083,.045,.089,"ce9f92" if name=="mouse" else pale,ear)
        elif ham:
            egg(x, hy + 0.041, hz + 0.191, 0.077, 0.042, 0.084, "ac6542", ear)
            egg(x, hy - 0.002, hz + 0.194, 0.054, 0.024, 0.059, "eea39e", ear)
            egg(sign * 0.142, hy - 0.103, hz - 0.071, 0.134, 0.138, 0.124, pale)
        elif fold and not variant:
            loft(
                [
                    (hz + 0.134, x, hy - 0.206, 0.038, 0.058),
                    (hz + 0.183, x, hy - 0.172, 0.115, 0.115),
                    (hz + 0.243, x, hy - 0.081, 0.13, 0.137),
                    (hz + 0.305, x * 0.89, hy - 0.056, 0.094, 0.084),
                    (hz + 0.331, x * 0.85, hy - 0.041, 0.037, 0.048),
                ],
                lambda p, i, a: "52657f" if i <= 1 else "7789a1",
                ear,
                "z",
            )
        else:
            if name in ("north","simba"):
                strand([(x,hy,hz+.204),(x*1.34,hy,hz+.355),(x*1.38,hy+.046,hz+.49)],.026,shadow,ear)
            eh = .19 if name in ("barsik","bonya") else .353 if dog else 0.31 if corgi else 0.209
            for inside in [False, True]:
                base = hz + hh * 0.595
                offset = 0.074 if inside else 0
                ex = 0.127 if corgi else 0.112
                erows = []
                for u, f in [
                    (0, 0.72),
                    (0.23, 1.0),
                    (0.44, 0.91),
                    (0.77, 0.51),
                    (0.96, 0.237),
                    (1, 0.053),
                ]:
                    a = u * 0.74 + 0.134 if inside else u
                    erows.append(
                        (
                            base + eh * a,
                            x + sign * 0.09 * a,
                            hy + 0.05 * a - offset,
                            ex * f * (0.65 if inside else 1),
                            (0.029 if inside else 0.106) * f,
                        )
                    )
                loft(
                    erows,
                    (
                        ("82504e" if dog else "f59b8c")
                        if inside
                        else shadow if dog else fur
                    ),
                    ear,
                    "z",
                )
        eye = "Eye" + side
        ex = sign * hw * (0.55 if ham else .60 if name=="bambi" else 0.456)
        ey = hy - hd * (.78 if name=="bambi" else .914 if name in ("archie","oscar") else .864)
        ez = hz + hh * 0.061
        if feline or canine: ey+=.009
        bone(eye, (ex, ey, ez), "Head")
        rad = 0.029 if ham else 0.049 if fold else 0.043 if dog or corgi else 0.039
        if feline or canine:
            # Tapered palpebral opening and contrasting lower rim.
            strand([(ex+rad*t,ey-.009+.012*t*t,ez+rad*(-.76+.28*t*t+.13*sign*t))
                    for t in (-1,-.55,0,.55,1)],.0045,shadow,eye)
            if name in ("shepherd","rex","tyson","bobik"):
                egg(ex*1.12,ey+.019,ez+.063,.047,.021,.022,pale)
        strand([(ex+rad*t,ey-.009,ez+rad*(.87-.42*t*t)) for t in (-1,-.55,0,.55,1)],.006,shadow,eye)
        egg(ex, ey, ez, rad * 1.16, 0.024, rad * 0.94, dark, eye)
        egg(ex, ey - 0.014, ez, rad, 0.017, rad * 0.86, iris, eye)
        egg(
            ex - sign * 0.006,
            ey - 0.026,
            ez + 0.007,
            rad * (0.58 if cat else 0.827),
            0.011,
            rad * 0.747,
            "1d1620",
            eye,
        )
        egg(
            ex - 0.011, ey - 0.037, ez + 0.012, 0.007, 0.004, 0.007, "fffefa", eye, 8, 6
        )
        if cat or ham:
            egg(
                sign * hw * 0.184,
                hy - hd + 0.003,
                nz - 0.035,
                hw * 0.304,
                0.087,
                hh * 0.258,
                pale,
            )
            for k in range(3):
                egg(
                    sign * (0.069 + 0.018 * (k % 2)),
                    hy - hd - 0.079,
                    nz - 0.015 - k * 0.021,
                    0.007,
                    0.006,
                    0.007,
                    "a46a56",
                    "Head",
                    6,
                    4,
                )
                whisker_x = sign * hw * 0.345
                strand(
                    [
                        (whisker_x, hy - hd - 0.05, nz - 0.025 - 0.023 * k),
                        (whisker_x * 2.2, hy - hd - 0.052, nz - 0.031 * k),
                        (whisker_x * 3.67, hy - hd + 0.023, nz + 0.046 - 0.054 * k),
                    ],
                    0.003,
                    "ffefda",
                )
    if cat or ham:
        loft(
            [
                (nose_y + 0.007, 0, nz - 0.012, 0.028, 0.022),
                (hy - hd - 0.043, 0, nz - 0.008, 0.056, 0.052),
                (hy - hd + 0.032, 0, nz + 0.012, 0.082, 0.084),
                (hy - hd + 0.089, 0, hz, 0.09, 0.121),
            ],
            fur,
            "Head",
        )
    if corgi or dog:
        loft(
            [
                (nose_y + 0.021, 0, nz - 0.039, 0.108, 0.073),
                (nose_y + 0.113, 0, nz - 0.035, 0.133, 0.095),
                (hy - 0.246, 0, nz - 0.029, 0.187, 0.145),
                (hy - 0.115, 0, hz - 0.069, 0.212, 0.176),
            ],
            (fur if name in ("bambi","archie","oscar") else pale if name in ("alice","thunder","tyson","rex") else shadow if dog else pale),
            "Head",
        )
        if name!="bambi":egg(0, nose_y + 0.178, nz - 0.149, 0.112, 0.147, 0.058, dark)
        bone("Tongue", (0, nose_y + 0.041, nz - 0.143), "Head")
        if name!="bambi":egg(0, nose_y + 0.072, nz - 0.174, 0.054, 0.044, 0.066, "fc797d", "Tongue")
    egg(
        0,
        nose_y,
        nz,
        0.035 if cat or ham else 0.079,
        0.031 if cat or ham else 0.057,
        0.026 if cat or ham else 0.06,
        "a04e43" if cat or ham else dark,
        "Nose",
    )
    if canine or feline:
        for sign in (-1,1):
            egg(sign*(.038 if canine else .016),nose_y-(.048 if canine else .027),
                nz+.002,.014 if canine else .005,.009 if canine else .004,.011 if canine else .004,
                "130f17" if canine else "713832","Nose",8,5)
    if name in ("shere","everest","bagheera","north","sherlock","simba"):
        for side in (-1,1):
            egg(side*.077,hy-hd-.015,nz-.032,.086,.084,.067,pale)
    if ham:
        bone("Seed", (0, hy - 0.226, 0.237), "Chest")
        egg(0, hy - 0.226, 0.237, 0.036, 0.038, 0.077, "855224", "Seed")
    for front in (True, False):
        h = shoulder if front else rump
        z = h * 0.93
        y = neck * 0.88 if front else length * 0.39
        for sign, side in [(-1, "L"), (1, "R")]:
            # Joint centres follow the rib cage; keep feet below shoulders.
            x = sign * w * ((.675 if front else .745) if tabby else
                            (.57 if front else .68) if ham else
                            (.60 if front else .69) if fold else (.625 if front else .705))
            key = ("Fore" if front else "Hind") + side
            shin = "Shin" + key
            foot = "Foot" + key
            bone(key, (x, y, z), "Chest" if front else "Body")
            k = 0.066 if front else -0.117 if dog else -0.083
            bone(shin, (x, y + k, z * 0.51), key)
            bone(foot, (x, y, 0.071), shin)
            r = .036 if ham else .059 if tabby else .076 if cat else .081 if corgi else .088
            if name in ("bambi","alice","rex","oscar"): r *= .80
            if name in ("shere","north","everest","snowball"): r *= 1.09
            if name=="bambi": k *= .87

            if ham:
                x*=.94
                r*=1.24 if name=="snowball" and not front else 1.01
            if canine:
                k*=1.12
            def limb(p):
                f = p[2] / z
                if f < 0.26:
                    return weight(foot, shin, (f - 0.1) * 7)
                if f > 0.65:
                    u = min(1.0, (f - 0.65) / 0.49)
                    return weight(
                        key, "Chest" if front else "Body", u * u * (3 - 2 * u)
                    )
                return weight(shin, key, (f - 0.394) * 4.3)

            profile = [
                (0.063, 0, 0.65),
                (0.139, 0.009, 0.85), (0.215, 0.016, 0.714),
                (0.334, 0.023 if front else 0.125 if dog else 0.082, 0.84),
                (0.516, k, 1.13),
                (0.67, k, 1.29 if front else 1.86),
                (0.863, 0, 1.61 if front else 2.06),
                (1.0, 0, 1.39),
                (1.174, 0, 0.53),
            ]
            if not ham:
                # Round the scapula and thigh into the parent volume.
                profile[4:] = [
                    (0.63, k, 1.26 if front else 1.67),
                    (0.742, k * 0.69, 1.48 if front else 1.93),
                    (0.84, k * 0.29, 1.61 if front else 2.01),
                    (0.914, 0, 1.585 if front else 1.927),
                    (1.01, 0, 1.33 if front else 1.59),
                    (1.088, 0, 0.98),
                    (1.151, 0, 0.54),
                    (1.182, 0, 0.14),
                ]
            if ham:
                profile=[(.09,0,.68),(.21,.02,.72),(.32,.08,.91),(.45,-.04 if not front else .053,1.21),(.68,-.08 if not front else .05,1.61),(.89,0,1.34),(1,0,.65)]
            else:
                profile=[(f,dy*(1.16 if not front else .95),radius*(.89 if f<.4 else .94)) for f,dy,radius in profile]
                profile.insert(2,(.182,.013 if front else .06,.82))
            if feline or canine:
                # Carpus, elbow and greater trochanter; no long flat span across the hock.
                profile[5:5]=[(.398,.035 if front else (.116 if dog else .076),.81),
                              (.474,.054 if front else .023,.92),
                              (.552,k*.92,1.14 if front else 1.51)]
                profile=[(f,dy+.047*exp(-((f-1.04)/.142)**2) if front else dy,
                          rad*(1+.123*exp(-((f-.89)/.181)**2) if front else 1-.09*exp(-((f-.54)/.13)**2)))
                         for f,dy,rad in profile]
            loft(
                [
                    (
                        f * z,
                        x,
                        y + dy * (0.44 if ham else 1.0),
                        r * radius * (1 if f < .55 else .89),
                        r * radius * (1.07 if front else 1.25),
                    )
                    for f, dy, radius in profile
                ],
                lambda p, i, a: (
                    ("ffc2ad" if ham else pale)
                    if i < 3
                    else shadow if dog and p[2] > shoulder - .065 and name not in ("oscar","bambi","archie") else fur
                ),
                limb,
                "z",
                16 if tabby else 12,
            )
            hoof = name=="bambi"
            toe = "433430" if hoof else "ffb599" if ham and name!="snowball" else pale
            long = 1.74 if name=="snowball" and not front else 1.
            pad = .035 if ham else .057 if cat or corgi else .063
            egg(x,y-.019*long,pad,r*.94,r*1.29*long,pad,toe,foot)
            if hoof:
                for half in [-1,1]:
                    loft([(0,x+half*r*.46,y-.069,r*.42,.067),(.055,x+half*r*.44,y-.055,r*.45,.072),(.119,x+half*r*.25,y+.005,r*.32,.032)],toe,foot,"z",9)
            digits = 2 if hoof else 4 if ham or name=="bandit" else 3
            depth=min(.037,r*.428)
            for j in range(digits):
                dx=j-(digits-1)/2
                egg(x+dx*r*(.84 if hoof else 1.76/digits),
                    y-.019-long*r*(1.34-.18*abs(dx)),depth,
                    r*(.413 if hoof else 1.07/digits),r*(1.05 if ham else .66)*long,
                    depth,toe,foot,8,5)
            if not hoof:
                egg(x,y-.037,.012,r*.72,r*.78,.011,"794b49",foot,8,4)
    tl = 0.119 if ham else 0.337 if corgi else 0.91 if dog else 0.935
    tr = 0.044 if ham else 0.137 if corgi or fold else 0.105 if dog else 0.075
    if variant:tl,tr=tail,girth
    start = length * 0.547

    def tail_pos(t):
        return (
            0,
            start + tl * t,
            rump + (.48*t if name in ("tyson","bonya") else -.21*t if name=="mouse" else 0)
            + (
                0.053
                if ham
                else (
                    -0.61 * sin(t * 1.72) if dog and name not in ("tyson","bambi","rex") else 0.37 * t * t - 0.112 * sin(t * pi)
                )
            ),
        )

    for j in range(4):
        bone("Tail" + str(j), tail_pos(j / 4), "Body" if not j else "Tail" + str(j - 1))

    def tail_skin(p):
        t = min(2.999, max(0.0, (p[1] - start) / tl * 4 - 0.44))
        return weight("Tail" + str(int(t)), "Tail" + str(int(t) + 1), t % 1)

    rings = []
    for i in range(19):
        t = i / 18
        _, y, z = tail_pos(t)
        r = tr * (1 + 0.11 * sin(t * pi)) * sqrt(max(0.001, 1 - t**8))
        rings.append((y, 0, z, r, r))
    loft(
        rings,
        lambda p, i, a: (
            shadow
            if name=="bandit" and i%6<3 or tabby and i % 4 in [1, 2] or dog and i < 14
            else pale if i > 14 else fur
        ),
        tail_skin,
        sides=12,
    )
    if name in ("simba","north","bonya","thunder","shere"):
        for side in (-1,1):
            for j in range(5):
                x=side*hw*(.75+j*.063)
                loft([(hz-.37+j*.054,x*1.29,hy+.03,.008,.01),(hz-.14+j*.04,x*.86,hy+.033,.107,.18),(hz+.017+j*.03,x*.77,hy+.028,.075,.09)],pale if j<2 else fur,"Head","z",9)
    if name=="bonya":
        for j in range(16):
            t=tau*j/16
            egg(.237*cos(t),neck+.137*sin(t),shoulder+.127+.11*sin(t),.086,.145,.182,fur if j<8 else pale,"Chest")
    if name=="tosha":
        verts.clear();weights.clear();uv.clear();colors.clear();faces.clear()
        egg(0,.01,.424,.195,.211,.321,pale,"Body",20,14)
        egg(0,-.116,.748,.20,.19,.21,fur,"Head",18,12)
        loft([(.54,0,-.325,.008,.012),(.642,0,-.334,.096,.105),(.742,0,-.287,.124,.119),(.794,0,-.24,.068,.084)],"302a34","Nose","z")
        for side,sign in [("L",-1),("R",1)]:
            egg(sign*.137,-.239,.772,.069,.061,.084,"fffaf1")
            egg(sign*.155,-.282,.786,.028,.026,.032,dark,"Eye"+side)
            bone("Wing"+side,(.171*sign,.02,.59),"Chest")
            for j in range(7):
                x=sign*(.134+.018*j)
                loft([(.12,x,.36+.029*j,.008,.01),(.32,x,.206+.024*j,.042,.082),(.531,x,.014,.028,.052)],"234bbb" if j<4 else "118fbe","Wing"+side,"z",8)
            for j in range(5):
                egg((.184+j*.009)*sign,.049+.044*j,.49-.027*j,.052,.125,.212,fur if j<3 else shadow,"Wing"+side)
            egg(sign*.084,.02,.101,.038,.045,.117,"64504c","Hind"+side)
            for j in (-1,1):
                for direction in (-1,1):
                    strand([(.084*sign,.02,.05),(.084*sign+.026*j,.02+.062*direction,.023),(.084*sign+.043*j,.02+.103*direction,.016)],.015,"514150","FootHind"+side)
        for j in [-1,0,1]:egg(.047*j,.332,.243,.049,.289,.076,shadow,"Tail0")
    if name=="tosha":
        for j in range(-2,3):
            loft([(.079,.03*j,.762-.046*abs(j),.007,.019),(.169,.037*j,.541,.026,.067),(.327,.041*j,.15,.043,.082)],shadow if j%2 else fur,"Tail0","z",9)
        for side,sign in [("L",-1),("R",1)]:
            bone("Eye"+side,(sign*.155,-.282,.786),"Head")
            bone("Hind"+side,(sign*.084,.02,.19),"Body")
            bone("FootHind"+side,(sign*.084,.02,.051),"Hind"+side)
        bone("Head",(0,-.116,.69),"Body")
        bone("Tail0",(0,.14,.31),"Body")
    def morph(p):
        x,y,z=p
        u=min(1.,max(0.,(hz-z+.09)/.34)) if y>hy+.12 else 0.
        if z<.14:u=1
        if name=="tosha":u=1
        factor=head*(1-u)+sx*u
        return (x*factor,y*sy+(y-hy)*(head-sy)*(1-u) if y<hy else y*sy,z*sz)
    if variant:
        verts[:]=list(map(morph,verts))
        for key,(p,parent) in list(rig.items()):rig[key]=(morph(p),parent)
    if name=="bambi":
        # Extend the throat into the head and taper the bridge below the brow.
        for j,(x,y,z) in enumerate(verts):
            if weights[j].get("Head") and y<-1.08 and z<hz:
                verts[j]=(x*(1-.26*min(1,(-y-1.08)/.25)),y,z)
    # Small scale ambient pigments, lighter tips and dark roots
    for j,(x,y,z) in enumerate(verts):
        key=max(weights[j],key=weights[j].get)
        if key in ("Body","Chest","Head"):
            shade=.94+.055*sin(69*y+sin(21*z)+x*37)*cos(z*61)+.055*cos(29*x-36*z)
            colors[j]=tuple(min(1,v*shade) for v in colors[j][:3])+(1.,)
    mesh = b.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = b.data.objects.new(name, mesh)
    scene = b.context.scene
    scene.collection.objects.link(obj)
    for f in mesh.polygons:
        f.use_smooth = True
    attr = mesh.color_attributes.new(name="Coat", type="FLOAT_COLOR", domain="POINT")
    from mathutils.bvhtree import BVHTree

    tree = BVHTree.FromPolygons(verts, faces)
    rays = [
        Vector((cos(i * 2.4), sin(i * 2.4), (i % 7 - 3) * 0.48)).normalized()
        for i in range(18)
    ]
    for i, c in enumerate(colors):
        v = mesh.vertices[i]
        start = v.co + v.normal * 0.003
        hits = sum(
            1
            for ray in rays
            if v.normal.dot(ray) > 0.1
            and tree.ray_cast(start, ray, 0.145)[0] is not None
        )
        attr.data[i].color = tuple(k * (1 - 0.067 * hits) for k in c[:3]) + (1.0,)
    coords = mesh.uv_layers.new(name="FurUV")
    for loop in mesh.loops:
        coords.data[loop.index].uv = uv[loop.vertex_index]
    mat = b.data.materials.new(name + " coat")
    mat.use_nodes = True
    nt = mat.node_tree
    rgb = nt.nodes.new("ShaderNodeVertexColor")
    rgb.layer_name = "Coat"
    nt.links.new(rgb.outputs[0], nt.nodes["Principled BSDF"].inputs["Base Color"])
    mesh.materials.append(mat)
    data = b.data.armatures.new("Anatomy")
    arm = b.data.objects.new("Rig", data)
    scene.collection.objects.link(arm)
    b.context.view_layer.objects.active = arm
    b.ops.object.mode_set(mode="EDIT")
    for key, (p, parent) in rig.items():
        joint = data.edit_bones.new(key)
        joint.head = p
        joint.tail = Vector(p) + Vector((0, 0, 0.093))
        if parent:
            joint.parent = data.edit_bones[parent]
    b.ops.object.mode_set(mode="OBJECT")
    obj.parent = arm
    obj.modifiers.new("Skin", "ARMATURE").object = arm
    for key in rig:
        obj.vertex_groups.new(name=key)
    for i, groups in enumerate(weights):
        for key, value in groups.items():
            if value:
                obj.vertex_groups[key].add([i], value, "REPLACE")
    b.ops.export_scene.gltf(
        filepath=str(out / "assets" / (name + ("" if field else "_detail") + ".glb")),
        export_animations=False,
        export_yup=True,
        export_vertex_color="ACTIVE",
    )
    if field:
        return
    for motion in ["Walk", "Look", "Groom", "Rest"]:
        arm.animation_data_create()
        arm.animation_data.action = b.data.actions.new(name + "_" + motion)
        arm.animation_data.action.use_fake_user = True
        for k in range(9):
            phase = k * pi / 4
            for joint in arm.pose.bones:
                key = joint.name
                joint.rotation_mode = "XYZ"
                ang = (0, 0, 0)
                if motion == "Walk" and key.startswith(("Fore", "Hind")):
                    ang = (
                        0.38 * sin(phase) * (1 if key in ["ForeL", "HindR"] else -1),
                        0,
                        0,
                    )
                if key == "Head":
                    ang = (
                        0.19 * sin(phase) if motion == "Groom" else 0,
                        0,
                        0.28 * sin(phase) if motion == "Look" else 0,
                    )
                if key.startswith("Tail"):
                    ang = (0, 0, 0.13 * sin(phase))
                joint.rotation_euler = ang
                joint.keyframe_insert("rotation_euler", frame=1 + k * 4)
            arm.pose.bones["Body"].location = (
                0,
                -0.17 * (1 - cos(phase)) if motion == "Rest" else 0,
                0,
            )
            arm.pose.bones["Body"].keyframe_insert("location", frame=1 + k * 4)
        arm.animation_data.action = None
    scene.frame_end = 33
    b.ops.wm.save_as_mainfile(
        filepath=str(out / "art/blender" / (name + ".blend")), compress=True
    )


for i, key in enumerate(["ginger", "corgi", "chip", "luna", "shepherd"]):
    if "--only" in os.sys.argv and key not in os.sys.argv:continue
    if "--variants" in os.sys.argv:continue
    if "--ginger-only" in os.sys.argv and i:
        continue
    for field in [False, True]:
        animal(i, key)

if "--ginger-only" not in os.sys.argv:
    for key,(i,_,_) in variants.items():
        if "--only" in os.sys.argv and key not in os.sys.argv:continue
        for field in [False,True]:
            animal(i,key)
