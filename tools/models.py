import sys, os

sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
from geometry import *


def pet(i, name):
    begin()
    c = ["ff9a29", "ff9b37", "f0a166"][i]
    ham = i == 2
    paw = "ffa77e" if ham else "ffe0ac"
    box((0, 0, 0), (1.78, 1.42, 1.5), c, 0.66 if ham else 0.59)
    ball(0, -0.505, -0.26, 1.65, 0.61, 1.01, cream)
    if i == 1:
        ball(0, -0.56, 0.335, 0.315, 0.36, 0.83, "fff6df")
        ball(0, -0.15, 0.71, 0.32, 1.02, 0.1, "fff6df")
    pivots = {
        "Tail": (-0.71 if i == 0 else 0.7, 0.31, -0.27),
        "Tongue": (0, -0.88, -0.08),
        "Nose": (0, -0.88, 0.073),
    }
    for s in (-1, 1):
        x = s * 0.48
        ear = "EarL" if s < 0 else "EarR"
        pivots[ear] = (x, -0.06, 0.5)
        if ham:
            ball(x, -0.06, 0.715, 0.54, 0.35, 0.52, c, ear)
            ball(x, -0.19, 0.727, 0.365, 0.19, 0.34, "ff8990", ear)
        else:
            for j, col in enumerate((c, "ff9c8c" if i == 0 else "ffdbad")):
                b.ops.mesh.primitive_cone_add(
                    vertices=32,
                    radius1=0.395 - j * 0.122,
                    radius2=0.068,
                    depth=0.85 + i * 0.16 - j * 0.26,
                )
                o = finish(
                    (s * 0.575, -0.085 - j * 0.157, 0.79 - j * 0.022),
                    None,
                    col,
                    ear,
                    0.095 if not j else 0.045,
                )
                o.rotation_euler[1] = s * (0.22 + i * 0.099)
        ball(x, -0.328, -0.677, 0.406, 0.47, 0.366, paw)
        hand = "HandL" if s < 0 else "HandR"
        pivots[hand] = (s * 0.627, -0.641, -0.346)
        ball(*pivots[hand], 0.364, 0.354, 0.375, paw, hand)
        for k in [-1, 0, 1]:
            ball(
                s * 0.627 + k * 0.084,
                -0.789,
                -0.32 + abs(k) * 0.025,
                0.083,
                0.061,
                0.099,
                "ffc091" if not ham else "ff8570",
                hand,
            )
        eye = "EyeL" if s < 0 else "EyeR"
        ex = s * 0.32
        pivots[eye] = (ex, -0.72, 0.175)
        ball(ex, -0.716, 0.175, 0.202, 0.143, 0.286, "261619", eye)
        ball(ex, -0.781, 0.137, 0.126, 0.021, 0.108, "54271c", eye)
        ball(ex - 0.031, -0.786, 0.228, 0.061, 0.024, 0.074, "ffffff", eye)
        ball(ex + 0.037, -0.791, 0.133, 0.029, 0.019, 0.032, "fff2cc", eye)
        if ham:
            ball(s * 0.52, -0.65, -0.157, 0.517, 0.25, 0.444, "ffe7c0")
        ball(s * 0.505, -0.763, -0.129, 0.161, 0.044, 0.126, "ff9580")
        if i == 0:
            for k in range(2):
                ball(
                    s * 0.782, -0.489, 0.174 - k * 0.27, 0.44, 0.227, 0.128, "ae4b22"
                ).rotation_euler[2] = (s * 0.72)
                tube(
                    [
                        (s * 0.455, -0.778, -0.066 - 0.1 * k),
                        (s * 0.634, -0.735, -0.045 - 0.174 * k),
                    ],
                    0.017,
                    ink,
                )
            ball(s * 0.146, -0.429, 0.623, 0.105, 0.54, 0.259, "af5026").rotation_euler[
                0
            ] = -0.5
    ball(0, -0.816, -0.119, 0.32, 0.11, 0.364, ink)
    ball(0, -0.867, -0.19, 0.213, 0.047, 0.18, "ff666e", "Tongue")
    for s in (-1, 1):
        ball(s * 0.115, -0.815, 0.024, 0.223, 0.126, 0.184, cream)
    ball(0, -0.894, 0.089, 0.235 if i == 1 else 0.141, 0.114, 0.118, ink, "Nose")
    ball(-0.023, -0.948, 0.104, 0.053, 0.011, 0.027, "865757", "Nose")
    if i == 0:
        tube(
            [
                (-0.69, 0.31, -0.28),
                (-1.06, 0.32, -0.15),
                (-1.209, 0.31, 0.277),
                (-1.136, 0.302, 0.496),
            ],
            0.165,
            c,
            "Tail",
        )
        for j in range(2):
            ball(
                -1.17 - 0.03 * j,
                0.31,
                0.06 + j * 0.27,
                0.35,
                0.35,
                0.19,
                "ad4b21",
                "Tail",
            )
        ball(-1.136, 0.302, 0.496, 0.33, 0.33, 0.32, "ffbc53", "Tail")
    else:
        ball(0.935, 0.27, -0.135, 0.478, 0.48, 0.452, c, "Tail")
        ball(1.09, 0.24, 0.01, 0.393, 0.43, 0.424, cream, "Tail")
    save(name, pivots)


for i, n in enumerate(["cat", "dog", "ham"]):
    pet(i, n)

begin()
cyl(0, 0, 0, 2.117, 0.686, "dc8106", 0.091, "Recess", 96)
for j in range(64):
    t = j * tau / 64
    box(
        (2.122 * cos(t), 2.122 * sin(t), 0), (0.103, 0.163, 0.574), gold, 0.028, "Reed"
    ).rotation_euler[2] = t
for s in [-1, 1]:
    cyl(0, 0, s * 0.341, 2.185, 0.146, gold, 0.06, "Rim", 112)
    cyl(0, 0, s * 0.415, 1.936, 0.027, "ab5c08", 0.012, "Recess", 112)
    cyl(0, 0, s * 0.429, 1.871, 0.032, "ffb217", 0.015, "Field", 112)
    ring(2.067, 0.122, 0.393 * s, gold, "Rim")
    ring(1.863, 0.035, 0.444 * s, "ffdd49", "Fillet")
    ring(1.808, 0.012, 0.449 * s, "ffdd49", "Fillet")
for txt, y, size in [
    ("5", 0.427, 3.8),
    ("РУБЛЕЙ", -1.024, 0.743),
    ("1", 0.427, 3.78),
    ("КОПЕЙКА", -1.024, 0.603),
]:
    key = "Five" if txt in ("5", "РУБЛЕЙ") else "One"
    for shadow in [True, False]:
        edge = 0.043 if len(txt) == 1 else 0.014
        o = text(
            txt,
            (
                -0.035 if shadow else 0.015,
                y - 0.067 if shadow else y,
                0.479 if shadow else 0.552,
            ),
            size,
            "be6908" if shadow else "ffde37",
            key + ("Shade" if shadow else "Stamp"),
            0.045 if shadow else 0.092,
            edge,
        )
        if len(txt) == 1:
            o.scale.x = 1.09
for txt, z, y in [("EVO", -0.51, 0.48), ("TAP", -0.51, -0.47)]:
    text(txt, (0, y, z), 1.31, gold, "Back").rotation_euler[1] = pi
save("coin")
