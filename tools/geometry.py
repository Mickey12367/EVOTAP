import bpy as b, os
from math import *

op = b.ops.object
root = os.getcwd()
font = b.data.fonts.load(root + "/assets/Nunito.ttf")
cream = "fff1cd"
pink = "ff8689"
ink = "291620"
gold = "ffbf0b"


def finish(p, d, c, name="Part", r=0):
    o = b.context.object
    o.name = name
    o.location = p
    if d:
        o.dimensions = d
        op.transform_apply(location=False, rotation=False, scale=True)
    if r:
        m = o.modifiers.new("Round", "BEVEL")
        m.width = r
        m.segments = 3 if r < 0.05 else 5
        o.modifiers.new("Normals", "WEIGHTED_NORMAL")
    for f in o.data.polygons:
        f.use_smooth = True
    mat = b.data.materials.get(c)
    if not mat:
        mat = b.data.materials.new(c)
        mat.diffuse_color = [(v / 255) ** 2.2 for v in bytes.fromhex(c)] + [1]
        mat.roughness = 0.34
        mat.metallic = 0.21 if c in (gold, "ffde37") else 0
    o.data.materials.append(mat)
    return o


def ball(x, y, z, w, h, l, c, n="Part"):
    b.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10)
    return finish((x, y, z), (w, h, l), c, n)


def box(p, d, c, r, n="Part"):
    b.ops.mesh.primitive_cube_add()
    return finish(p, d, c, n, r)


def begin():
    op.select_all(action="SELECT")
    op.delete()


def cyl(x, y, z, r, h, c, edge=0.02, n="Part", steps=48):
    b.ops.mesh.primitive_cylinder_add(vertices=steps, radius=r, depth=h)
    return finish((x, y, z), None, c, n, edge)


def ring(rad, t, z, c, n="Part"):
    b.ops.mesh.primitive_torus_add(
        major_segments=96, minor_segments=10, major_radius=rad, minor_radius=t
    )
    return finish((0, 0, z), None, c, n)


def text(s, p, size, c, n, depth=0.03, edge=0.012):
    b.ops.object.text_add()
    a = b.context.object.data
    a.body = s
    a.font = font
    a.align_x = "CENTER"
    a.align_y = "CENTER"
    a.size = size
    a.extrude = depth
    a.bevel_depth = edge
    a.bevel_resolution = 2
    a.resolution_u = 5
    op.convert(target="MESH")
    return finish(p, None, c, n)


def tube(coords, width, c, n="Part"):
    curve = b.data.curves.new("Stroke", "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 6
    curve.bevel_depth = width
    curve.bevel_resolution = 2
    line = curve.splines.new("BEZIER")
    line.bezier_points.add(len(coords) - 1)
    for pt, p in zip(line.bezier_points, coords):
        pt.co = p
        pt.handle_left_type = "AUTO"
        pt.handle_right_type = "AUTO"
    ob = b.data.objects.new(n, curve)
    b.context.collection.objects.link(ob)
    op.select_all(action="DESELECT")
    ob.select_set(True)
    b.context.view_layer.objects.active = ob
    op.convert(target="MESH")
    finish((0, 0, 0), None, c, n)


def save(n, pivots={}):
    # Join by animation channel and apply bevels in a single pass.
    op.select_all(action="SELECT")
    op.convert(target="MESH")
    groups = {}
    for obj in b.context.scene.objects:
        groups.setdefault(obj.name.split(".")[0], []).append(obj)
    for key, objs in groups.items():
        op.select_all(action="DESELECT")
        for obj in objs:
            obj.select_set(True)
        b.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            op.join()
        obj = objs[0]
        obj.name = key
        op.transform_apply(location=True, rotation=True, scale=True)
        b.context.scene.cursor.location = pivots.get(key, (0, 0, 0))
        op.origin_set(type="ORIGIN_CURSOR")
    b.ops.export_scene.gltf(
        filepath=root + "/assets/" + n + ".glb",
        export_apply=True,
        export_yup=True,
        export_cameras=False,
        export_lights=False,
    )
