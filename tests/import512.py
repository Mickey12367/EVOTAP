"""Read-only import of a test profile created by RC1 itself. Local Chromium only."""

import os
import sys
import json
from pathlib import Path
import web30 as w

old = "preview51rc1.EVOTAP.save.v11"
city = "preview50rc2.EVOTAP.save.v11"
fixture = Path("build/rc2-fixture.save").read_text()
folder = w.site / "rc1"
folder.mkdir(exist_ok=True)
for f in Path(os.environ["RC1_WEB"]).glob("index.*"):
    link = folder / f.name
    if not link.exists():
        link.symlink_to(f.resolve())
base = w.url


def press(p, x, y, delay=1300):
    p.touchscreen.tap(x, y)
    p.wait_for_timeout(delay)


def get(p, k):
    return p.evaluate("k=>localStorage.getItem(k)", k)


with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx = w.launch(pw, path)
    ctx.add_init_script(
        'if(!localStorage.getItem("'
        + city
        + '"))localStorage.setItem("'
        + city
        + '",'
        + json.dumps(fixture)
        + ");"
    )
    w.url = base + "rc1/"
    p = w.visit(ctx)
    press(p, 350, 806)
    press(p, 195, 574)
    press(p, 195, 445, 2800)
    d = json.loads(get(p, old)[65:])
    assert d.get("imported") and d["rebirths"] == 1
    if d.get("away_secs"):
        press(p, 195, 530)
    press(p, 350, 152)
    press(p, 195, 565, 6500)
    assert json.loads(get(p, old)[65:])["world"] == 1
    for _ in range(35):
        press(p, 188, 448, 120)
    press(p, 36, 807)
    press(p, 292, 385)
    press(p, 334, 172)
    w.flush(p)
    p.close()
    w.url = base
    p = w.visit(ctx)
    original = get(p, old)
    delta = get(p, old + ".delta")
    d = json.loads(original[65:])
    print("RC1", d["mine"])
    assert d["world"] == 1 and d["mine"]["hits"] == 35 and d["mine"]["tools"][1] == 1
    press(p, 350, 806)
    p.screenshot(path="build/choices512.png")
    press(p, 195, 623)
    press(p, 195, 445, 2300)
    p.screenshot(path="build/import512.png")
    current = w.saved(p)
    for k in [
        "world",
        "worlds",
        "pets",
        "active",
        "rebirths",
        "energy",
        "cycles",
        "level",
        "stage",
    ]:
        assert current.get(k) == d.get(k), k
    for k in ["tools", "hits", "breaks", "damage"]:
        assert current["mine"][k] == d["mine"][k], k
    assert current["money"][0] >= d["money"][0]
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    assert (
        w.saved(p)["mine"]["hits"] == 35
        and get(p, old) == original
        and get(p, old + ".delta") == delta
        and get(p, city) == fixture
    )
    print(
        "PASS RC1 shaft, inactive city, 31 pets, drill and damage, old slots intact across reload"
    )
    # Reload as soon as the atomic portal save lands, without waiting for its fade.
    press(p, 349, 38)
    p.touchscreen.tap(194, 345)
    p.wait_for_function(
        "key=>JSON.parse(localStorage[key].slice(65)).world===0",
        arg="preview51rc2.EVOTAP.save.v11",
    )
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    after = w.saved(p)
    assert after["world"] == 0 and after["worlds"]["1"]["data"]["mine"]["hits"] == 35
    assert after["energy"] == current["energy"] and get(p, old) == original
    print("PASS reload on portal commit")
    ctx.close()
    # Reuse the RC1 mining snapshot only inside a new disposable Chromium profile.
    if "--dpr" in sys.argv:
        with w.tempfile.TemporaryDirectory() as temp:
            isolated = w.launch(pw, temp, scale=3)
            isolated.add_init_script(
                'if(!localStorage.getItem("preview51rc2.EVOTAP.save.v11"))localStorage.setItem("preview51rc2.EVOTAP.save.v11",'
                + json.dumps(original)
                + ");"
            )
            page = w.visit(isolated)
            for x, y in [(375, 667), (390, 844), (430, 932), (430, 727)]:
                page.set_viewport_size({"width": x, "height": y})
                page.wait_for_timeout(1450)
                assert page.evaluate("[innerWidth,innerHeight,devicePixelRatio]") == [
                    x,
                    y,
                    3,
                ]
                print(
                    "DPR3",
                    x,
                    y,
                    page.evaluate(
                        "[document.querySelector('canvas').width,document.querySelector('canvas').height]"
                    ),
                )
                page.screenshot(path=f"build/dpr512-{x}-{y}.jpg", quality=94)
            # Select English using the in-game quarry settings menu.
            press(page, 371, 687)
            press(page, 215, 203)
            press(page, 215, 151)
            page.screenshot(path="build/dpr512-settings.jpg")
            assert w.saved(page)["en"]
            press(page, 352, 93)
            press(page, 52, 687)
            page.screenshot(path="build/dpr512-shop.jpg")
            print("PASS DPR3 resize, RU to EN, shop")
            isolated.close()
w.server.shutdown()
