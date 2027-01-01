"""Portal, using the exported game's real mobile touchscreen in a fresh context."""
import web30 as w
import sys
prefix = sys.argv[1]
with w.sync_playwright() as pw:
    with pw.chromium.launch(executable_path="/usr/bin/chromium", args=["--enable-unsafe-swiftshader","--use-angle=swiftshader"]) as browser:
        ctx=browser.new_context(viewport={"width":430,"height":727},device_scale_factor=3,is_mobile=True,has_touch=True)
        p=w.visit(ctx)
        assert p.evaluate("[innerWidth,innerHeight,devicePixelRatio]")==[430,727,3]
        p.touchscreen.tap(382,155)
        for i in range(2):
            p.wait_for_timeout(1600)
            p.screenshot(path="build/"+prefix+str(i)+".png")
        print("PASS 430x727 DPR3", prefix)
w.server.shutdown()
