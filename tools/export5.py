"""Blender — rig and export implicit sculptures, reuse only EVOTAP's GLB writer."""
import bpy as b, os,json,sys
from math import *
from mathutils import Vector
from pathlib import Path
out=Path.cwd()
def export(name,field):
    b.ops.wm.read_factory_settings(use_empty=True)
    verts,faces,colors,weights,rig=json.loads((out/'build'/(name+('field' if field else 'detail')+'.json')).read_text())
    rig={k:((x,-y,z),parent) for k,((x,y,z),parent) in rig.items()}
    uv=[(x+y*.6,z+y*.2) for x,y,z in verts]
    mesh = b.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    import bmesh
    bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free();mesh.update()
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
    b.context.preferences.filepaths.save_version=0
    b.ops.wm.save_as_mainfile(filepath=str(out/"art/blender"/(name+".blend")), compress=True)
if __name__=="__main__":
    for key in sys.argv[sys.argv.index('--')+1:]:
        for field in [False,True]:
            export(key,field)
