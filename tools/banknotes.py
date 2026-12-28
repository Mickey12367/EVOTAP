"""Original fictional EVOTAP city series, obverse and reverse."""

from math import sin, cos, tau
from PIL import Image, ImageDraw, ImageFont, ImageColor
import random

for k, (amount, dark, paper, accent) in enumerate(
    [
        ("50", "10467b", "bcf1fa", "39a8ce"),
        ("100", "66352f", "ffdfa3", "eb8757"),
        ("200", "1c5f54", "c7efbe", "54bf91"),
        ("500", "452567", "e1cefa", "9764cd"),
        ("1000", "124955", "b7f2e4", "27aca5"),
        ("2000", "1c377d", "ceddff", "637ff1"),
        ("5000", "892a49", "ffd3b3", "eb6057"),
    ]
):
    for side in range(2):
        ink, base, trim = ["#" + v for v in (dark, paper, accent)]
        im = Image.new("RGB", (1024, 512), base)
        d = ImageDraw.Draw(im)
        rng = random.Random(301 + k)

        def text(x, y, value, size, col, outline=0):
            d.text(
                (x, y),
                value,
                font=ImageFont.truetype("assets/Nunito.ttf", size),
                fill=col,
                anchor="mm",
                stroke_width=outline,
                stroke_fill=base,
            )

        for y in range(-24, 536, 7):
            d.line(
                [
                    (x, y + 18 * sin(x / 62 + y / 45) + 6 * sin(x / 19 + y * 0.06))
                    for x in range(0, 1025, 4)
                ],
                fill=trim,
            )
        for j in range(4):
            a = 12 + 6 * j
            d.rounded_rectangle(
                (a, a, 1024 - a, 512 - a), 21, outline=ink, width=4 if j == 0 else 2
            )
        d.rounded_rectangle((52, 48, 972, 462), 26, fill=base, outline=trim, width=4)
        cx = 263 if side else 761
        for i in range(63):
            pts = []
            for j in range(561):
                t = j * tau / 560
                r = 115 + 54 * cos((6 + k) * t + i * 0.1) + 23 * sin(t * 21 - i * 0.22)
                pts.append((cx + r * cos(t), 254 + r * sin(t)))
            d.line(pts, trim)
        for i in range(16):
            x = 81 + i * 54
            top = 415 - rng.randint(35, 137 if not side else 236)
            d.rectangle((x, top, x + 47, 422), trim)
            for y in range(top + 7, 410, 19):
                for j in range(3):
                    d.rectangle(
                        (x + 4 + j * 14, y, x + 12 + j * 14, y + 9),
                        base if rng.random() < 0.54 else ink,
                    )
        d.ellipse((cx - 98, 156, cx + 98, 352), ink, base, 7)
        text(cx, 247, "E" if side else "₽", 132, base)
        x = 688 if side else 336
        text(x, 98, "E V O T A P", 54, ink)
        text(x + 3, 228, amount, 188 if len(amount) > 3 else 222, trim, 8)
        text(x, 219, amount, 188 if len(amount) > 3 else 222, ink, 6)
        d.rounded_rectangle((72, 379, 952, 452), 16, ink)
        text(
            510,
            412,
            "•    EVOTAP    •    "
            + amount
            + "    •    SERIES  0"
            + str(k + 1)
            + "    •",
            37,
            base,
        )
        im.save("assets/note%d_%d.png" % (k + 9, side))
