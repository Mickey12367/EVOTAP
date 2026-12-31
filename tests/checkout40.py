"""One disposable browser, an RC8-format fixture, only canvas touches for the purchase."""
import hashlib
import json
import shutil
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

url = "https://mickey12367.github.io/EVOTAP/test-0.4.0-rc1/"
if "--local" in sys.argv:
    import web30
    url = web30.url
data = dict(version=6, stage=1, level=5, xp=0, money=[3,1], total=[3,1],
            levels=[0]*5, pets=[], tutorial=True, cat_notice=True, claimed=[2,3,4,5])
raw = json.dumps(data)
fixture = hashlib.sha256(raw.encode()).hexdigest()+"\n"+raw
with sync_playwright() as pw:
    with pw.chromium.launch(executable_path=shutil.which("google-chrome") or shutil.which("chromium"),
                            args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"]) as b:
        p = b.new_page(viewport={"width":390,"height":844}, is_mobile=True,has_touch=True)
        p.add_init_script("""if(!localStorage.getItem('preview40rc1.EVOTAP.save.v7'))
          localStorage.setItem('preview40rc1.EVOTAP.save.v6',%s)""" % json.dumps(fixture))
        def ready():
            p.wait_for_function("!document.querySelector('#status') && !!document.querySelector('canvas')",timeout=90000)
            p.wait_for_timeout(2400)
        def saved():
            return p.evaluate("JSON.parse(localStorage['preview40rc1.EVOTAP.save.v7'].slice(65))")
        def tap(x,y):
            p.touchscreen.tap(x,y)
            p.wait_for_timeout(1100)
        try:
            p.goto(url,timeout=100000)
            ready()
            assert p.evaluate("window.isSecureContext")
            assert saved()["level"]==5
            tap(270,804)
            tap(266,230)
            p.screenshot(path="before40.png")
            c=p.context.new_cdp_session(p)
            for i in range(6):
                c.send("Input.dispatchTouchEvent",dict(type="touchMove" if i else "touchStart",touchPoints=[dict(x=278,y=379-6*i)]))
            c.send("Input.dispatchTouchEvent",dict(type="touchEnd",touchPoints=[]))
            p.wait_for_timeout(900)
            assert not saved()["businesses"]
            tap(278,379)
            assert saved()["businesses"]=={"coffee":1} and saved()["xp"]==100 and saved()["money"][0]==0, saved()
            p.screenshot(path="after40.png")
            p.reload(timeout=100000)
            ready()
            assert saved()["businesses"]=={"coffee":1} and saved()["xp"]==100
            print("PASS",url,"v6 fixture, swipe cancelled, coffee purchased once, restored")
        finally:
            p.screenshot(path="last40.png")
