"""blender -b --factory-startup --disable-autoexec -P tools/import7.py -- INPUT OUTPUT
Only locally reviewable assets. Never promote to game resources automatically.
"""

import bpy as b
from pathlib import Path
import csv, sys, json, hashlib, re

repo = Path(__file__).resolve().parents[1]
src, out = map(lambda arg: Path(arg).resolve(), sys.argv[sys.argv.index("--") + 1 :])
if repo == out or repo in out.parents:
    raise ValueError("Keep the review directory outside the public checkout")
out.mkdir(parents=True, exist_ok=True)
with (repo / "docs/rc7/assets.csv").open() as f:
    rows = list(csv.DictReader(f))
by_id = {r["uuid"]: r for r in rows}
by_mesh = {r["mesh"]: r for r in rows if r["option"] != "alternate"}
seen = set()
audit = []
for path in sorted(src.rglob("*")):
    ext = path.suffix.lower()
    if path.is_symlink() or ext not in [".glb", ".fbx"]:
        continue
    name = path.stem.lower()
    keys = re.findall(r"[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}", name)
    row = by_id.get(keys[0]) if len(keys) == 1 else by_mesh.get(name)
    info = dict(file=path.name, status="unknown")
    audit.append(info)
    if not row:
        continue
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    info.update(id=int(row["id"]), mesh=row["mesh"], sha256=digest)
    if digest in seen:
        info.update(status="duplicate")
        continue
    try:
        b.ops.wm.read_factory_settings(use_empty=True)
        if ext == ".glb":
            b.ops.import_scene.gltf(filepath=str(path))
        else:
            b.ops.import_scene.fbx(filepath=str(path), use_image_search=False)
        meshes = [o for o in b.context.scene.objects if o.type == "MESH"]
        assert meshes
        count = sum(len(p.vertices) - 2 for m in meshes for p in m.data.polygons)
        dest = out / (row["mesh"] + "-" + digest[:12] + ".blend")
        b.ops.file.pack_all()
        assert "FINISHED" in b.ops.wm.save_as_mainfile(
            filepath=str(dest), compress=True
        )
        info.update(
            status="review",
            triangles=count,
            uv=all(len(o.data.uv_layers) > 0 for o in meshes),
            rigs=len(b.data.armatures),
            blend=dest.name,
        )
        seen.add(digest)
    except Exception as e:
        info.update(status="error", error=str(e))
(out / "review.json").write_text(json.dumps(audit, ensure_ascii=False, indent=2))
