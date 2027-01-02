"""Fresh disposable contexts only. All claims go through the exported touchscreen UI."""
import json,shutil,sys
from playwright.sync_api import sync_playwright
local="--local" in sys.argv
url="https://mickey12367.github.io/EVOTAP/test-0.5.1-rc2/"
if local:
    import web30
    url=web30.url
key="preview51rc2.EVOTAP.save.v11"
def ready(p):
    p.wait_for_function("!document.querySelector('#status') && !!document.querySelector('canvas')",timeout=120000)
    p.wait_for_timeout(2400)
    assert p.evaluate("window.isSecureContext")
def saved(p):
    return p.evaluate("k=>JSON.parse(localStorage[k].slice(65))",key)
def tap(p,x,y):
    p.touchscreen.tap(x,y)
    p.wait_for_timeout(1100)
def open_gift(p):
    tap(p,35,147)
def check(p):
    d=saved(p)
    assert d['book']['visits']==1 and d['money']==[2,0] and d['total']==[2,0], d
    print("Claimed once",d["gift"],d["money"])
with sync_playwright() as pw:
    with pw.chromium.launch(executable_path=shutil.which("google-chrome") or shutil.which("chromium"),args=["--enable-unsafe-swiftshader","--use-angle=swiftshader"]) as browser:
        ctx=browser.new_context(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
        p=ctx.new_page()
        p.on("console",lambda msg:print(msg.text[:240]) if msg.type=="error" else None)
        p.goto(url,timeout=120000)
        ready(p)
        assert not saved(p)["book"]["visits"]
        open_gift(p)
        if local:
            p.screenshot(path="build/webgift.jpg")
            p.evaluate("""window.oldSet=Storage.prototype.setItem; Storage.prototype.setItem=function(){throw new Error('test')};void 0""")
            tap(p,210,352)
            assert not saved(p)["book"]["visits"]
            p.evaluate("Storage.prototype.setItem=window.oldSet;void 0")
            print("Write failure rejected")
            second=ctx.new_page()
            second.goto(url,timeout=120000)
            ready(second)
            open_gift(second)
            p.bring_to_front()
        p.touchscreen.tap(210,352)
        tap(p,210,352)
        check(p)
        if local:
            second.bring_to_front()
            tap(second,210,352)
            check(second)
            second.close()
        p.reload(timeout=120000)
        ready(p)
        check(p)
        open_gift(p)
        tap(p,210,352)
        check(p)
        # Fresh UI-only path: earn the first badge, let the gift choose the
        # pending chain, claim that specific card and verify the receipt.
        p.reload(timeout=120000)
        ready(p)
        for _ in range(25):
            p.touchscreen.tap(195,375)
        p.wait_for_timeout(1200)
        open_gift(p)
        if local:p.screenshot(path="build/pending412.jpg")
        tap(p,300,310)
        p.wait_for_function("key=>'tap.0' in JSON.parse(localStorage[key].slice(65)).book.taken",arg=key,timeout=15000)
        assert "tap.0" in saved(p)["book"]["taken"],saved(p)["book"]
        p.reload(timeout=120000)
        ready(p)
        assert "tap.0" in saved(p)["book"]["taken"]
        assert saved(p)["taps"]==25 and saved(p)["book"]["visits"]==1
        print("Badge tap.0 persisted")
        print("PASS",url,"calendar, duplicate and reload")
        if local:
            ctx=browser.new_context(viewport={"width":430,"height":727},device_scale_factor=3,is_mobile=True,has_touch=True)
            p=ctx.new_page()
            p.goto(url,timeout=120000)
            ready(p)
            tap(p,47,154)
            for x,n in [(380,"calendar"),(100,"tasks"),(215,"badges")]:
                if x!=380:tap(p,x,134)
                p.screenshot(path="build/dpr-"+n+".jpg")
                assert p.evaluate("[innerWidth,innerHeight,devicePixelRatio]")==[430,727,3]
