"""Read-only import of a test profile created by RC1 itself. Local Chromium only."""
import os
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
    p.touchscreen.tap(x,y)
    p.wait_for_timeout(delay)

def get(p, k):
    return p.evaluate("k=>localStorage.getItem(k)",k)

with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx=w.launch(pw,path)
    ctx.add_init_script('if(!localStorage.getItem("'+city+'"))localStorage.setItem("'+city+'",'+json.dumps(fixture)+');')
    w.url=base+"rc1/"
    p=w.visit(ctx)
    press(p,350,806)
    press(p,195,574)
    press(p,195,445,2800)
    d=json.loads(get(p,old)[65:])
    assert d.get("imported") and d['rebirths']==1
    if d.get("away_secs"):press(p,195,530)
    press(p,350,152)
    press(p,195,565,3700)
    assert json.loads(get(p,old)[65:])["world"]==1
    for _ in range(35):press(p,188,448,65)
    press(p,36,807)
    press(p,292,385)
    press(p,334,172)
    w.flush(p)
    p.close()
    w.url=base
    p=w.visit(ctx)
    original=get(p,old)
    delta=get(p,old+".delta")
    d=json.loads(original[65:])
    print("RC1",d["mine"])
    assert d["world"]==1 and d["mine"]["hits"]==35 and d["mine"]["tools"][1]==1
    press(p,350,806)
    p.screenshot(path="build/choices512.png")
    press(p,195,623)
    press(p,195,445,2300)
    p.screenshot(path="build/import512.png")
    current=w.saved(p)
    for k in ["world","worlds","pets","active","rebirths","energy","cycles","level","stage"]:
        assert current.get(k)==d.get(k),k
    for k in ["tools","hits","breaks","damage"]:
        assert current['mine'][k]==d['mine'][k],k
    assert current["money"][0]>=d["money"][0]
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    assert w.saved(p)["mine"]["hits"]==35 and get(p,old)==original and get(p,old+".delta")==delta and get(p,city)==fixture
    print("PASS RC1 shaft, inactive city, 31 pets, drill and damage, old slots intact across reload")
    ctx.close()
w.server.shutdown()
