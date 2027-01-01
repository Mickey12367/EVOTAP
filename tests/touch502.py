"""Touch input against an exported game in a temporary 390 x 844 Chromium profile."""
import json
from pathlib import Path
import web30 as w


with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx = w.launch(pw, path)
    fixture = json.dumps(Path("tests/legacy50.save").read_text().strip())
    ctx.add_init_script('if(!localStorage.getItem("preview51rc1.EVOTAP.save.v10")) localStorage.setItem("preview51rc1.EVOTAP.save.v10",'+fixture+');')
    p = w.visit(ctx)

    def tap(x, y, name):
        p.touchscreen.tap(x, y)
        p.wait_for_timeout(1600)
        p.screenshot(path="build/touch502-" + name + ".jpg")

    tap(195, 682, "confirm")
    tap(195, 602, "birth")
    assert w.saved(p)["energy"] == 5
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    tap(345, 150, "map")
    tap(292, 251, "shop")
    tap(120, 310, "info")
    assert w.saved(p)["energy"] == 5
    tap(195, 529, "ok")
    tap(290, 307, "bought")
    assert w.saved(p)["energy"] == 3 and w.saved(p)["perks"]["tap"] == 1
    tap(290, 473, "blocked")
    assert w.saved(p)["energy"] == 3
    cdp = ctx.new_cdp_session(p)
    for i in range(13):
        cdp.send("Input.dispatchTouchEvent", {
            "type": "touchMove" if i else "touchStart",
            "touchPoints": [{"x":290, "y":390 - 14*i, "id":1}]})
        p.wait_for_timeout(85)
    cdp.send("Input.dispatchTouchEvent", {"type":"touchEnd", "touchPoints":[]})
    p.wait_for_timeout(2100)
    p.screenshot(path="build/touch502-swipe.jpg")
    assert w.saved(p)["energy"] == 3 and not w.saved(p)["perks"].get("rate")
    print("PASS title, buy 5 to 3, blocked at 4, swipe from active price")
    ctx.close()
w.server.shutdown()
