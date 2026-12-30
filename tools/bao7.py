"""blender -b -P tools/bao7.py -- /path/to/EVOTAP-Panda.glb (CC0 task documented in docs/rc7)."""

import bpy as b, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from bao6 import export

root = Path.cwd()
source = Path(sys.argv[-1]).resolve()
import hashlib

assert (
    hashlib.sha256(source.read_bytes()).hexdigest()
    == "e6c116291ff655117fd646151545f7af1a7ea3d837de7a23b2cadce09853c826"
)
for lod in [False, True]:
    b.ops.wm.read_factory_settings(use_empty=True)
    b.ops.import_scene.gltf(filepath=str(source))
    o = b.context.scene.objects[0]
    b.context.view_layer.objects.active = o
    if lod:
        import bmesh

        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.000001)
        bm.to_mesh(o.data)
        bm.free()
        dec = o.modifiers.new("Field", "DECIMATE")
        dec.ratio = 0.52
        b.ops.object.modifier_apply(modifier=dec.name)

    def ramp(x, a, b):
        t = min(max((x - a) / (b - a), 0), 1)
        return t * t * (3 - 2 * t)

    weights = []
    for p in o.data.vertices:
        p.co.z += 0.747014
        x, y, z = p.co
        side = "L" if x < 0 else "R"
        x = abs(x)
        w = ramp(z, 0.62, 0.94) * ramp(y, 0.28, -0.05) * ramp(x, 0.472, 0.274)
        leg = ramp(z, 0.54, 0.212) * ramp(y, 0.21, 0.03) * ramp(x, 0.069, 0.17)
        foot = ramp(z, 0.245, 0.097)
        arm = (
            ramp(x, 0.275, 0.424)
            * ramp(y, -0.1, -0.35)
            * ramp(z, 0.47, 0.74)
            * ramp(z, 1.32, 1.04)
            * (1 - w)
        )
        cape = (
            (1 - w - leg - arm)
            * ramp(y, 0.09, 0.43)
            * ramp(z, 1.12, 0.31)
            * ramp(z, 0, 0.24)
        )
        weights.append(
            {
                "Body": 1 - w - leg - arm - cape,
                "Cloak": cape,
                "Head": w,
                "Arm" + side: arm,
                "Leg" + side: leg * (1 - foot),
                "Foot" + side: leg * foot,
            }
        )
    print("study", len(o.data.polygons), len(o.data.uv_layers), len(o.data.vertices))
    export(o, weights, lod, root, True)
