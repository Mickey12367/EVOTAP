"""Small two-tone saloon seen from the courtyard."""

import os, sys

sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
from geometry import *

begin()
paint, chrome, glass, rubber = "a05243", "ded9c6", "567380", "3b3c40"
box((0, 0, 0.346), (2.15, 0.88, 0.41), paint, 0.079)
box((-0.094, 0, 0.639), (1.344, 0.75, 0.379), chrome, 0.085)
box((-0.094, 0, 0.663), (1.37, 0.761, 0.259), glass, 0.05)
box((-0.094, 0, 0.816), (1.317, 0.771, 0.089), chrome, 0.044)
for i in [-1, 1]:
    box((i * 1.05, 0, 0.204), (0.127, 0.923, 0.092), chrome, 0.023)
    box((0, 0.441 * i, 0.35), (1.939, 0.021, 0.029), chrome, 0.008)
    for k in [-1, 1]:
        box(
            (i * 1.058, k * 0.313, 0.417),
            (0.069, 0.145, 0.096),
            "f6eecc" if i > 0 else "731925",
            0.016,
        )
        box((-0.08 + i * 0.6, k * 0.37, 0.65), (0.042, 0.063, 0.323), chrome, 0.007)
        box((-0.08, k * 0.38, 0.65), (0.058, 0.034, 0.32), chrome, 0.007)
        box((-0.26 + i * 0.28, k * 0.443, 0.48), (0.123, 0.033, 0.025), rubber, 0.008)
        for y, r, t, c in [
            (0.388, 0.205, 0.157, rubber),
            (0.463, 0.108, 0.038, chrome),
            (0.48, 0.052, 0.025, glass),
        ]:
            cyl(i * 0.704, k * y, 0.209, r, t, c, 0.012, steps=16).rotation_euler[0] = (
                pi / 2
            )
save("sedan")
b.ops.wm.save_as_mainfile(filepath=root + "/art/blender/sedan.blend", compress=True)
