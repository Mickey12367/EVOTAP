"""Portal smoke test in a disposable touch-enabled Chromium context."""
import io
import shutil
import sys
from pathlib import Path
from PIL import Image
from playwright.sync_api import sync_playwright

url = "https://mickey12367.github.io/EVOTAP/test-0.5.1-rc2/"
if "--local" in sys.argv:
    import web30
    url = web30.url

def snap(tag):
    data = page.screenshot()
    if "--local" in sys.argv:
        Path("build/"+tag+".png").write_bytes(data)
    return Image.open(io.BytesIO(data)).convert("RGB")

def ready():
    page.wait_for_function("!document.querySelector('#status') && !!document.querySelector('canvas')",timeout=120000)
    page.wait_for_timeout(2400)

def tap(x,y,wait=1250):
    page.touchscreen.tap(x,y)
    page.wait_for_timeout(wait)

def stock():
    return page.evaluate("JSON.parse(localStorage['preview51rc2.EVOTAP.save.v11'].slice(65))")

def green(im):
    r,g,b=im.getpixel((40,716))
    return g>120 and g>r*1.6 and g>b

with sync_playwright() as pw:
    with pw.chromium.launch(executable_path=shutil.which("google-chrome") or shutil.which("chromium"),args=["--enable-unsafe-swiftshader","--use-angle=swiftshader"]) as browser:
        ctx=browser.new_context(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
        page=ctx.new_page()
        errors=[]
        page.on("console",lambda msg:errors.append(msg.text[:240]) if msg.type=="error" else None)
        page.goto(url,timeout=120000)
        ready()
        tap(350,806)
        tap(195,523,2100)
        tap(350,806)
        snap("demo-menu")
        tap(195,623,3700)
        im=snap("first-stone")
        assert not green(im)
        for i in range(13):
            tap(188,448,75)
        page.wait_for_timeout(1400)
        assert green(snap("split-stone")), errors
        tap(195,720)
        assert not green(snap("new-pick"))
        tap(350,806)
        tap(195,429)
        snap("deposits")
        tap(290,510,2000)
        night=snap("night")
        def center(image):
            return sum(image.crop((122,370,265,515)).convert("L").getdata())/(143*145)
        print("Center",center(im),center(night))
        assert center(night)<center(im)*.85
        page.reload(timeout=120000)
        ready()
        d=stock()
        assert d["world"]==0 and not d["worlds"] and not d["rebirths"] and not d["taps"] and not d["money"][0]
        print(errors)
        assert not any('SCRIPT ERROR' in e or 'Shader compilation' in e for e in errors)
        print("::notice::PASS "+url+" demo, quarry touch, first split, pickaxe price threshold, night factory, isolated reload")
