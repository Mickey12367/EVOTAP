"""Audit local deliveries outside of the Godot source tree."""

import csv, hashlib, json, struct, sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]


def inspect(folder):
    files = {}
    audit = []
    for row in csv.DictReader(
        (root / "docs/rc8/assets.csv").open(encoding="utf-8-sig")
    ):
        path = folder / row["file"]
        blob = path.read_bytes()
        assert hashlib.sha256(blob).hexdigest() == row["sha256"], path
        assert blob[:4] == b"glTF"
        data = json.loads(blob[20 : 20 + struct.unpack("<I", blob[12:16])[0]])
        clips = []
        for clip in data.get("animations", []):
            samplers = clip["samplers"]
            for channel in clip["channels"]:
                assert channel["target"]["node"] < len(data["nodes"])
                assert channel["sampler"] < len(samplers)
            spans = [data["accessors"][s["input"]]["max"][0] for s in samplers]
            clips.append([clip["name"], len(clip["channels"]), max(spans)])
        assert len(clips) == int(row["animations"])
        files[int(path.name[:2])] = path
        audit.append(
            [path.name, len(data.get("images", [])), len(data.get("skins", [])), clips]
        )
    assert len(files) == 40 and set(folder.glob("*.glb")) == set(files.values())
    return files, audit


if __name__ == "__main__":
    print(json.dumps(inspect(Path(sys.argv[1]))[1], indent=1))
