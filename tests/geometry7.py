"""Audit Blender GLB outputs and write the RC7 per-pet record. Run from repo root."""
import csv
import json
from pathlib import Path
import struct
import numpy as np

DOC = Path("docs/rc7")


def audit(path):
    with path.open("rb") as f:
        assert f.read(4) == b"glTF"
        f.seek(12)
        length, magic = struct.unpack("<II", f.read(8))
        data = json.loads(f.read(length))
        length, magic = struct.unpack("<II", f.read(8))
        payload = f.read(length)

    def decode(index):
        a = data["accessors"][index]
        view = data["bufferViews"][a["bufferView"]]
        dtype = {5121:"u1", 5123:"<u2", 5125:"<u4", 5126:"<f4"}[a["componentType"]]
        k = {"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]
        assert "byteStride" not in view
        x = np.frombuffer(payload, dtype, a["count"] * k,
                          view.get("byteOffset",0)+a.get("byteOffset",0)).reshape(-1,k)
        if a.get("normalized"):
            x = x.astype(float)/np.iinfo(x.dtype).max
        assert np.isfinite(x).all()
        return x

    names = [data["nodes"][j]["name"] for j in data["skins"][0]["joints"]]
    triangles = 0
    cross = 0
    low = []
    feet = {n:0 for n in names if n.startswith("Foot")}
    if path.stem.split("_")[0]=="tosha":
        feet = {k:v for k,v in feet.items() if k.startswith("FootHind")}
    for mesh in data["meshes"]:
        for p in mesh["primitives"]:
            ix = decode(p["indices"])
            triangles += ix.size // 3
            a = p["attributes"]
            pos, uv, w, j = [decode(a[k]) for k in ("POSITION","TEXCOORD_0","WEIGHTS_0","JOINTS_0")]
            assert ix.max() < len(pos) and len(uv)==len(pos)==len(w)==len(j)
            assert j.max() < len(names) and w.min()>=0 and np.abs(w.sum(1)-1).max()<.0001
            sides = []
            for side in "LR":
                keys = [i for i,n in enumerate(names) if n.endswith(side)
                        and n.startswith(("Leg","Shin","Foot","Fore","Hind"))]
                sides.append((w*np.isin(j,keys)).sum(1) > .001)
            cross += int((sides[0]&sides[1]).sum())
            for key in feet:
                mask = ((j==names.index(key))*w).sum(1)>.25
                feet[key] += int(mask.sum())
                if mask.any():
                    low.append(float(pos[mask,1].min()))
    assert len(feet) in (2,4) and min(feet.values())>0, (path,feet)
    return triangles,len(names),cross,round(min(low),5),round(max(low),5)


def main():
    rows = list(csv.DictReader((DOC/"assets.csv").open()))
    with (DOC/"models.csv").open("w") as f:
        out = csv.writer(f,lineterminator="\n")
        out.writerow(["id","name","mesh","status","source","candidate","field tris","detail tris",
                      "bones","cross leg weights LOD0+1","rest foot min Y","rest foot max Y","RC6 above RC7"])
        for r in rows:
            if r["option"] not in ("primary","owner"):
                continue
            k = r["mesh"]
            lo,hi = [audit(Path("assets")/(k+s+".glb")) for s in ("","_detail")]
            assert lo[0] < hi[0] and lo[1]==hi[1],(k,lo,hi)
            status = "EVOTAP · корпус, голова и опора"
            src = "tools/animals.py"
            if k in "ginger luna shepherd kuzya smoke barsik sherlock simba north bagheera shere everest".split():
                src = "tools/sculpt5.py"
                status = ("EVOTAP · перестройка по изоповерхности" if k in "simba north bagheera shere everest".split()
                          else "EVOTAP · профиль плеч, лап и хвоста")
            elif k=="bao":
                status,src = "Импорт · новый риг и плащ","tools/bao7.py"
            elif k=="tosha":
                status = "EVOTAP · крылья, лапы и хвост без жердочки"
            elif k=="mouse":
                status = "EVOTAP · посадка, лапы, светлая перевязь"
            elif k=="bambi":
                status = "EVOTAP · суставы и раздвоенные копыта"
            out.writerow([r["id"],r["name"],k,status,src,r["status"],lo[0],hi[0],lo[1],
                          lo[2]+hi[2],lo[3],lo[4],"poses/%02d.jpg"%int(r["id"])])
    print("Geometry OK")


if __name__ == "__main__":
    main()
