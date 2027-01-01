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
        if prefix == "after":
            # Use a second, high-quality test save to enable the moving fog.
            p.evaluate("""async () => {
                let key='preview50rc2.EVOTAP.save.v11', d=JSON.parse(localStorage[key].slice(65));
                d.quality=2;
                let raw=JSON.stringify(d), sha=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(raw));
                localStorage[key]=Array.from(new Uint8Array(sha),x=>x.toString(16).padStart(2,'0')).join('')+'\\n'+raw;
            }""")
            p.reload(wait_until="domcontentloaded")
            w.ready(p)
            assert w.saved(p)["quality"] == 2
            p.touchscreen.tap(382,155)
            for i in range(2):
                p.wait_for_timeout(2400)
                p.screenshot(path="build/motion"+str(i)+".png")
            print("PASS motion")
w.server.shutdown()
