from math import *


def circle(x, y, r, c):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'


def rect(x, y, w, h, r, c):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{c}"/>'


def line(d, c, w):
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def shape(d, c):
    return f'<path d="{d}" fill="{c}" stroke="{c}" stroke-width="7" stroke-linejoin="round"/>'


for i, (c, t, p) in enumerate(
    [
        (
            "#0184ff",
            "#38d8ff",
            rect(11, 29, 78, 59, 13, "G")
            + line("M32 36V24A18 18 0 0 1 68 24V36", "#003a96", 10),
        ),
        (
            "#ff6100",
            "#ffba18",
            circle(50, 65, 23, "G")
            + circle(30, 75, 15, "G")
            + circle(70, 75, 15, "G")
            + "".join(
                circle(x, y, 10, "G")
                for x, y in [(15, 40), (36, 20), (64, 20), (85, 40)]
            ),
        ),
        ("#ffac00", "#fff638", shape("M7 46L50 9L93 46H83V86H60V62H40V86H17V46Z", "G")),
        (
            "#00a533",
            "#5bf232",
            line("M10 80L39 49L56 65L88 23M65 24L88 22L87 45", "G", 17),
        ),
        (
            "#7210db",
            "#da77ff",
            "".join(rect(10, y, 80, 17, 9, "G") for y in (14, 41, 68)),
        ),
        (
            "#ff1337",
            "#ff7261",
            line("M50 32C-17 1 47 -5 50 32C53 -5 117 1 50 32", "#e10a29", 8)
            + rect(12, 33, 76, 57, 7, "white")
            + rect(6, 30, 88, 21, 5, "#ffefe9")
            + rect(40, 30, 20, 60, 2, "G"),
        ),
        (
            "#6220c6",
            "#fe85ff",
            rect(13, 5, 74, 89, 37, "#cbc2ff")
            + rect(21, 14, 58, 80, 28, "G")
            + line(
                "M77 62C66 95 17 74 31 44C43 18 80 37 63 57Q51 69 45 53", "#ffcdff", 6
            ),
        ),
        (
            "#abcfff",
            "white",
            circle(50, 50, 35, "G")
            + "".join(
                f'<g transform="rotate({i*45} 50 50)">'
                + rect(41, 4, 18, 18, 4, "white")
                + "</g>"
                for i in range(8)
            )
            + circle(50, 50, 16, "#132956"),
        ),
        (
            "#ffba71",
            "#ffe6ab",
            circle(50, 87, 28, "#0c75d1")
            + rect(20, 19, 60, 55, 17, "G")
            + circle(39, 46, 3.8, "#2e1726")
            + circle(61, 46, 3.8, "#2e1726")
            + shape("M42 59L58 59Q50 72 42 59Z", "#481c24")
            + line("M47 64L53 64", "#ff7872", 3)
            + shape(
                "M16 40Q7 36 17 26L11 21L29 21L22 11Q46 20 57 7L65 14Q80 11 86 31L80 41L65 25Q56 32 41 33L46 25Z",
                "#68321e",
            )
            + line("M21 25Q43 25 52 16M65 16L74 21", "#a05932", 4),
        ),
        (
            "#ffae04",
            "#fff17b",
            circle(44, 43, 37, "G")
            + circle(44, 43, 28, "#f6920b")
            + shape("M40 23L40 74L51 62L64 88L72 84L60 57L78 56Z", "white"),
        ),
        (
            "#2461ef",
            "#76eeff",
            rect(14, 24, 72, 61, 17, "G")
            + line("M50 24V10", "#16528f", 6)
            + circle(50, 10, 7, "#ffd748")
            + rect(22, 35, 56, 30, 11, "#1e2d64")
            + circle(37, 49, 6, "#73ffff")
            + circle(63, 49, 6, "#73ffff")
            + line("M45 73H55", "white", 5),
        ),
        (
            "#ff5384",
            "#ffbbb5",
            rect(22, 68, 14, 18, 5, "#cb3c65")
            + rect(65, 68, 14, 18, 5, "#cb3c65")
            + circle(49, 51, 36, "G")
            + shape("M25 29L27 12L43 25Z", "#ff7094")
            + circle(61, 45, 5, "#482743")
            + rect(67, 50, 24, 17, 7, "#eb4977")
            + circle(60, 15, 12, "#ffc500")
            + line("M33 30H52", "#a82960", 4),
        ),
        (
            "#ff4518",
            "#ffdd23",
            shape(
                "M51 9L63 32L91 29L74 52L88 75L60 71L42 93L36 68L11 60L30 41L23 16Z",
                "G",
            )
            + line("M52 30L48 52M46 66V67", "white", 9),
        ),
        (
            "#7e32ea",
            "#fb9bff",
            shape("M57 9L16 57L43 57L34 91L85 37L57 37L69 9Z", "G")
            + line("M32 46L55 19", "white", 5),
        ),
        (
            "#fba905",
            "#fff557",
            rect(23, 37, 55, 51, 9, "G")
            + line("M33 39V24A17 17 0 0 1 67 24V39", "#fff9c2", 10)
            + circle(50, 57, 8, "#822e21")
            + rect(46, 57, 8, 16, 3, "#822e21"),
        ),
        (
            "#ff5418",
            "#ffcf22",
            shape("M50 11L61 36L90 39L68 59L75 86L50 71L25 86L31 59L10 39L39 36Z", "G"),
        ),
        (
            "#ff9705",
            "#fff446",
            circle(50, 47, 40, "G")
            + circle(50, 47, 31, "#ffb617")
            + line("M41 69V25H55Q74 25 69 40Q67 50 54 50H33M33 59H56", "#fff681", 7),
        ),
    ]
):

    def tile(dc):
        return p.replace("G", dc)

    shadow = tile(c)
    import re

    shadow = re.sub(r"#[0-9a-fA-F]{6}|white", "#102457", shadow)
    open(f"assets/icon{i}.svg", "w").write(
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="216" height="216" viewBox="0 0 100 105"><defs>
 <linearGradient id="g" x1="0%" y1="0%" x2="20%" y2="100%"><stop stop-color="{t}"/><stop offset="60%" stop-color="{c}"/><stop offset="100%" stop-color="{c}"/></linearGradient></defs>
 <g transform="translate(0 7)" opacity=".75">{shadow}</g>
 <g transform="translate(0 4)">{tile(c)}</g>
 <g transform="translate(0 4)" opacity=".26">{shadow}</g>
 {tile("url(#g)")}</svg>"""
    )
