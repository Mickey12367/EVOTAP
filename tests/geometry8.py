"""Audit field and inspection GLBs in the release tree, including texture coordinates."""

import csv
from geometry7 import audit, Path

doc = Path("docs/rc8")
table = {
    int(a[0]): int(a[1])
    for a in [
        l.split()
        for l in Path("tools/proportions8.txt").read_text().splitlines()
        if l and not l.startswith("#")
    ]
}
with (doc / "models.csv").open("w") as f:
    out = csv.writer(f, lineterminator="\n")
    out.writerow(
        [
            "id",
            "name",
            "mesh",
            "donor",
            "field",
            "detail",
            "bones",
            "mixed",
            "low",
            "high",
        ]
    )
    for row in csv.DictReader(open("docs/rc7/models.csv")):
        n = row["mesh"]
        try:
            lo, hi = [audit(Path("assets") / (n + s + ".glb")) for s in ("", "_detail")]
            assert lo[0] < hi[0] and lo[1] == hi[1] and not lo[2] + hi[2], (lo, hi)
            if lo[3] < -0.01 or lo[4] > 0.025:
                print("CHECK", n, lo, hi)
            out.writerow(
                [
                    row["id"],
                    row["name"],
                    n,
                    table.get(int(row["id"]), "RC7"),
                    lo[0],
                    hi[0],
                    lo[1],
                    lo[2] + hi[2],
                    lo[3],
                    lo[4],
                ]
            )
        except AssertionError as e:
            print("FAIL", n, e)
assert len(list(csv.DictReader((doc / "models.csv").open()))) == 31
