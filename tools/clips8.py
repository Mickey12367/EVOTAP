"""Sample the local donor armatures in Blender 4.3, without exporting their actions."""
import bpy
import sys
import math
import csv
from pathlib import Path

src = Path(sys.argv[sys.argv.index("--") + 1])
rows = []
for number, count in [(1, 1), (3, 22)]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path = next(src.glob(f"{number:02d}_*.glb"))
    bpy.ops.import_scene.gltf(filepath=str(path.resolve()))
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    anim = rig.animation_data_create()
    anim.use_nla = False
    scene = bpy.context.scene
    assert len(bpy.data.actions) == count
    for action in list(bpy.data.actions):
        anim.action = action
        start, end = action.frame_range
        poses = set()
        for i in range(17):
            t = start + (end - start) * i / 16
            scene.frame_set(math.floor(t), subframe=t - math.floor(t))
            pose = tuple(round(v, 5) for bone in rig.pose.bones for r in bone.matrix for v in r)
            assert all(math.isfinite(v) for v in pose)
            poses.add(pose)
        rows.append([number, action.name, len(rig.pose.bones), start, end, len(poses)])
with open("docs/rc8/samples.csv", "w") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["source", "action", "bones", "start", "end", "unique_of_17"])
    w.writerows(rows)
