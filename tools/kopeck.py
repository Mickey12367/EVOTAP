import os, sys

sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
from geometry import *

for index, (digit, word) in enumerate(
    zip(
        ["1", "5", "10", "50", "1", "2", "5", "10"],
        ["КОПЕЙКА", "КОПЕЕК", "КОПЕЕК", "КОПЕЕК", "РУБЛЬ", "РУБЛЯ", "РУБЛЕЙ", "РУБЛЕЙ"],
    )
):
    name = "kopeck" if not index else "mint" + str(index + 1)
    begin()
    cyl(0, 0, 0, 2.14, 0.332, "71777e", 0.061, "Recess", 88)
    for side in [-1, 1]:
        cyl(0, 0, side * 0.164, 2.162, 0.094, "b1b8c5", 0.039, "Rim", 88)
        cyl(0, 0, side * 0.207, 1.98, 0.023, "878d96", 0.009, "Field", 88)
        ring(2.068, 0.068, side * 0.198, "a8b3c2", "Rim")
        ring(1.924, 0.016, side * 0.224, "83898e", "Fillet")
    for i in range(72):
        t = i * tau / 72
        box(
            (2.137 * cos(t), 2.137 * sin(t), 0),
            (0.049, 0.104, 0.225),
            "838892",
            0.009,
            "Reed",
        ).rotation_euler[2] = t
    for t, y, size in [
        (digit, 0.39, 3.63 if len(digit) == 1 else 2.58),
        (word, -1.026, 0.627 if not index else 0.68),
    ]:
        for low in [True, False]:
            o = text(
                t,
                (
                    -0.025 if low else 0.007,
                    y - 0.048 if low else y,
                    0.246 if low else 0.302,
                ),
                size,
                "3e4451" if low else "e6e9f1",
                "OneShade" if low else "OneStamp",
                0.029 if low else 0.063,
                0.026 if t == digit and len(digit) == 1 else 0.011,
            )
            if t == digit and len(digit) == 1:
                o.scale.x = 1.142
    for s in [-1, 1]:
        for j in range(7):
            a = 0.112 * j - 0.46
            o = ball(
                s * 1.728 * cos(a),
                1.713 * sin(a),
                0.237,
                0.065,
                0.132,
                0.038,
                "a1aabe",
                "Fillet",
            )
            o.rotation_euler[2] = s * (a + 0.36)
    text("EVOTAP", (0, 0, -0.256), 1.0, "abadbf", "Back").rotation_euler[1] = pi
    save(name)
    b.ops.wm.save_as_mainfile(
        filepath=root + "/art/blender/" + name + ".blend", compress=True
    )
