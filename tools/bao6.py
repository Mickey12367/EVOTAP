"""Original Bao. Run from project root with blender -b -P tools/bao6.py."""

import bpy as b
from pathlib import Path
from math import sin, cos, pi
from mathutils import Vector, Euler

ROOT = Path.cwd()
BLACK = "252637"
CREAM = "fff1d7"
JADE = "167671"
TRIM = "71d9b3"
GOLD = "ffc05b"
LEATHER = "8f4132"


def design(field):
    b.ops.wm.read_factory_settings(use_empty=True)
    verts, faces, colors, weights, uv = [], [], [], [], []

    def patch(joint, color, surface, n=20, m=12, cyclic=False):
        idx = len(verts)
        n = max(6, int(n * 0.56)) if field else n
        m = max(4, int(m * 0.58)) if field else m
        tint = [(int(color[i : i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]
        for j in range(m if cyclic else m + 1):
            t = j / m
            for i in range(n):
                u = i / n
                verts.append(surface(2 * pi * u, t))
                uv.append((u, t))
                weights.append({joint: 1.0})
                colors.append([v * (0.72 + 0.28 * t) for v in tint] + [1.0])
                if j < m:
                    a = idx + j * n
                    c = idx + ((j + 1) % m if cyclic else j + 1) * n
                    h = (i + 1) % n
                    faces.append((a + i, a + h, c + h, c + i))

    def ball(p, r, color, j="Body", rot=(0, 0, 0), n=18, m=12):
        mat = Euler(rot).to_matrix()

        def f(a, t):
            w = (t - 0.5) * pi
            return Vector(p) + mat @ Vector(
                (r[0] * cos(a) * cos(w), r[1] * sin(a) * cos(w), r[2] * sin(w))
            )

        patch(j, color, f, n, m)

    H = "Head"
    ball((0, 0.02, 0.56), (0.33, 0.31, 0.375), BLACK)
    ball((0, -0.061, 0.511), (0.291, 0.286, 0.294), CREAM)
    # Canvas rucksack, pocket, rolled camp blanket and its straps
    ball((0, 0.313, 0.612), (0.32, 0.19, 0.342), LEATHER)
    ball((0, 0.443, 0.57), (0.24, 0.091, 0.171), "ce693b")
    ball((0, 0.47, 0.619), (0.253, 0.083, 0.096), GOLD)
    ball((0, 0.55, 0.584), (0.038, 0.013, 0.043), LEATHER)
    ball((0, 0.36, 0.867), (0.426, 0.125, 0.119), TRIM)
    for k, j in [(-1, "L"), (1, "R")]:
        ball((k * 0.21, 0.362, 0.862), (0.048, 0.132, 0.126), LEATHER)
        ball((0.166 * k, 0.008, 0.256), (0.14, 0.155, 0.20), BLACK, "Leg" + j)
        ball((0.17 * k, -0.045, 0.111), (0.152, 0.203, 0.111), "343346", "Foot" + j)
        for x in [-0.07, 0, 0.07]:
            ball(
                (k * 0.17 + x, -0.213, 0.089),
                (0.043, 0.034, 0.032),
                "655561",
                "Foot" + j,
                n=10,
                m=6,
            )
        ball(
            (0.34 * k, -0.039, 0.597),
            (0.117, 0.14, 0.236),
            BLACK,
            "Arm" + j,
            (-0.23, -k * 0.21, 0),
        )
        ball((0.324 * k, -0.027, 0.69), (0.134, 0.153, 0.177), JADE, "Arm" + j)
        ball((0.359 * k, -0.067, 0.551), (0.118, 0.15, 0.058), TRIM, "Arm" + j)
    # Raised hood and stitched oval binding
    ball((0, 0.046, 1.08), (0.44, 0.356, 0.395), JADE, H, n=36, m=22)
    ball((0, -0.128, 1.06), (0.381, 0.309, 0.32), CREAM, H, n=34, m=22)

    def rim(a, t):
        w = 0.019 * cos(t * 2 * pi)
        return (
            0.405 * cos(a) + w * cos(a),
            -0.146 - 0.02 * sin(t * 2 * pi),
            1.083 + (0.349 + w) * sin(a),
        )

    patch(H, TRIM, rim, 48, 8, True)
    for k in (-1, 1):
        ball((k * 0.318, -0.003, 1.339), (0.127, 0.099, 0.125), BLACK, H)
        ball((k * 0.325, -0.086, 1.351), (0.077, 0.024, 0.075), "695262", H)
        ball(
            (k * 0.161, -0.394, 1.077),
            (0.096, 0.045, 0.134),
            BLACK,
            H,
            (0, k * 0.46, k * 0.4),
            24,
            16,
        )
        ball((k * 0.14, -0.433, 1.088), (0.054, 0.028, 0.061), "090b1b", H)
        ball((k * 0.136, -0.455, 1.079), (0.037, 0.011, 0.036), "a9602a", H)
        ball((k * 0.135, -0.463, 1.09), (0.027, 0.009, 0.038), "100e1d", H)
        ball(
            (k * 0.14 - 0.013, -0.471, 1.113),
            (0.013, 0.006, 0.014),
            "ffffff",
            H,
            n=10,
            m=8,
        )
        ball((k * 0.053, -0.425, 0.992), (0.085, 0.049, 0.063), "fff9eb", H)
        ball(
            (k * 0.139, -0.381, 1.215),
            (0.049, 0.016, 0.012),
            BLACK,
            H,
            (0, -0.16 * k, 0.3 * k),
        )
    ball((0, -0.474, 1.024), (0.057, 0.025, 0.036), "161225", H)
    ball((0, -0.435, 0.941), (0.044, 0.014, 0.017), BLACK, H)
    ball((0, -0.061, 0.807), (0.412, 0.338, 0.118), "db4225")
    ball((0, -0.075, 0.762), (0.388, 0.318, 0.078), "ff792b", rot=(0, 0.145, 0))
    ball((-0.201, -0.32, 0.619), (0.085, 0.041, 0.203), "f8572b", rot=(0, 0.38, 0))
    ball((-0.14, -0.401, 0.748), (0.069, 0.034, 0.069), GOLD)
    ball((-0.14, -0.43, 0.748), (0.042, 0.014, 0.042), JADE)
    # Bamboo leaves pinned to the hood
    for i in range(3):
        ball(
            (0.257 + 0.062 * i, -0.229, 1.315 - 0.038 * i),
            (0.033, 0.023, 0.082),
            "b0d853",
            H,
            (0, 0.21 + i * 0.48, 0),
        )
    ball((0.265, -0.247, 1.236), (0.046, 0.032, 0.046), GOLD, H)
    mesh = b.data.meshes.new("Bao")
    mesh.from_pydata(verts, [], faces)
    layer = mesh.color_attributes.new(name="Coat", type="FLOAT_COLOR", domain="POINT")
    for d, c in zip(layer.data, colors):
        d.color = c
    layer = mesh.uv_layers.new()
    for loop in mesh.loops:
        layer.data[loop.index].uv = uv[loop.vertex_index]
    for f in mesh.polygons:
        f.use_smooth = True
    obj = b.data.objects.new("Bao", mesh)
    b.context.scene.collection.objects.link(obj)
    mat = b.data.materials.new("Trail")
    mat.use_nodes = True
    nodes = mat.node_tree
    rgb = nodes.nodes.new("ShaderNodeVertexColor")
    rgb.layer_name = "Coat"
    nodes.links.new(rgb.outputs[0], nodes.nodes["Principled BSDF"].inputs["Base Color"])
    mesh.materials.append(mat)
    return obj, weights


def export(obj, weights, field, root=ROOT, private=False):
    data = b.data.armatures.new("Traveller")
    arm = b.data.objects.new("Rig", data)
    b.context.scene.collection.objects.link(arm)
    b.context.view_layer.objects.active = arm
    b.ops.object.mode_set(mode="EDIT")
    joints = {"Body": ((0, 0, 0.43), None), "Head": ((0, -0.105, 0.81), "Body")}
    for k, j in [(-1, "L"), (1, "R")]:
        x = (0.25 if private else 0.166) * k
        joints["Leg" + j] = ((x, 0, 0.351), "Body")
        joints["Foot" + j] = ((x, -0.045, 0.126), "Leg" + j)
        joints["Arm" + j] = ((k * 0.31, -0.04, 0.74), "Body")
    if private:
        joints["Cloak"] = ((0, 0.24, 0.815), "Body")
    for key, (p, parent) in joints.items():
        bone = data.edit_bones.new(key)
        bone.head = p
        bone.tail = Vector(p) + Vector((0, 0, 0.097))
        if parent:
            bone.parent = data.edit_bones[parent]
    b.ops.object.mode_set(mode="OBJECT")
    obj.parent = arm
    obj.modifiers.new("Trail", "ARMATURE").object = arm
    for name in joints:
        obj.vertex_groups.new(name=name)
    for i, w in enumerate(weights):
        assert abs(sum(w.values()) - 1) < 0.00001
        for key, value in w.items():
            if value:
                obj.vertex_groups[key].add([i], value, "REPLACE")
    b.ops.export_scene.gltf(
        filepath=str(root / "assets" / ("bao.glb" if field else "bao_detail.glb")),
        export_animations=False,
        export_vertex_color="ACTIVE",
    )
    if not field:
        for i in range(17):
            t = i * pi / 8
            for bone in arm.pose.bones:
                key = bone.name
                swing = (
                    sin(t)
                    * (0.22 if private else 0.42)
                    * (1 if key.endswith("L") else -1)
                )
                bone.rotation_mode = "XYZ"
                bone.rotation_euler.x = (
                    swing
                    if key.startswith("Leg")
                    else (
                        -swing
                        if key.startswith("Foot")
                        else -0.65 * swing if key.startswith("Arm") else 0
                    )
                )
                bone.rotation_euler.z = 0.15 * cos(t) if key == "Head" else 0
                bone.keyframe_insert("rotation_euler", frame=i + 1)
        b.context.scene.frame_end = 16
        b.ops.file.pack_all()
        b.ops.wm.save_as_mainfile(
            filepath=str(root / "art/blender/bao.blend"), compress=True
        )


if __name__ == "__main__":
    for field in [False, True]:
        export(*design(field), field)
