"""Rebind local donor surfaces to the EVOTAP pose controller. See docs/rc8."""

import bpy as b, bmesh, sys, re, json, math
from math import sin, cos, pi, exp, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from pathlib import Path
import numpy as np

root = Path.cwd()
sys.path.insert(0, str(root / "tools"))
import audit8, export5

args = sys.argv[sys.argv.index("--") + 1 :]
models, _ = audit8.inspect(Path(args[0]))
names = re.findall(
    '"([a-z]+)"',
    (root / "scripts/catalog.gd").read_text().split("const MESH = [")[1].split("]")[0],
)


def smooth(t):
    t = max(0, min(1, t))
    return t * t * (3 - 2 * t)


def fade(v, a, b):
    return smooth((v - a) / (b - a))


def rgb(hex):
    return tuple((v / 255.0) ** 2.2 for v in bytes.fromhex(hex))


def lerp(c, d, t):
    return tuple(x + (y - x) * t for x, y in zip(c, d))


def segments(bm):
    seen = set()
    for v in bm.verts:
        if v in seen:
            continue
        st = [v]
        group = []
        while st:
            u = st.pop()
            if u in seen:
                continue
            seen.add(u)
            group.append(u)
            st.extend(e.other_vert(u) for e in u.link_edges)
        yield group


def make(line, field):
    i, n = map(int, line[:2])
    L, H, W, F, B, S, N, E, Z, X, R, T, U = map(float, line[2:])
    cat = i in [0, 3, 7, 11, 12, 18, 24, 26, 27, 28, 29]
    small = i in [2, 6, 8, 10]
    b.ops.wm.read_factory_settings(use_empty=True)
    b.ops.import_scene.gltf(filepath=str(models[n].resolve()))
    o = max(
        (o for o in b.context.scene.objects if o.type == "MESH"),
        key=lambda o: len(o.data.vertices),
    )
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.transform(o.matrix_world)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=0.00001)
    components = sorted(segments(bm), key=len, reverse=True)
    if n == 7:
        bmesh.ops.delete(
            bm,
            geom=[
                v
                for part in components[1:]
                if len(part) in [80, 58, 16, 12]
                for v in part
            ],
            context="VERTS",
        )
    if n == 3:
        bmesh.ops.delete(
            bm,
            geom=[
                v
                for part in components[1:]
                if sum(v.co.y for v in part) / len(part) > -0.47
                for v in part
            ],
            context="VERTS",
        )
    if n == 10:
        for v in bm.verts:
            x, y, z = v.co
            v.co = ((x - y) * 0.7071, (x + y) * 0.7071, z)
    if n == 1:
        for v in bm.verts:
            x, y, z = v.co
            v.co = (y, -x, z)
    # Recover shared topology across flat-shaded triangles before rounding.
    bmesh.ops.join_triangles(
        bm, faces=list(bm.faces), angle_face_threshold=0.62, angle_shape_threshold=1.38
    )
    bm.to_mesh(o.data)
    bm.free()
    o.modifiers.clear()
    sub = o.modifiers.new("Rounded planes", "SUBSURF")
    sub.levels = (
        (1 if field else 2) if len(o.data.vertices) < 1200 else (0 if field else 1)
    )
    b.context.view_layer.update()
    obj = o.evaluated_get(b.context.evaluated_depsgraph_get())
    mesh = obj.to_mesh()
    coords = np.array([v.co[:] for v in mesh.vertices])
    a = coords.min(0)
    span = np.ptp(coords, axis=0)
    q = (coords - a) / span
    q[:, 0] -= 0.5
    # Retain donor patterns by sampling the original UVs in linear space.
    samples = np.zeros((len(q), 3))
    num = np.zeros(len(q))
    images = {}
    for m in o.data.materials:
        pic = (
            next(
                (
                    nd.image
                    for nd in m.node_tree.nodes
                    if nd.type == "TEX_IMAGE" and nd.image
                ),
                None,
            )
            if m.use_nodes
            else None
        )
        if pic:
            w, h = pic.size
            pixels = np.empty(w * h * 4, dtype=np.float32)
            pic.pixels.foreach_get(pixels)
            images[m.name] = pixels.reshape(h, w, 4)
    for f in mesh.polygons:
        mat = o.data.materials[f.material_index]
        for j in f.loop_indices:
            ix = mesh.loops[j].vertex_index
            col = mat.diffuse_color[:3]
            if mat.name in images and mesh.uv_layers:
                tex = images[mat.name]
                u, v = mesh.uv_layers.active.data[j].uv
                col = tex[
                    int(v * len(tex)) % len(tex), int(u * len(tex[0])) % len(tex[0]), :3
                ]
            samples[ix] += col
            num[ix] += 1
    samples /= np.maximum(num[:, None], 1)
    # Split limb regions by mesh connectivity below the elbows. Crossed feet
    # in the donor rest pose must never receive weights from the other limb.
    offset = (F + B) / 2
    graph = [[] for _ in q]
    for e in mesh.edges:
        l, r = e.vertices
        graph[l].append(r)
        graph[r].append(l)

    def islands(h):
        active = set(np.flatnonzero(q[:, 2] < h))
        while active:
            stack = [active.pop()]
            ids = []
            while stack:
                v = stack.pop()
                ids.append(v)
                for u in graph[v]:
                    if u in active:
                        active.remove(u)
                        stack.append(u)
            if len(ids) > 3:
                yield ids

    legs = {}
    for cut in np.arange(0.75, 0.24, -0.05):
        groups = list(islands(S * cut))
        limbs = []
        for group in groups:
            pts = q[group]
            if pts[:, 2].min() > 0.103:
                continue
            x, y, z = pts.mean(axis=0)
            if y > T + 0.04 or abs(x) < 0.012:
                continue
            limbs.append((group, x, y))
        if len({(x > 0, y > offset) for _, x, y in limbs}) == 4:
            for group, x, y in limbs:
                for v in group:
                    legs[v] = (x, y)
                    if n == 1:
                        q[v, 0] += math.copysign(
                            0.064 * (1 - fade(q[v, 2], 0.1, S * cut)), x
                        )
            break
    print("REGIONS", i, len(legs))

    def point(x, y, z):
        return (x * W, (y - offset) * L, z * H)

    def morph(x, y, z):
        head = fade(y, N + 0.07, N - 0.03) * fade(z, S * 0.85, S + 0.1)
        tail = fade(y, T, 1)
        if i in (0, 12, 18):
            z += 0.065 * fade(y, 0.62, 0.85) * fade(z, 0.63, 0.95)
            x *= 1 + 0.04 * head
            y += 0.085 * tail
            if i == 18:
                x *= 1 + 0.34 * exp(-(((y - 0.24) / 0.11) ** 2)) * fade(z, 0.38, 0.62)
                z += 0.069 * head * fade(z, 0.905, 1)
        if i == 3:
            # Fold the small pinnae forward, broaden the whisker pads, lower the plume.
            folded = fade(z, 0.678, 0.755) * fade(y, 0.30, 0.22)
            z -= 0.056 * folded
            y -= 0.034 * folded
            x *= 1 + 0.13 * head * exp(-(((z - 0.558) / 0.066) ** 2))
            x *= 1 - 0.36 * folded
            z += head * 0.032
            x *= 1 - 0.22 * tail
            z -= 0.15 * tail
        if i in (14, 15):
            z -= fade(z, 0.862, 1.0) * 0.112
            x *= 1 + 0.15 * head
        if i == 10:
            x *= 1 - 0.15 * fade(y, 0.33, 0.15)
            z += 0.07 * fade(y, 0.46, 0.88) + .11 * fade(y,.158,0.)
        if i == 8:
            z *= 1 - 0.20 * fade(y, 0.45, 0.16) * fade(z, 0.62, 1)
            x *= 1 - 0.17 * fade(y, 0.55, 0.13)
        if i == 4:
            x *= 1 + 0.145 * head
            z -= 0.039 * fade(y, 0.23, 0.74) * fade(z, 0.1, 0.51)
            z -= 0.17 * tail
        if i == 15:
            z -= 0.165 * fade(z, 0, 0.39)
            z += 0.085 * head * fade(z, 0.69, 1)
            x *= 1 + 0.19 * head
        if i == 26:
            y -= 0.19 * tail
            z += 0.26 * tail
        if i == 29:
            x *= 1 + 0.31 * tail
        if i == 24:
            x *= 1 - 0.13 * exp(-(((y - 0.5) / 0.14) ** 2))
        if i == 14:
            x *= 1 + 0.13 * head
        return point(x, y, z)

    verts = [morph(*p) for p in q]
    faces = [list(f.vertices) for f in mesh.polygons]
    rig = {}

    def joint(k, p, parent="Body"):
        x, y, z = p
        rig[k] = ((float(x), float(-y), float(z)), parent)

    joint("Body", point(0, B - 0.09, S), None)
    joint("Chest", point(0, F, S), "Body")
    joint("Head", morph(0, N, max(Z - 0.08, S)), "Chest")
    joint("Nose", point(0, 0, Z - 0.07), "Head")
    joint("Seed", point(0, 0.15, 0.25), "Chest")
    for j in range(4):
        t = j / 4
        joint(
            "Tail" + str(j),
            morph(0, T + (1 - T) * t, S + (U - S) * t),
            "Tail" + str(j - 1) if j else "Body",
        )
    for s, sign in [("L", -1), ("R", 1)]:
        joint("Ear" + s, morph(sign * 0.25, N - 0.08, E), "Head")
        joint("Wing" + s, point(sign * 0.18, 0.3, 0.56), "Chest")
        for tag, at in [("Fore", F), ("Hind", B)]:
            k = tag + s
            joint(k, morph(sign * 0.262, at, S), "Body")
            joint(
                "Shin" + k,
                morph(sign * 0.262, at + (0.025 if tag == "Fore" else 0.038), S * 0.48),
                k,
            )
            joint("Foot" + k, morph(sign * 0.262, at, 0.067), "Shin" + k)

    def bind(idx, x, y, z):
        if i == 10 and y > 0.43:
            return {"Tail" + str(min(3, int((y - 0.43) * 7))): 1.0}
        if i == 9 and z < 0.25:
            y = B
        if idx in legs:
            x, y = legs[idx]
        side = "L" if x < 0 else "R"
        if i == 9 and z > 0.24 and abs(x) > 0.28 and y > 0.325 and y < 0.64:
            return {
                "Wing" + side: fade(abs(x), 0.28, 0.45),
                "Body": 1 - fade(abs(x), 0.28, 0.45),
            }
        if y > T and (z > S * 0.76 or y > B + 0.149) and not (i == 9 and z < 0.25):
            t = 3.98 * (y - T) / (1 - T)
            a = int(t)
            k = "Tail" + str(a)
            return {k: t - a, ("Tail" + str(a - 1) if a else "Body"): 1 - t + a}
        if z < S and (
            z < S * 0.49
            or abs(y - (F if y < offset else B)) < (0.183 if small else 0.166)
        ):
            k = ("Fore" if y < offset else "Hind") + side
            t = z / S
            if t < 0.34:
                v = fade(t, 0.15, 0.34)
                return {"Foot" + k: 1 - v, "Shin" + k: v}
            if t < 0.68:
                v = fade(t, 0.34, 0.68)
                return {"Shin" + k: 1 - v, k: v}
            v = fade(t, 0.68, 1)
            return {k: 1 - v, "Body": v}
        if y < N + 0.092:
            ear = fade(z, E - 0.015, E + 0.058) * fade(abs(x), 0.086, 0.20)
            if ear:
                return {"Ear" + side: ear, "Head": 1 - ear}
            v = fade(y, N - 0.072, N + 0.092)
            return {"Chest": v, "Head": 1 - v}
        v = fade(y, F, offset)
        return {"Chest": 1 - v, "Body": v}

    weights = [bind(j, *p) for j, p in enumerate(q)]

    def coat(x, y, z, src):
        u = abs(x)
        white = "fff4e0"
        col = {
            "0": "e07a30",
            "3": "8994a8",
            "4": "bb743c",
            "7": "938b82",
            "11": "302e3a",
            "12": "8692a3",
            "18": "a06642",
            "24": "c99254",
            "26": "c28b56",
            "27": "292734",
            "29": "cdd1d3",
            "28": "f4efe4",
        }.get(str(i))
        if col:
            c = rgb(col)
        else:
            c = tuple(src)
        if i == 4:
            if z > 0.53 + 0.075 * cos(10 * y) and y > 0.24 or y > T and z > 0.42:
                c = rgb("30282a")
            if (
                y < 0.138
                and z < 0.77
                or y < 0.209
                and z > 0.91
                or y < 0.15
                and z > 0.78
                and u < 0.07
            ):
                c = rgb("352c2c")
            if z < 0.18:
                c = rgb("d29b62")
        if i in (2, 8, 6, 10, 14, 15, 20):
            c = rgb(
                {
                    2: "d7974d",
                    8: "a04d27",
                    6: "f7f5ef",
                    10: "a69995",
                    14: "d99a4e",
                    15: "673523",
                    20: "fff7ee",
                }[i]
            )
            if i == 8 and (
                abs(y - 0.44 + 0.03 * sin(x * 11)) < 0.105 or u < 0.118 and y < 0.30
            ):
                c = rgb(white)
            if i == 6 and z > 0.77 and u < 0.26:
                c = rgb("dc9997")
            if i == 15 and z < 0.29:
                c = rgb("ad613b")
        if i in (0, 7, 18):
            dark = rgb("96421e" if i == 0 else "45342c")
            stripe = sin(59 * y + sin(11 * z) * 1.8) if y < T else sin(44 * (z + y))
            if y > 0.28 and (z > 0.35 or y > T) or y < 0.25 and z > Z + 0.025:
                c = lerp(c, dark, fade(stripe, 0.28, 0.8) * 0.89)
            if (
                z < 0.122
                or (y < 0.245 and 0.27 < z < Z - 0.095 and u < 0.24)
                or (y < 0.10 and z < Z - 0.028)
            ):
                c = rgb(white)
        if i == 1:
            c = rgb("c58241" if z > 0.373 else "fbf2df")
            if y < 0.26 and (u < 0.059 or z < 0.846):
                c = rgb("fff1da")
        if i == 5:
            c = rgb("9e633c" if z > 0.28 else "f4e3bf")
            if (
                y > 0.28
                and z > 0.57
                or y < 0.125
                and z < 0.805
                or y < 0.3
                and z > 0.85
                and u > 0.24
            ):
                c = rgb("45322c")
        if i == 9:
            c = rgb("ce3429" if z > 0.51 else "3379a1")
            if z < 0.205 and y < 0.4:
                c = rgb("634032")
            if y < 0.115 and z > 0.754:
                c = rgb("edb856")
        if i == 16:
            c = rgb("553833" if z < 0.36 or z > 0.79 and y > 0.28 else "a3856f")
        if i == 19:
            c = rgb("89786a" if y > 0.22 else "d7cdc0")
            if (
                y < 0.22
                and abs(z - 0.77) < 0.065
                or z < 0.18
                or y > 0.675
                and sin(54 * y) > 0.02
            ):
                c = rgb("332d2b")
        if i == 17:
            c = rgb(
                "ece5dc"
                if z < 0.387 or y < 0.263 and (z < 0.865 or u < 0.064)
                else "4a5159"
            )
        if i == 25:
            c = rgb("7a7874" if z > 0.51 and (y > 0.23 or z > 0.85) else "d9d3c7")
        if i == 23:
            c = rgb("9d572c" if z < 0.154 or y < 0.14 and z < 0.812 else "312c2e")
        if i in (3, 12):
            c = lerp(c, rgb("c8cbd3"), fade(z, 0.77, 0.46) * fade(y, 0.28, 0.06) * 0.57)
        if i in (24, 26, 29, 20):
            wave = (
                sin(y * 53 + cos(z * 24)) + cos(z * 37 + x * 6) + cos(x * 24 + y * 12)
            )
            if i == 20 and y > 0.23 or i != 20 and y > 0.225:
                spots = fade(wave, 0.87, 1.3) * (
                    1 - 0.67 * fade(wave, 1.62, 2.2) if i in [24, 29] else 1
                )
                c = lerp(c, rgb("26222a"), spots)
        if i == 10:
            c = rgb("92847e" if z > 0.274 else "f8eee0")
            if y > 0.448 or z > 0.838 and u > 0.291 and y < 0.19:
                c = rgb("da9e9a")
        if i == 28:
            c = lerp(
                c, rgb("272430"), fade(sin(68 * y + 2 * sin(9 * z + x * 6)), 0.48, 0.88)
            )
        if cat and y < N and z > E and u > 0.23 and u < 0.355:
            c = lerp(c, rgb("c58279"), 0.52)
        return tuple(max(0.004, min(1, float(k))) for k in c)

    colors = [coat(*p, src) for p, src in zip(q, samples)]
    tree = BVHTree.FromPolygons(verts, faces)

    def front(x, z):
        hit = tree.ray_cast(Vector((x, -4, z)), Vector((0, 1, 0)))[0]
        if hit is None or hit.y > 0:
            return None
        return hit.y

    def orb(center, rad, c, key, tilt=0, m=10):
        base = len(verts)
        k = 6 if field else 9
        for j in range(k + 1):
            phi = pi * (j + 0.008) / (k + 0.016)
            for t in range(m):
                theta = t * 2 * pi / m
                dx = rad[0] * sin(phi) * cos(theta)
                dz = rad[2] * cos(phi)
                verts.append(
                    (
                        center[0] + dx * cos(tilt) + dz * sin(tilt),
                        center[1] + rad[1] * sin(phi) * sin(theta),
                        center[2] + dz * cos(tilt) - dx * sin(tilt),
                    )
                )
                colors.append(rgb(c))
                weights.append({key: 1.0})
                if j:
                    a = base + (j - 1) * m + t
                    d = base + (j - 1) * m + (t + 1) % m
                    faces.append([a, d, d + m, a + m])

    if i in (14, 15):
        for sign in (-1, 1):
            orb(
                (
                    W * 0.31 * sign,
                    (0.201 - offset) * L,
                    H * (0.766 if i == 14 else 0.633),
                ),
                (0.098, 0.145, 0.218 if i == 14 else 0.174),
                "bd762e" if i == 14 else "4a281e",
                "Ear" + ("R" if sign == 1 else "L"),
                sign * -0.16,
                m=15,
            )
    if i == 3:
        orb(
            (0, -offset * L + 0.209, 0.645 * H),
            (0.284, 0.243, 0.242),
            "8897ac",
            "Head",
            m=28,
        )
        for sign in (-1, 1):
            orb(
                (0.082 * sign, -offset * L + 0.026, 0.572 * H),
                (0.098, 0.062, 0.066),
                "b7bfcc",
                "Head",
                m=18,
            )
            orb(
                (0.195 * sign, -offset * L + 0.112, 0.748 * H),
                (0.084, 0.080, 0.045),
                "748597",
                "Ear" + ("R" if sign == 1 else "L"),
                sign * 0.42,
                m=14,
            )
    for side, sign in [("L", -1), ("R", 1)]:
        x = sign * X
        z = Z * H
        if i == 15:
            z -= 0.147 * H
        y = front(x, z)
        while y is None and abs(x) > 0.04:
            x *= 0.94
            y = front(x, z)
        if y is None:
            for dz in range(1, 12):
                z -= 0.013 * H
                x = sign * X * 0.86
                y = front(x, z)
                if y is not None:
                    break
            if y is None:
                raise ValueError((i, x, z))
        if i in [21, 23, 11, 26, 27, 29]:
            y += 0.46 * R
        if cat or i == 4:
            y += 0.28 * R
        if i in (1, 5, 6, 9, 10, 14, 15, 16, 17, 19, 20, 21, 22, 23, 25):
            y += 0.19 * R
        if i == 3:
            y = -offset * L - 0.008
        key = "Eye" + side
        joint(key, (x, y, z), "Head")
        iris = (
            "96bd79"
            if i in (0, 7, 24, 11)
            else "e6ad58" if cat else "759bc3" if i == 17 else "925333"
        )
        orb((x, y + 0.12 * R, z), (R * 1.14, R * 0.81, R * 1.19), "352627", key)
        orb((x, y - 0.24 * R, z), (R * 0.95, R * 0.60, R * 0.99), iris, key)
        orb(
            (x, y - 0.66 * R, z),
            (R * (0.52 if cat else 0.73), R * 0.32, R * 0.83),
            "111322",
            key,
        )
        orb(
            (x - 0.27 * R, y - 0.94 * R, z + 0.34 * R),
            (0.214 * R,) * 3,
            "ffffff",
            key,
            m=7,
        )
        if cat and i in (0, 3, 7, 12, 18, 24, 26):
            for j in range(3):
                zz = z - R * (1.9 + 0.38 * j)
                yy = front(0.042 * sign, zz)
                if yy is not None:
                    orb(
                        (sign * 0.176, yy - 0.008, zz),
                        (0.144, 0.003, 0.003),
                        "e8d4b8",
                        "Head",
                        sign * (j - 1) * 0.178,
                        6,
                    )
        if i in (26, 18):
            p = max(
                (v for v in verts if v[0] * sign > 0 and v[1] < -0.23),
                key=lambda p: p[2],
            )
            orb(
                (p[0], p[1], p[2] + 0.035),
                (0.021, 0.017, 0.089),
                "292328",
                "Ear" + side,
                sign * 0.25,
            )
    if i != 9:
        top = min(
            (
                p
                for p in verts
                if abs(p[0]) < 0.048 and p[2] > (0.14 if small else 0.29) * H
            ),
            key=lambda p: p[1],
        )
        if i == 3:
            top = (0, -offset * L - 0.034, 0.598 * H)
        orb(
            (0, top[1], top[2]),
            (R * (1.29 if i == 4 else 0.90), R * 0.66, R * (0.86 if i == 4 else 0.551)),
            "a85049" if cat or small else "201e22",
            "Nose",
        )
    name = names[i]
    dst = root / "build" / (name + ("field" if field else "detail") + ".json")
    dst.write_text(json.dumps((verts, faces, colors, weights, rig)))
    export5.export(name, field)
    print("MADE", i, name, field, len(verts))


for s in (root / "tools/proportions8.txt").read_text().splitlines():
    if not s or s.startswith("#"):
        continue
    line = s.split()
    if args[1:] and line[0] not in args[1:]:
        continue
    for field in [True, False]:
        make(line, field)
