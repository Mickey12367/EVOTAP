"""Real WebGL run in a disposable Chromium profile. Only touchscreen actions."""
import web30 as w
from pathlib import Path
from PIL import Image, ImageStat

out = Path("build/city")
out.mkdir(exist_ok=True, parents=True)

with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    browser = w.launch(pw, path)
    page = w.visit(browser)

    def tap(x, y):
        page.touchscreen.tap(x, y)
        page.wait_for_timeout(1200)

    def shot(name):
        p = out / (name + '.jpg')
        page.screenshot(path=str(p))
        return ImageStat.Stat(Image.open(p).convert("L").crop((45, 174, 320, 286))).mean[0]

    tap(346, 805)
    tap(190, 526)

    day = shot("day")

    def tools():
        tap(346, 805)
        tap(193, 578)

    tools()
    shot("panel")
    tap(112, 699)
    shot("city")
    tap(293, 287)
    night = shot("night")
    print("Sky luminance", day, night)
    assert night < 0.8 * day
    tools()
    tap(110, 699)
    tap(164, 535)
    shot("tour")
    tap(268, 791)
    tap(270, 233)
    shot("business")
    tap(76, 535)
    shot("directors")
    tap(282, 440)
    shot("hired")

    # The hire action is green, then turns blue ("Remove"). A building
    # detail panel intercepting the tap would keep this area unchanged.

    def button(name):
        with Image.open(out / (name + '.jpg')) as im:
            return ImageStat.Stat(im.crop((260, 425, 318, 432))).mean

    start, end = button('directors'), button('hired')
    print("Manager action RGB", start, end)
    assert start[1] > start[2] and end[2] > end[1]
    d = w.saved(page)
    assert d["taps"] == 0 and not d["directors"] and not d["businesses"]
    print("PASS isolated Web demo")
    browser.close()
w.server.shutdown()
