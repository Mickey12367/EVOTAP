"""Feed the standard output from tests/calibrate8.gd to this script."""

import sys, json
from pathlib import Path

lines = [json.loads(line[5:]) for line in sys.stdin if line.startswith("RECT ")]
path = Path("scripts/shell.gd")
s = path.read_text().splitlines()
first = s.index("const FIT = [") + 1
for i in range(30):
    records = [v for v in lines if v[0] == i]
    assert len(records) == 7
    y0 = min(r[2] for r in records)
    y1 = max(r[4] for r in records)
    dx = max(max(309.5 - r[1], r[3] - 309.5) for r in records)
    size = 3.7 * max((y1 - y0) / 401, 2 * dx / 619) / 0.758
    center = 3.7 * (0.5 - (y0 + y1) / 802)
    s[first + i] = f"\tVector2({size:.5f}, {center:.5f}),"
path.write_text("\n".join(s) + "\n")
