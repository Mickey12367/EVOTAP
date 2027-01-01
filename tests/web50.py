"""Rebirth transaction in a disposable browser profile. Real RC2 v10 fixture."""
from pathlib import Path
import json
import web30 as w

orig = Path("tests/legacy50.save").read_text().strip()
key = "preview51rc1.EVOTAP.save.v11"


def open_dialog(p, name):
    p.touchscreen.tap(195, 682)
    p.wait_for_timeout(1400)
    p.screenshot(path=f"build/{name}.png")


def verify(p):
    data = w.saved(p)
    assert data["stage"] == 1 and data["energy"] == 5 and data["rebirths"] == 1, data
    assert len(data["pets"]) == 31 and data["active"] == list(range(5))
    assert data["waiting"]["coffee"] == 2 and data["archive"][1] >= 4
    assert data["level"] == 91 and data["pinned"] == [1,3] and data["stars"][2] == 4


with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx = w.launch(pw,path)
    ctx.add_init_script('if(!localStorage.getItem("preview51rc1.EVOTAP.save.v10")) localStorage.setItem("preview51rc1.EVOTAP.save.v10",'+json.dumps(orig)+');')
    p = w.visit(ctx)
    assert p.evaluate("localStorage['preview51rc1.EVOTAP.pre-v11']") == orig
    assert w.saved(p)["stage"] == 15
    open_dialog(p, "v10confirm")
    p.touchscreen.tap(195,659)
    p.wait_for_timeout(800)
    assert w.saved(p)["rebirths"] == 0
    open_dialog(p,"confirm50")
    p.evaluate("window.oldSet=Storage.prototype.setItem; Storage.prototype.setItem=function(){throw new Error('test')};void 0")
    p.touchscreen.tap(195,602)
    p.wait_for_timeout(1200)
    p.screenshot(path="build/failed50.png")
    assert w.saved(p)["rebirths"] == 0
    p.evaluate("Storage.prototype.setItem=window.oldSet;void 0")
    print("PASS backup, stay, write failure")
    b = w.visit(ctx)
    open_dialog(b, "tab50")
    b.touchscreen.tap(195,602)
    b.touchscreen.tap(195,602)
    b.wait_for_function("key=>JSON.parse(localStorage[key].slice(65)).rebirths===1",arg=key, timeout=10000)
    verify(b)
    b.reload(wait_until="domcontentloaded")
    w.ready(b)
    verify(b)
    p.bring_to_front()
    p.touchscreen.tap(195,602)
    p.wait_for_timeout(1100)
    verify(p)
    print("PASS double tap, reload during film, stale tab, one credit, 31 pets")
    ctx.close()
w.server.shutdown()
