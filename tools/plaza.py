"""Generate reusable, bevelled elements of the square in Blender, Z up."""

import sys, os

sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
from geometry import *

W = "fff9ed"
stone = "b8c5e0"
blue = "28509a"
frost = "ebf3ff"
teal = "19d5c9"


def bank():
    begin()
    box((0, 0.13, 1.3), (3.13, 1.44, 2.52), "a7bde4", 0.09)
    for j in range(4):
        box(
            (0, -0.55 + j * 0.12, 0.063 + j * 0.114),
            (3.48 - 0.12 * j, 1.7 - j * 0.11, 0.148),
            [stone, "d4ddf2"][j % 2],
            0.03,
        )
    for s in [-1, 1]:
        for x in [0.246, 0.89, 1.38]:
            w, h = (0.49, 1.39) if x < 0.3 else (0.31, 0.94)
            box((s * x, -0.637, 1.179), (w + 0.11, 0.124, h + 0.102), frost, 0.027)
            box((s * x, -0.718, 1.179), (w, 0.088, h), blue, 0.018)
            box((s * x, -0.773, 1.179), (w - 0.053, 0.045, h - 0.095), "238ced", 0.022)
            box(
                (s * x, -0.804, 1.571), (0.047, 0.02, 0.37), "68caff", 0.008
            ).rotation_euler[1] = 0.215
            if x > 0.3:
                box((s * x, -0.807, 1.179), (w, 0.04, 0.05), frost, 0.008)
        box((s * 0.105, -0.866, 1.14), (0.084, 0.104, 0.262), gold, 0.035)
        for x in [1.01, 1.447]:
            cyl(x * s, -0.902, 1.348, 0.155, 1.811, W, 0.031, steps=24)
            for z in [0.455, 2.12]:
                box((x * s, -0.902, z), (0.419, 0.431, 0.135), frost, 0.025)
                cyl(
                    x * s,
                    -0.902,
                    z + (0.11 if z < 1 else -0.11),
                    0.194,
                    0.118,
                    stone,
                    0.022,
                    steps=24,
                )
    box((0, -0.092, 2.278), (3.482, 1.952, 0.291), frost, 0.052)
    box((0, -0.13, 2.485), (3.64, 2.005, 0.161), W, 0.045)
    box((0, -1.15, 2.248), (1.6, 0.24, 0.566), "ffe0a6", 0.091)
    text("БАНК", (0, -1.302, 2.263), 0.514, "185cc4", "Part", 0.045).rotation_euler[
        0
    ] = (pi / 2)
    # Triangular pediment with porcelain cornices.
    mesh = b.data.meshes.new("Roof")
    mesh.from_pydata(
        [
            (x, y, z)
            for y in [-1, 0.84]
            for x, z in [(-1.72, 2.52), (1.72, 2.52), (0, 3.55)]
        ],
        [],
        [(0, 1, 2), (5, 4, 3), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)],
    )
    ob = b.data.objects.new("Part", mesh)
    b.context.collection.objects.link(ob)
    b.context.view_layer.objects.active = ob
    finish((0, 0, 0), None, "597fcc", r=0.034)
    for s in [-1, 1]:
        box((s * 0.9, -0.167, 3.014), (2.193, 2.091, 0.191), W, 0.065).rotation_euler[
            1
        ] = (s * 0.536)
    text("₽", (0, -1.19, 2.965), 0.88, gold, "Part", 0.067, 0.02).rotation_euler[0] = (
        pi / 2
    )
    save("bank")


def water():
    begin()
    for r, z, h, c in [
        (1.116, 0.104, 0.208, stone),
        (1.061, 0.274, 0.25, "d7d9e7"),
        (1.11, 0.434, 0.13, frost),
        (0.982, 0.471, 0.075, "179ff1"),
        (0.225, 0.685, 0.48, blue),
        (0.414, 0.928, 0.149, "42cfff"),
        (0.135, 1.128, 0.38, "15bafe"),
    ]:
        cyl(
            0,
            0,
            z,
            r,
            h,
            c,
            0.036,
            "Water" if c in ["179ff1", "15bafe", "42cfff"] else "Part",
        )
    for j in range(12):
        t = j * tau / 12
        box(
            (cos(t) * 1.055, sin(t) * 1.055, 0.27), (0.02, 0.012, 0.22), "aab4cf", 0.005
        ).rotation_euler[2] = t
    for j in range(8):
        t = j * pi / 4
        upper = j % 2
        coords = (
            [(0.055, 1.19), (0.17, 1.647), (0.307, 1.621), (0.37, 0.978)]
            if upper
            else [(0.09, 0.89), (0.411, 1.182), (0.726, 1.116), (0.818, 0.481)]
        )
        tube(
            [(x * cos(t), x * sin(t), z) for x, z in coords],
            0.078 if upper else 0.09,
            "3ebaff",
            "Jet",
        )
        ring(0.17, 0.015, 0.521, "98f4ff", "Ripple")
        b.context.object.location = (cos(t) * 0.792, sin(t) * 0.792, 0.52)
    save("fountain")


def podium():
    begin()
    for r, z, h, c in [
        (4.428, 0.155, 0.31, "067f79"),
        (4.512, 0.319, 0.501, "0db0a4"),
        (4.49, 0.534, 0.183, "1ce0ce"),
        (4.36, 0.598, 0.081, "40ebdb"),
    ]:
        cyl(0, 0, z, r, h, c, min(h * 0.47, 0.11), "Part", 128)
    ring(4.348, 0.031, 0.61, "91fff1")
    ring(4.491, 0.024, 0.448, "16c9b9")
    save("podium")


def street():
    begin()
    for s in [-1, 1]:
        box((s * 0.49, 0, 0.255), (0.114, 0.427, 0.46), "83401f", 0.034)
        box((s * 0.49, 0.168, 0.578), (0.091, 0.085, 0.58), "764027", 0.022)
    for j in range(3):
        box((0, (j - 1) * 0.178, 0.454), (1.459, 0.161, 0.1), "db7d36", 0.039)
    for j in range(2):
        box((0, 0.132, 0.649 + j * 0.188), (1.379, 0.112, 0.175), "ffab52", 0.032)
        for s in [-1, 1]:
            ball(s * 0.501, 0.069, 0.649 + j * 0.188, 0.044, 0.036, 0.044, blue)
    save("bench")
    begin()
    for z, r, h in [
        (1.16, 0.062, 2.32),
        (0.19, 0.132, 0.38),
        (0.401, 0.103, 0.071),
        (2.245, 0.14, 0.08),
        (2.63, 0.196, 0.075),
        (2.709, 0.098, 0.105),
    ]:
        cyl(0, 0, z, r, h, "204270", 0.022, steps=16)
    ball(0, 0, 2.44, 0.364, 0.364, 0.439, "ffec92")
    box((0.338, 0, 2.153), (0.853, 0.094, 0.084), blue, 0.034)
    box((0.375, 0, 1.788), (0.515, 0.052, 0.697), gold, 0.024, "Flag")
    box((0.375, -0.038, 1.808), (0.199, 0.027, 0.199), W, 0.03, "Flag").rotation_euler[
        1
    ] = (pi / 4)
    save("lamp", {"Flag": (0.376, 0, 2.15)})
    begin()
    cyl(0, 0, 0.843, 0.154, 1.686, "975331", 0.045, steps=12)
    for s in [-1, 1]:
        tube([(0, 0, 0.78), (s * 0.39, 0, 1.142), (s * 0.44, 0, 1.51)], 0.074, "90522a")
    for x, y, z, d, c in [
        (-0.429, 0, 1.72, 1.29, "51bc32"),
        (0.427, 0, 1.81, 1.395, "86da34"),
        (-0.045, 0.14, 2.42, 1.425, "90e441"),
        (-0.063, -0.41, 1.985, 1.18, "6bcd2a"),
        (0.51, -0.283, 2.184, 0.901, "a0e947"),
    ]:
        ball(x, y, z, d, d * 0.87, d * 1.03, c, "Crown")
    save("tree", {"Crown": (0, 0, 1.12)})
    begin()
    for j in range(9):
        t = j * tau / 9
        ball(
            0.24 * sin(t), 0, 0.87 + 0.24 * cos(t), 0.195, 0.168, 0.319, "ffdc12"
        ).rotation_euler[1] = t
    tube([(0, 0, 0), (-0.021, 0, 0.45), (0, 0, 0.88)], 0.045, "46991a")
    ball(0, -0.113, 0.87, 0.354, 0.212, 0.354, "874323")
    for s in [-1, 1]:
        ball(s * 0.13, 0, 0.323, 0.258, 0.217, 0.59, "46bd2c").rotation_euler[1] = (
            s * 0.65
        )
    save("sunflower")
    begin()
    box((0, 0, 0.346), (1.438, 0.608, 0.353), "ff616f", 0.132)
    box((0, 0, 0.574), (0.919, 0.521, 0.401), "ffeff4", 0.153)
    box((0, -0.224, 0.607), (0.732, 0.099, 0.216), "5bbdff", 0.041)
    for s in [-1, 1]:
        ball(s * 0.436, -0.254, 0.223, 0.326, 0.153, 0.326, blue)
        ball(s * 0.436, -0.323, 0.223, 0.164, 0.045, 0.164, frost)
    save("car")


bank()
water()
podium()
street()
