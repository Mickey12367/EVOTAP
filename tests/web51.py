"""Generate an RC2 profile in a disposable context. Then use only 0.5.1 RC2 UI to import it."""

import os, json, hashlib, shutil, sys
from pathlib import Path
import web30 as w

key = "preview51rc2.EVOTAP.save.v11"
old = key.replace("51rc2", "50rc2")
seed = Path("build/rc2-fixture.save")


def press(p, name, x, y, wait=1250):
    p.touchscreen.tap(x, y)
    p.wait_for_timeout(wait)
    p.screenshot(path="build/w51-" + name + ".jpg")
    print(name, w.saved(p).get("world"))


def prepare(ctx):
    if not seed.exists():
        base = w.url
        with w.tempfile.TemporaryDirectory(dir=w.site) as folder:
            for src in Path(os.environ["RC2_WEB"]).glob("index.*"):
                shutil.copyfile(src, Path(folder) / src.name)
            w.url += Path(folder).name + "/"
            orig = Path("tests/legacy50.save").read_text().strip()
            ctx.add_init_script(
                'if(!localStorage.getItem("preview50rc2.EVOTAP.save.v10")) localStorage.setItem("preview50rc2.EVOTAP.save.v10",'
                + json.dumps(orig)
                + ");"
            )
            p = w.visit(ctx)
            press(p, "rebirth", 195, 682)
            press(p, "birth", 195, 602)
            raw = p.evaluate("k=>localStorage[k]", old)
            assert json.loads(raw[65:])["rebirths"] == 1
            p.close()
            w.url = base
            seed.write_text(raw)
    ctx.add_init_script(
        'if(!localStorage.getItem("'
        + old
        + '"))localStorage.setItem("'
        + old
        + '",'
        + json.dumps(seed.read_text())
        + ");"
    )


with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx = w.launch(pw, path)
    prepare(ctx)
    ctx.close()
    ctx = w.launch(pw, str(Path(path) / "rc1"))
    prepare(ctx)
    p = w.visit(ctx)
    press(p, "menu", 350, 806)
    press(p, "copy", 195, 574)
    press(p, "import", 195, 445, 2200)
    d = w.saved(p)
    assert d.get("imported") and d["rebirths"] == 1 and len(d["pets"]) == 31
    assert p.evaluate("k=>localStorage[k]", old) == seed.read_text()
    print("PASS import RC2 and preserve original")
    if d.get("away_secs"):
        press(p, "away", 195, 530)
    press(p, "map", 350, 152)
    press(p, "enter", 195, 565, 3300)
    assert w.saved(p)["world"] == 1
    taps = 35 if "--burst" in sys.argv else 13
    for _ in range(taps):
        p.touchscreen.tap(188, 449)
        if taps == 35:
            p.wait_for_timeout(65)
    p.wait_for_timeout(1200)
    w.flush(p)
    d = w.saved(p)
    print("mining", d.get("mine"))
    assert d["mine"]["hits"] == taps and d["mine"]["breaks"] == (3 if taps == 35 else 1)
    press(p, "pick", 196, 719)
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    d = w.saved(p)
    assert d["mine"]["tools"][0] == 1 and d["mine"]["hits"] == taps
    print("PASS hit during split, upgrade, reload")
    press(p, "portal", 349, 38)
    press(p, "return", 194, 345, 2600)
    d = w.saved(p)
    assert (
        d["world"] == 0
        and d["active"] == list(range(5))
        and d["worlds"]["1"]["data"]["mine"]["hits"] == taps
    )
    press(p, "portal2", 350, 152)
    press(p, "resume", 195, 565, 1900)
    w.flush(p)
    d = w.saved(p)
    assert d["world"] == 1 and d["mine"]["hits"] == taps
    print("PASS round trip")
    d.update(stage=15, total=[480, 2], money=[480, 2])
    raw = json.dumps(d, separators=(",", ":"))
    p.evaluate(
        "([k,v])=>localStorage.setItem(k,v)",
        [key, hashlib.sha256(raw.encode()).hexdigest() + "\n" + raw],
    )
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    press(p, "finish", 195, 717)
    p.evaluate(
        "window.oldSet=Storage.prototype.setItem; Storage.prototype.setItem=function(){throw new Error('test')};void 0"
    )
    press(p, "failed", 195, 541)
    assert w.saved(p)["rebirths"] == 1
    p.evaluate("Storage.prototype.setItem=window.oldSet;void 0")
    b = w.visit(ctx)
    press(b, "finish2", 195, 717)
    b.touchscreen.tap(195, 541)
    press(b, "done", 195, 541)
    p.bring_to_front()
    press(p, "stale", 195, 541)
    b.bring_to_front()
    b.reload(wait_until="domcontentloaded")
    w.ready(b)
    d = w.saved(b)
    print(d["cycles"], d["energy"])
    assert d["cycles"] == {"0": 1, "1": 1} and d["energy"] == 11 and d["stage"] == 1
    assert b.evaluate("k=>localStorage[k]", old) == seed.read_text()
    print("PASS failure, double tap, two tabs, reload, energy once")
    ctx.close()
w.server.shutdown()
